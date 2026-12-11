import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/l10n/locale_provider.dart';
import '../../core/utils/notes_helper.dart';
import '../../core/utils/notes_merge_helper.dart';
import '../../core/utils/utc_time.dart';
import '../../features/timer/timer_controller.dart';
import '../local/database.dart';
import '../local/database_provider.dart';
import '../repositories/auth_repository.dart';
import '../repositories/today_repository.dart';

enum SyncPhase { idle, syncing, error }

class SyncSchemaOutdatedException implements Exception {
  const SyncSchemaOutdatedException({
    required this.serverVersion,
    required this.clientVersion,
  });

  final int serverVersion;
  final int clientVersion;

  @override
  String toString() =>
      'Sync schema outdated: server=$serverVersion, client=$clientVersion';
}

class SyncStatusState {
  const SyncStatusState({
    required this.phase,
    required this.pendingCount,
    this.lastSyncedAtUtc,
    this.lastError,
    this.consecutiveFailures = 0,
    this.schemaOutdated = false,
  });

  final SyncPhase phase;
  final int pendingCount;
  final DateTime? lastSyncedAtUtc;
  final String? lastError;
  final int consecutiveFailures;
  final bool schemaOutdated;

  bool get isStale5Days {
    if (lastSyncedAtUtc == null) return false;
    return UtcTime.now().difference(lastSyncedAtUtc!) >=
        const Duration(days: 5);
  }

  SyncStatusState copyWith({
    SyncPhase? phase,
    int? pendingCount,
    DateTime? lastSyncedAtUtc,
    String? lastError,
    bool clearError = false,
    int? consecutiveFailures,
    bool? schemaOutdated,
  }) {
    return SyncStatusState(
      phase: phase ?? this.phase,
      pendingCount: pendingCount ?? this.pendingCount,
      lastSyncedAtUtc: lastSyncedAtUtc ?? this.lastSyncedAtUtc,
      lastError: clearError ? null : (lastError ?? this.lastError),
      consecutiveFailures: consecutiveFailures ?? this.consecutiveFailures,
      schemaOutdated: schemaOutdated ?? this.schemaOutdated,
    );
  }

  static const initial = SyncStatusState(
    phase: SyncPhase.idle,
    pendingCount: 0,
  );
}

abstract interface class RemoteSyncGateway {
  Future<int?> fetchServerSchemaVersion();

  Future<List<Map<String, dynamic>>> pullDelta({
    required String table,
    required String columns,
    required String userId,
    required String? cursorIso,
    String? cursorId,
    required int limit,
  });

  Future<void> upsertBatch({
    required String table,
    required List<Map<String, dynamic>> rows,
  });

  Future<void> deleteOldTombstones({
    required String table,
    required String userId,
    required String cutoffIso,
  });
}

class SupabaseRemoteSyncGateway implements RemoteSyncGateway {
  SupabaseRemoteSyncGateway(this._client);

  final SupabaseClient _client;

  @override
  Future<int?> fetchServerSchemaVersion() async {
    final row = await _client
        .from('app_metadata')
        .select('schema_version')
        .eq('key', 'sync')
        .maybeSingle();
    if (row == null) return null;
    return (row['schema_version'] as num?)?.toInt();
  }

  @override
  Future<List<Map<String, dynamic>>> pullDelta({
    required String table,
    required String columns,
    required String userId,
    required String? cursorIso,
    String? cursorId,
    required int limit,
  }) async {
    var query = _client
        .from(table)
        .select(columns)
        .eq('user_id', userId);
    if (cursorIso != null && cursorIso.isNotEmpty) {
      if (cursorId != null && cursorId.isNotEmpty) {
        query = query.or(
          'server_updated_at.gt.$cursorIso,and(server_updated_at.eq.$cursorIso,id.gt.$cursorId)',
        );
      } else {
        query = query.gt('server_updated_at', cursorIso);
      }
    }
    final rows = await query
        .order('server_updated_at', ascending: true)
        .order('id', ascending: true)
        .limit(limit);
    return List<Map<String, dynamic>>.from(rows);
  }

  @override
  Future<void> upsertBatch({
    required String table,
    required List<Map<String, dynamic>> rows,
  }) async {
    if (rows.isEmpty) return;
    await _client.from(table).upsert(rows, onConflict: 'id');
  }

  @override
  Future<void> deleteOldTombstones({
    required String table,
    required String userId,
    required String cutoffIso,
  }) async {
    await _client
        .from(table)
        .delete()
        .eq('user_id', userId)
        .lt('deleted_at', cutoffIso);
  }
}

class SyncEngine {
  SyncEngine({
    required this.db,
    required this.prefs,
    required this.remote,
  });

  static const int pullPageSize = 500;
  static const int pushBatchSize = 150;
  static const Duration tombstoneRetention = Duration(days: 30);
  static const Duration tombstoneCleanupInterval = Duration(hours: 24);
  static const int supportedSchemaVersion = 2;

  final AppDatabase db;
  final SharedPreferences prefs;
  final RemoteSyncGateway remote;

  AppDatabase get _db => db;
  SharedPreferences get _prefs => prefs;
  RemoteSyncGateway get _remote => remote;

  String _cursorKey(String userId, String table) =>
      'sync_cursor_${userId}_$table';

  String _cursorIdKey(String userId, String table) =>
      'sync_cursor_id_${userId}_$table';

  String _lastSyncKey(String userId) => 'sync_last_at_$userId';

  String _lastTombstoneCleanupKey(String userId) =>
      'last_tombstone_cleanup_at_$userId';

  DateTime? getLastSyncedAt(String userId) {
    final raw = _prefs.getString(_lastSyncKey(userId));
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  Future<int> countUnsyncedRows(String userId) async {
    final row = await _db.customSelect(
      '''
      SELECT
        (SELECT COUNT(*) FROM settings WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM projects WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM inbox_items WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM daily_logs WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM recurring_tasks WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM tasks WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM challenges WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM challenge_logs WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM weekly_reviews WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM pomodoro_sessions WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM time_waste_entries WHERE user_id = ? AND is_synced = 0)
        AS cnt
      ''',
      variables: [
        for (var i = 0; i < 11; i++) Variable.withString(userId),
      ],
    ).getSingle();
    return row.read<int>('cnt');
  }

  /// Runs a full Pull-then-Push delta sync cycle for [userId].
  ///
  /// Checks `schema_version` first, then pulls before pushing so offline local
  /// changes merge cleanly against remote edits.
  Future<DateTime> synchronize(String userId) async {
    final serverSchemaVersion = await _remote.fetchServerSchemaVersion();
    if (serverSchemaVersion != null &&
        serverSchemaVersion > supportedSchemaVersion) {
      throw SyncSchemaOutdatedException(
        serverVersion: serverSchemaVersion,
        clientVersion: supportedSchemaVersion,
      );
    }

    final affectedDates = <String>{};

    // 1. Pull delta changes using per-table server_updated_at cursors.
    await _pullTable(
      table: 'settings',
      columns:
          'id,user_id,week_start_day,day_cutoff_hour,reminder_time,morning_reminder_time,streak_threshold_default,pomodoro_focus_min,pomodoro_break_min,monthly_target_percent,short_break_min,long_break_min,long_break_interval,auto_start_pomodoro,auto_start_break,disable_breaks,ending_soon_alert_min,created_at,updated_at,server_updated_at,deleted_at',
      userId: userId,
      applyRow: _mergeRemoteSetting,
    );
    await _pullTable(
      table: 'projects',
      columns:
          'id,user_id,name,color_hex,icon,sort_order,is_archived,created_at,updated_at,server_updated_at,deleted_at',
      userId: userId,
      applyRow: _mergeRemoteProject,
    );
    await _pullTable(
      table: 'inbox_items',
      columns:
          'id,user_id,title,project_id,estimated_minutes,priority,note,is_archived,created_at,updated_at,server_updated_at,deleted_at',
      userId: userId,
      applyRow: _mergeRemoteInboxItem,
    );
    await _pullTable(
      table: 'recurring_tasks',
      columns:
          'id,user_id,title,days_of_week,is_active,parent_recurring_id,sort_order,created_at,updated_at,server_updated_at,deleted_at',
      userId: userId,
      applyRow: _mergeRemoteRecurringTask,
    );
    await _pullTable(
      table: 'tasks',
      columns:
          'id,user_id,title,date,is_completed,completed_at,parent_task_id,recurring_task_id,carried_from_task_id,sort_order,project_id,estimated_minutes,custom_pomodoro_min,priority,note,created_at,updated_at,server_updated_at,deleted_at',
      userId: userId,
      applyRow: (row) => _mergeRemoteTask(row, affectedDates),
    );
    await _pullTable(
      table: 'daily_logs',
      columns:
          'id,user_id,date,productivity_score,anti_waste_score,notes_text,extracted_tags,highlight,day_type,sleep_hours,energy_level,closed_at,created_at,updated_at,server_updated_at,deleted_at',
      userId: userId,
      applyRow: (row) => _mergeRemoteDailyLog(row, affectedDates),
    );
    await _pullTable(
      table: 'challenges',
      columns:
          'id,user_id,title,start_date,end_date,is_active,streak_threshold,created_at,updated_at,server_updated_at,deleted_at',
      userId: userId,
      applyRow: _mergeRemoteChallenge,
    );
    await _pullTable(
      table: 'challenge_logs',
      columns:
          'id,user_id,challenge_id,date,score,low_score_reason,created_at,updated_at,server_updated_at,deleted_at',
      userId: userId,
      applyRow: _mergeRemoteChallengeLog,
    );
    await _pullTable(
      table: 'weekly_reviews',
      columns:
          'id,user_id,week_start_date,next_week_adjustment,created_at,updated_at,server_updated_at,deleted_at',
      userId: userId,
      applyRow: _mergeRemoteWeeklyReview,
    );
    await _pullTable(
      table: 'pomodoro_sessions',
      columns:
          'id,user_id,date,started_at,ended_at,duration_sec,kind,task_id,completed,project_id,mode,planned_duration_sec,actual_duration_sec,was_interrupted,is_manual,created_at,updated_at,server_updated_at,deleted_at',
      userId: userId,
      applyRow: (row) => _mergeRemotePomodoroSession(row, affectedDates),
    );
    await _pullTable(
      table: 'time_waste_entries',
      columns:
          'id,user_id,date,reason,minutes,note,occurred_at,created_at,updated_at,server_updated_at,deleted_at',
      userId: userId,
      applyRow: (row) => _mergeRemoteTimeWasteEntry(row, affectedDates),
    );

    if (affectedDates.isNotEmpty) {
      final todayRepo = TodayRepository(_db, userId: userId);
      for (final d in affectedDates) {
        await todayRepo.recomputeDailyStat(d);
      }
    }

    // 2. Push dirty local rows in FK-safe order (150 rows per batch).
    await _pushSettings(userId);
    await _pushProjects(userId);
    await _pushInboxItems(userId);
    await _pushRecurringTasks(userId);
    await _pushTasks(userId);
    await _pushDailyLogs(userId);
    await _pushChallenges(userId);
    await _pushChallengeLogs(userId);
    await _pushWeeklyReviews(userId);
    await _pushPomodoroSessions(userId);
    await _pushTimeWasteEntries(userId);

    // 3. Clean up tombstones older than 30 days (throttled to <= once / 24h).
    await _cleanupTombstonesIfDue(userId);

    final syncedAt = UtcTime.now();
    await _prefs.setString(_lastSyncKey(userId), syncedAt.toIso8601String());
    return syncedAt;
  }

  /// Pushes pending dirty local rows without performing remote delta pulls
  /// (used on app pause when `pendingCount > 0`).
  Future<DateTime> pushOnly(String userId) async {
    final serverVersion = await _remote.fetchServerSchemaVersion();
    if (serverVersion != null && serverVersion > supportedSchemaVersion) {
      throw SyncSchemaOutdatedException(
        serverVersion: serverVersion,
        clientVersion: supportedSchemaVersion,
      );
    }

    await _pushSettings(userId);
    await _pushProjects(userId);
    await _pushInboxItems(userId);
    await _pushRecurringTasks(userId);
    await _pushTasks(userId);
    await _pushDailyLogs(userId);
    await _pushChallenges(userId);
    await _pushChallengeLogs(userId);
    await _pushWeeklyReviews(userId);
    await _pushPomodoroSessions(userId);
    await _pushTimeWasteEntries(userId);

    final syncedAt = UtcTime.now();
    await _prefs.setString(_lastSyncKey(userId), syncedAt.toIso8601String());
    return syncedAt;
  }

  Future<void> _pushInBatches({
    required String table,
    required List<Map<String, dynamic>> payloads,
  }) async {
    for (var i = 0; i < payloads.length; i += pushBatchSize) {
      final chunk = payloads.sublist(
        i,
        math.min(i + pushBatchSize, payloads.length),
      );
      await _remote.upsertBatch(table: table, rows: chunk);
      // Guard against mid-flight edits: only mark is_synced = 1 when the row's
      // updated_at still matches the exact payload timestamp we uploaded.
      await _db.transaction(() async {
        for (final row in chunk) {
          await _db.customStatement(
            'UPDATE $table SET is_synced = 1 WHERE id = ? AND updated_at = ?',
            [row['id'], row['updated_at']],
          );
        }
      });
    }
  }

  Future<void> _pushSettings(String userId) async {
    final dirty = await (_db.select(_db.settings)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    if (dirty.isEmpty) return;

    final payloads = [
      for (final row in dirty)
        {
          'id': row.id,
          'user_id': row.userId,
          'week_start_day': row.weekStartDay,
          'day_cutoff_hour': row.dayCutoffHour,
          'reminder_time': row.reminderTime,
          'morning_reminder_time': row.morningReminderTime,
          'streak_threshold_default': row.streakThresholdDefault,
          'pomodoro_focus_min': row.pomodoroFocusMin,
          'pomodoro_break_min': row.pomodoroBreakMin,
          'monthly_target_percent': row.monthlyTargetPercent,
          'short_break_min': row.shortBreakMin,
          'long_break_min': row.longBreakMin,
          'long_break_interval': row.longBreakInterval,
          'auto_start_pomodoro': row.autoStartPomodoro,
          'auto_start_break': row.autoStartBreak,
          'disable_breaks': row.disableBreaks,
          'ending_soon_alert_min': row.endingSoonAlertMin,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
    ];
    await _pushInBatches(
      table: 'settings',
      payloads: payloads,
    );
  }

  Future<void> _pushProjects(String userId) async {
    final dirty = await (_db.select(_db.projects)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    if (dirty.isEmpty) return;

    final payloads = [
      for (final row in dirty)
        {
          'id': row.id,
          'user_id': row.userId,
          'name': row.name,
          'color_hex': row.colorHex,
          'icon': row.icon,
          'sort_order': row.sortOrder,
          'is_archived': row.isArchived,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
    ];
    await _pushInBatches(
      table: 'projects',
      payloads: payloads,
    );
  }

  Future<void> _pushInboxItems(String userId) async {
    final dirty = await (_db.select(_db.inboxItems)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    if (dirty.isEmpty) return;

    final payloads = [
      for (final row in dirty)
        {
          'id': row.id,
          'user_id': row.userId,
          'title': row.title,
          'project_id': row.projectId,
          'estimated_minutes': row.estimatedMinutes,
          'priority': row.priority,
          'note': row.note,
          'is_archived': row.isArchived,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
    ];
    await _pushInBatches(
      table: 'inbox_items',
      payloads: payloads,
    );
  }

  Future<void> _pushRecurringTasks(String userId) async {
    final dirty = await (_db.select(_db.recurringTasks)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.parentRecurringId)]))
        .get();
    if (dirty.isEmpty) return;

    // Ensure parents are pushed before subtasks.
    final ordered = [
      ...dirty.where((r) => r.parentRecurringId == null),
      ...dirty.where((r) => r.parentRecurringId != null),
    ];

    final payloads = [
      for (final row in ordered)
        {
          'id': row.id,
          'user_id': row.userId,
          'title': row.title,
          'days_of_week': row.daysOfWeek,
          'is_active': row.isActive,
          'parent_recurring_id': row.parentRecurringId,
          'sort_order': row.sortOrder,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
    ];
    await _pushInBatches(
      table: 'recurring_tasks',
      payloads: payloads,
    );
  }

  Future<void> _pushTasks(String userId) async {
    final dirty = await (_db.select(_db.tasks)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false))
          ..orderBy([
            (t) => OrderingTerm.asc(t.date),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .get();
    if (dirty.isEmpty) return;

    // Order earlier dates before later dates (carried_from_task_id FKs) and
    // parents before subtasks within the same batch.
    final ordered = [
      ...dirty.where((r) => r.parentTaskId == null),
      ...dirty.where((r) => r.parentTaskId != null),
    ];

    final payloads = [
      for (final row in ordered)
        {
          'id': row.id,
          'user_id': row.userId,
          'title': row.title,
          'date': row.date,
          'is_completed': row.isCompleted,
          'completed_at':
              row.completedAt != null ? UtcTime.toIso(row.completedAt!) : null,
          'parent_task_id': row.parentTaskId,
          'recurring_task_id': row.recurringTaskId,
          'carried_from_task_id': row.carriedFromTaskId,
          'sort_order': row.sortOrder,
          'project_id': row.projectId,
          'estimated_minutes': row.estimatedMinutes,
          'custom_pomodoro_min': row.customPomodoroMin,
          'priority': row.priority,
          'note': row.note,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
    ];
    await _pushInBatches(
      table: 'tasks',
      payloads: payloads,
    );
  }

  Future<void> _pushDailyLogs(String userId) async {
    final dirty = await (_db.select(_db.dailyLogs)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    if (dirty.isEmpty) return;

    final payloads = [
      for (final row in dirty)
        {
          'id': row.id,
          'user_id': row.userId,
          'date': row.date,
          'productivity_score': row.productivityScore,
          'anti_waste_score': row.antiWasteScore,
          'notes_text': row.notesText,
          'extracted_tags': row.extractedTags,
          'highlight': row.highlight,
          'day_type': row.dayType,
          'sleep_hours': row.sleepHours,
          'energy_level': row.energyLevel,
          'closed_at':
              row.closedAt != null ? UtcTime.toIso(row.closedAt!) : null,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
    ];
    await _pushInBatches(
      table: 'daily_logs',
      payloads: payloads,
    );
  }

  Future<void> _pushChallenges(String userId) async {
    final dirty = await (_db.select(_db.challenges)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    if (dirty.isEmpty) return;

    final payloads = [
      for (final row in dirty)
        {
          'id': row.id,
          'user_id': row.userId,
          'title': row.title,
          'start_date': row.startDate,
          'end_date': row.endDate,
          'is_active': row.isActive,
          'streak_threshold': row.streakThreshold,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
    ];
    await _pushInBatches(
      table: 'challenges',
      payloads: payloads,
    );
  }

  Future<void> _pushChallengeLogs(String userId) async {
    final dirty = await (_db.select(_db.challengeLogs)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    if (dirty.isEmpty) return;

    final payloads = [
      for (final row in dirty)
        {
          'id': row.id,
          'user_id': row.userId,
          'challenge_id': row.challengeId,
          'date': row.date,
          'score': row.score,
          'low_score_reason': row.lowScoreReason,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
    ];
    await _pushInBatches(
      table: 'challenge_logs',
      payloads: payloads,
    );
  }

  Future<void> _pushWeeklyReviews(String userId) async {
    final dirty = await (_db.select(_db.weeklyReviews)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    if (dirty.isEmpty) return;

    final payloads = [
      for (final row in dirty)
        {
          'id': row.id,
          'user_id': row.userId,
          'week_start_date': row.weekStartDate,
          'next_week_adjustment': row.nextWeekAdjustment,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
    ];
    await _pushInBatches(
      table: 'weekly_reviews',
      payloads: payloads,
    );
  }

  Future<void> _pushPomodoroSessions(String userId) async {
    final dirty = await (_db.select(_db.pomodoroSessions)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    if (dirty.isEmpty) return;

    final payloads = [
      for (final row in dirty)
        {
          'id': row.id,
          'user_id': row.userId,
          'date': row.date,
          'started_at': UtcTime.toIso(row.startedAt),
          'ended_at':
              row.endedAt != null ? UtcTime.toIso(row.endedAt!) : null,
          'duration_sec': row.durationSec,
          'kind': row.kind,
          'task_id': row.taskId,
          'completed': row.completed,
          'project_id': row.projectId,
          'mode': row.mode,
          'planned_duration_sec': row.plannedDurationSec,
          'actual_duration_sec': row.actualDurationSec,
          'was_interrupted': row.wasInterrupted,
          'is_manual': row.isManual,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
    ];
    await _pushInBatches(
      table: 'pomodoro_sessions',
      payloads: payloads,
    );
  }

  Future<void> _pushTimeWasteEntries(String userId) async {
    final dirty = await (_db.select(_db.timeWasteEntries)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    if (dirty.isEmpty) return;

    final payloads = [
      for (final row in dirty)
        {
          'id': row.id,
          'user_id': row.userId,
          'date': row.date,
          'reason': row.reason,
          'minutes': row.minutes,
          'note': row.note,
          'occurred_at': UtcTime.toIso(row.occurredAt),
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
    ];
    await _pushInBatches(
      table: 'time_waste_entries',
      payloads: payloads,
    );
  }

  Future<void> _pullTable({
    required String table,
    required String columns,
    required String userId,
    required Future<void> Function(Map<String, dynamic> row) applyRow,
  }) async {
    var cursorIso = _prefs.getString(_cursorKey(userId, table));
    var cursorId = _prefs.getString(_cursorIdKey(userId, table));

    while (true) {
      final rows = await _remote.pullDelta(
        table: table,
        columns: columns,
        userId: userId,
        cursorIso: cursorIso,
        cursorId: cursorId,
        limit: pullPageSize,
      );
      if (rows.isEmpty) break;

      await _db.transaction(() async {
        for (final row in rows) {
          await applyRow(row);
        }
      });

      final lastRow = rows.last;
      final lastServerUpdated = lastRow['server_updated_at'] as String?;
      final lastId = lastRow['id'] as String?;
      if (lastServerUpdated != null && lastServerUpdated.isNotEmpty) {
        cursorIso = lastServerUpdated;
        await _prefs.setString(_cursorKey(userId, table), cursorIso);
        if (lastId != null && lastId.isNotEmpty) {
          cursorId = lastId;
          await _prefs.setString(_cursorIdKey(userId, table), cursorId);
        }
      }

      if (rows.length < pullPageSize) break;
    }
  }

  bool _localWinsLww({
    required bool localIsSynced,
    required DateTime localUpdatedAt,
    required DateTime remoteUpdatedAt,
  }) {
    return !localIsSynced && localUpdatedAt.isAfter(remoteUpdatedAt);
  }

  Future<void> _mergeRemoteSetting(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.settings)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }

    await _db.into(_db.settings).insertOnConflictUpdate(
          SettingsCompanion.insert(
            id: id,
            userId: row['user_id'] as String,
            weekStartDay: Value((row['week_start_day'] as num).toInt()),
            dayCutoffHour: Value((row['day_cutoff_hour'] as num).toInt()),
            reminderTime: Value(row['reminder_time'] as String),
            morningReminderTime: Value(row['morning_reminder_time'] as String?),
            streakThresholdDefault:
                Value((row['streak_threshold_default'] as num).toInt()),
            pomodoroFocusMin: Value((row['pomodoro_focus_min'] as num).toInt()),
            pomodoroBreakMin: Value((row['pomodoro_break_min'] as num).toInt()),
            monthlyTargetPercent:
                Value((row['monthly_target_percent'] as num).toInt()),
            shortBreakMin:
                Value((row['short_break_min'] as num? ?? 5).toInt()),
            longBreakMin:
                Value((row['long_break_min'] as num? ?? 15).toInt()),
            longBreakInterval:
                Value((row['long_break_interval'] as num? ?? 4).toInt()),
            autoStartPomodoro:
                Value(row['auto_start_pomodoro'] as bool? ?? false),
            autoStartBreak: Value(row['auto_start_break'] as bool? ?? false),
            disableBreaks: Value(row['disable_breaks'] as bool? ?? false),
            endingSoonAlertMin:
                Value((row['ending_soon_alert_min'] as num? ?? 1).toInt()),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteProject(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.projects)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }

    await _db.into(_db.projects).insertOnConflictUpdate(
          ProjectsCompanion.insert(
            id: id,
            userId: row['user_id'] as String,
            name: row['name'] as String,
            colorHex: Value(row['color_hex'] as String? ?? '#1F4E43'),
            icon: Value(row['icon'] as String? ?? 'folder'),
            sortOrder: Value((row['sort_order'] as num? ?? 0).toInt()),
            isArchived: Value(row['is_archived'] as bool? ?? false),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteInboxItem(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.inboxItems)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }

    await _db.into(_db.inboxItems).insertOnConflictUpdate(
          InboxItemsCompanion.insert(
            id: id,
            userId: row['user_id'] as String,
            title: row['title'] as String,
            projectId: Value(row['project_id'] as String?),
            estimatedMinutes:
                Value((row['estimated_minutes'] as num? ?? 0).toInt()),
            priority: Value((row['priority'] as num? ?? 0).toInt()),
            note: Value(row['note'] as String?),
            isArchived: Value(row['is_archived'] as bool? ?? false),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteRecurringTask(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.recurringTasks)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }

    final days = (row['days_of_week'] as List<dynamic>? ?? const [])
        .map((e) => (e as num).toInt())
        .toList();

    await _db.into(_db.recurringTasks).insertOnConflictUpdate(
          RecurringTasksCompanion.insert(
            id: id,
            userId: row['user_id'] as String,
            title: row['title'] as String,
            daysOfWeek: Value(days),
            isActive: Value(row['is_active'] as bool? ?? true),
            parentRecurringId: Value(row['parent_recurring_id'] as String?),
            sortOrder: Value((row['sort_order'] as num? ?? 0).toInt()),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteTask(
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    final id = row['id'] as String;
    final date = row['date'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.tasks)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }

    affectedDates.add(date);
    if (local != null && local.date != date) {
      affectedDates.add(local.date);
    }

    await _db.into(_db.tasks).insertOnConflictUpdate(
          TasksCompanion.insert(
            id: id,
            userId: row['user_id'] as String,
            title: row['title'] as String,
            date: date,
            isCompleted: Value(row['is_completed'] as bool? ?? false),
            completedAt: Value(
              row['completed_at'] != null
                  ? UtcTime.fromIso(row['completed_at'] as String)
                  : null,
            ),
            parentTaskId: Value(row['parent_task_id'] as String?),
            recurringTaskId: Value(row['recurring_task_id'] as String?),
            carriedFromTaskId: Value(row['carried_from_task_id'] as String?),
            sortOrder: Value((row['sort_order'] as num? ?? 0).toInt()),
            projectId: Value(row['project_id'] as String?),
            estimatedMinutes:
                Value((row['estimated_minutes'] as num? ?? 0).toInt()),
            customPomodoroMin:
                Value((row['custom_pomodoro_min'] as num?)?.toInt()),
            priority: Value((row['priority'] as num? ?? 0).toInt()),
            note: Value(row['note'] as String?),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteDailyLog(
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    final id = row['id'] as String;
    final userId = row['user_id'] as String;
    final date = row['date'] as String;
    affectedDates.add(date);
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final remoteNotes = row['notes_text'] as String? ?? '';
    final remoteTags = (row['extracted_tags'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();

    final local = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.id.equals(id) |
              (t.userId.equals(userId) &
                  t.date.equals(date) &
                  t.deletedAt.isNull())))
        .getSingleOrNull();

    if (local == null) {
      await _db.into(_db.dailyLogs).insertOnConflictUpdate(
            DailyLogsCompanion.insert(
              id: id,
              userId: userId,
              date: date,
              productivityScore:
                  Value((row['productivity_score'] as num?)?.toInt()),
              antiWasteScore: Value((row['anti_waste_score'] as num?)?.toInt()),
              notesText: Value(remoteNotes),
              extractedTags: Value(remoteTags),
              highlight: Value(row['highlight'] as String?),
              dayType: Value(row['day_type'] as String? ?? 'normal'),
              sleepHours: Value((row['sleep_hours'] as num?)?.toDouble()),
              energyLevel: Value((row['energy_level'] as num?)?.toInt()),
              closedAt: Value(
                row['closed_at'] != null
                    ? UtcTime.fromIso(row['closed_at'] as String)
                    : null,
              ),
              createdAt: UtcTime.fromIso(row['created_at'] as String),
              updatedAt: remoteUpdated,
              serverUpdatedAt: Value(
                UtcTime.fromIso(row['server_updated_at'] as String),
              ),
              deletedAt: Value(
                row['deleted_at'] != null
                    ? UtcTime.fromIso(row['deleted_at'] as String)
                    : null,
              ),
              isSynced: const Value(true),
            ),
          );
      return;
    }

    // Line-level merge exception for notes_text when local has unsynced edits.
    final String finalNotes;
    final List<String> finalTags;
    final bool keepDirty;
    if (!local.isSynced && local.notesText.trim() != remoteNotes.trim()) {
      finalNotes = NotesMergeHelper.merge(
        localText: local.notesText,
        remoteText: remoteNotes,
      );
      finalTags = NotesHelper.extractAndNormalizeTags(finalNotes);
      keepDirty = finalNotes.trim() != remoteNotes.trim();
    } else if (_localWinsLww(
      localIsSynced: local.isSynced,
      localUpdatedAt: local.updatedAt,
      remoteUpdatedAt: remoteUpdated,
    )) {
      finalNotes = local.notesText;
      finalTags = local.extractedTags;
      keepDirty = true;
    } else {
      finalNotes = remoteNotes;
      finalTags = remoteTags;
      keepDirty = false;
    }

    final localWinsScalars = _localWinsLww(
      localIsSynced: local.isSynced,
      localUpdatedAt: local.updatedAt,
      remoteUpdatedAt: remoteUpdated,
    );

    await (_db.update(_db.dailyLogs)..where((t) => t.id.equals(local.id))).write(
      DailyLogsCompanion(
        notesText: Value(finalNotes),
        extractedTags: Value(finalTags),
        productivityScore: localWinsScalars
            ? Value(local.productivityScore)
            : Value((row['productivity_score'] as num?)?.toInt()),
        antiWasteScore: localWinsScalars
            ? Value(local.antiWasteScore)
            : Value((row['anti_waste_score'] as num?)?.toInt()),
        highlight: localWinsScalars
            ? Value(local.highlight)
            : Value(row['highlight'] as String?),
        dayType: localWinsScalars
            ? Value(local.dayType)
            : Value(row['day_type'] as String? ?? 'normal'),
        sleepHours: localWinsScalars
            ? Value(local.sleepHours)
            : Value((row['sleep_hours'] as num?)?.toDouble()),
        energyLevel: localWinsScalars
            ? Value(local.energyLevel)
            : Value((row['energy_level'] as num?)?.toInt()),
        closedAt: localWinsScalars
            ? Value(local.closedAt)
            : Value(
                row['closed_at'] != null
                    ? UtcTime.fromIso(row['closed_at'] as String)
                    : null,
              ),
        updatedAt: Value(
          localWinsScalars ? local.updatedAt : remoteUpdated,
        ),
        serverUpdatedAt: Value(
          UtcTime.fromIso(row['server_updated_at'] as String),
        ),
        deletedAt: Value(
          row['deleted_at'] != null
              ? UtcTime.fromIso(row['deleted_at'] as String)
              : null,
        ),
        isSynced: Value(!(keepDirty || localWinsScalars)),
      ),
    );
  }

  Future<void> _mergeRemoteChallenge(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.challenges)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }

    await _db.into(_db.challenges).insertOnConflictUpdate(
          ChallengesCompanion.insert(
            id: id,
            userId: row['user_id'] as String,
            title: row['title'] as String,
            startDate: row['start_date'] as String,
            endDate: row['end_date'] as String,
            isActive: Value(row['is_active'] as bool? ?? true),
            streakThreshold:
                Value((row['streak_threshold'] as num? ?? 7).toInt()),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteChallengeLog(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.challengeLogs)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }

    await _db.into(_db.challengeLogs).insertOnConflictUpdate(
          ChallengeLogsCompanion.insert(
            id: id,
            userId: row['user_id'] as String,
            challengeId: row['challenge_id'] as String,
            date: row['date'] as String,
            score: (row['score'] as num).toInt(),
            lowScoreReason: Value(row['low_score_reason'] as String?),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _mergeRemoteWeeklyReview(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.weeklyReviews)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }

    await _db.into(_db.weeklyReviews).insertOnConflictUpdate(
          WeeklyReviewsCompanion.insert(
            id: id,
            userId: row['user_id'] as String,
            weekStartDate: row['week_start_date'] as String,
            nextWeekAdjustment:
                Value(row['next_week_adjustment'] as String? ?? ''),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  /// Append-Only + Soft Delete only (no LWW updates on existing sessions).
  Future<void> _mergeRemotePomodoroSession(
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    final id = row['id'] as String;
    final date = row['date'] as String;
    final remoteDeletedAt = row['deleted_at'] != null
        ? UtcTime.fromIso(row['deleted_at'] as String)
        : null;
    final local = await (_db.select(_db.pomodoroSessions)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();

    if (local != null) {
      // Only propagate soft delete if not locally dirty, or preserve local soft delete.
      if (remoteDeletedAt != null && local.deletedAt == null) {
        affectedDates.add(local.date);
        await (_db.update(_db.pomodoroSessions)..where((t) => t.id.equals(id)))
            .write(
          PomodoroSessionsCompanion(
            deletedAt: Value(remoteDeletedAt),
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            isSynced: const Value(true),
          ),
        );
      }
      return;
    }

    affectedDates.add(date);

    await _db.into(_db.pomodoroSessions).insert(
          PomodoroSessionsCompanion.insert(
            id: id,
            userId: row['user_id'] as String,
            date: date,
            startedAt: UtcTime.fromIso(row['started_at'] as String),
            endedAt: Value(
              row['ended_at'] != null
                  ? UtcTime.fromIso(row['ended_at'] as String)
                  : null,
            ),
            durationSec: Value((row['duration_sec'] as num? ?? 0).toInt()),
            kind: Value(row['kind'] as String? ?? 'focus'),
            taskId: Value(row['task_id'] as String?),
            completed: Value(row['completed'] as bool? ?? false),
            projectId: Value(row['project_id'] as String?),
            mode: Value(row['mode'] as String? ?? 'countdown'),
            plannedDurationSec:
                Value((row['planned_duration_sec'] as num? ?? 0).toInt()),
            actualDurationSec:
                Value((row['actual_duration_sec'] as num? ?? 0).toInt()),
            wasInterrupted: Value(row['was_interrupted'] as bool? ?? false),
            isManual: Value(row['is_manual'] as bool? ?? false),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: UtcTime.fromIso(row['updated_at'] as String),
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(remoteDeletedAt),
            isSynced: const Value(true),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<void> _mergeRemoteTimeWasteEntry(
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    final id = row['id'] as String;
    final date = row['date'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.timeWasteEntries)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }

    affectedDates.add(date);
    if (local != null && local.date != date) {
      affectedDates.add(local.date);
    }

    await _db.into(_db.timeWasteEntries).insertOnConflictUpdate(
          TimeWasteEntriesCompanion.insert(
            id: id,
            userId: row['user_id'] as String,
            date: date,
            reason: row['reason'] as String,
            minutes: (row['minutes'] as num).toInt(),
            note: Value(row['note'] as String?),
            occurredAt: UtcTime.fromIso(row['occurred_at'] as String),
            createdAt: UtcTime.fromIso(row['created_at'] as String),
            updatedAt: remoteUpdated,
            serverUpdatedAt: Value(
              UtcTime.fromIso(row['server_updated_at'] as String),
            ),
            deletedAt: Value(
              row['deleted_at'] != null
                  ? UtcTime.fromIso(row['deleted_at'] as String)
                  : null,
            ),
            isSynced: const Value(true),
          ),
        );
  }

  Future<void> _cleanupTombstonesIfDue(String userId) async {
    final key = _lastTombstoneCleanupKey(userId);
    final rawLast = _prefs.getString(key);
    final now = UtcTime.now();
    if (rawLast != null && rawLast.isNotEmpty) {
      final last = DateTime.tryParse(rawLast)?.toUtc();
      if (last != null && now.difference(last) < tombstoneCleanupInterval) {
        return;
      }
    }
    await _cleanupTombstones(userId);
    await _prefs.setString(key, now.toIso8601String());
  }

  Future<void> _cleanupTombstones(String userId) async {
    final cutoff = UtcTime.now().subtract(tombstoneRetention);
    final cutoffIso = UtcTime.toIso(cutoff);

    const tables = [
      'challenge_logs',
      'challenges',
      'time_waste_entries',
      'pomodoro_sessions',
      'weekly_reviews',
      'tasks',
      'inbox_items',
      'recurring_tasks',
      'daily_logs',
      'projects',
      'settings',
    ];

    for (final tbl in tables) {
      await _db.customStatement(
        'DELETE FROM $tbl WHERE user_id = ? AND is_synced = 1 AND deleted_at IS NOT NULL AND deleted_at < ?',
        [userId, cutoffIso],
      );
      await _remote.deleteOldTombstones(
        table: tbl,
        userId: userId,
        cutoffIso: cutoffIso,
      );
    }
  }
}

class SyncController extends Notifier<SyncStatusState> {
  Timer? _inactivityTimer;
  Timer? _backoffTimer;
  bool _isRunning = false;
  int _generation = 0;

  @override
  SyncStatusState build() {
    _generation++;
    final myGen = _generation;
    ref.onDispose(() {
      _generation++;
      _inactivityTimer?.cancel();
      _backoffTimer?.cancel();
    });
    final auth = ref.watch(authControllerProvider);
    final db = ref.watch(appDatabaseProvider);
    final prefs = ref.watch(sharedPreferencesProvider);

    final lastSyncedAt = _readLastSync(prefs, auth.userId);
    unawaited(_refreshPendingCount(db, auth.userId, myGen));

    return SyncStatusState(
      phase: SyncPhase.idle,
      pendingCount: 0,
      lastSyncedAtUtc: lastSyncedAt,
    );
  }

  bool _isStaleGeneration(int gen, String userId) =>
      !ref.mounted ||
      gen != _generation ||
      ref.read(authControllerProvider).userId != userId;

  DateTime? _readLastSync(SharedPreferences prefs, String userId) {
    final raw = prefs.getString('sync_last_at_$userId');
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }

  Future<void> _refreshPendingCount(
    AppDatabase db,
    String userId,
    int gen,
  ) async {
    final engine = SyncEngine(
      db: db,
      prefs: ref.read(sharedPreferencesProvider),
      remote: _buildGateway() ?? _NoopRemoteGateway(),
    );
    final pending = await engine.countUnsyncedRows(userId);
    if (_isStaleGeneration(gen, userId)) return;
    state = state.copyWith(pendingCount: pending);
  }

  RemoteSyncGateway? _buildGateway() {
    try {
      return SupabaseRemoteSyncGateway(Supabase.instance.client);
    } catch (_) {
      return null;
    }
  }

  /// Schedules a batched sync 35 seconds after local edits stop (Section 11.5).
  void scheduleInactivitySync() {
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated) return;
    if (ref.read(timerControllerProvider).status == TimerStatus.running) {
      return;
    }
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(const Duration(seconds: 35), () {
      unawaited(syncNow());
    });
  }

  /// Used on app resume: skips redundant remote pull if no local pending
  /// changes exist and the last sync succeeded less than 2 minutes ago.
  Future<void> syncOnResume() async {
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated) return;
    final db = ref.read(appDatabaseProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final engine = SyncEngine(
      db: db,
      prefs: prefs,
      remote: _buildGateway() ?? _NoopRemoteGateway(),
    );
    final pending = await engine.countUnsyncedRows(auth.userId);
    if (!ref.mounted) return;
    final last = state.lastSyncedAtUtc ?? engine.getLastSyncedAt(auth.userId);
    if (pending == 0 &&
        last != null &&
        UtcTime.now().difference(last) < const Duration(minutes: 2)) {
      return;
    }
    await syncNow();
  }

  /// Used on app pause/background: pushes pending rows only (skips pull).
  Future<void> syncOnPause() async {
    if (_isRunning) return;
    if (ref.read(timerControllerProvider).status == TimerStatus.running) {
      return;
    }
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated) return;
    final gateway = _buildGateway();
    if (gateway == null) return;

    final userId = auth.userId;
    final gen = _generation;
    final engine = SyncEngine(
      db: ref.read(appDatabaseProvider),
      prefs: ref.read(sharedPreferencesProvider),
      remote: gateway,
    );
    final pending = await engine.countUnsyncedRows(userId);
    if (pending <= 0 || _isStaleGeneration(gen, userId)) return;

    _isRunning = true;
    _inactivityTimer?.cancel();
    try {
      final syncedAt = await engine.pushOnly(userId);
      final remaining = await engine.countUnsyncedRows(userId);
      if (_isStaleGeneration(gen, userId)) return;
      state = SyncStatusState(
        phase: SyncPhase.idle,
        pendingCount: remaining,
        lastSyncedAtUtc: syncedAt,
        consecutiveFailures: 0,
        schemaOutdated: false,
      );
    } catch (_) {
      // Non-fatal background pause push; retry resumes on next foreground/syncNow.
    } finally {
      _isRunning = false;
    }
  }

  Future<void> syncNow({bool isRetry = false}) async {
    if (_isRunning) return;
    if (ref.read(timerControllerProvider).status == TimerStatus.running) {
      return;
    }
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated) return;
    final gateway = _buildGateway();
    if (gateway == null) return;

    final userId = auth.userId;
    final gen = _generation;

    _isRunning = true;
    _inactivityTimer?.cancel();
    if (!isRetry) _backoffTimer?.cancel();

    state = state.copyWith(phase: SyncPhase.syncing, clearError: true);

    final engine = SyncEngine(
      db: ref.read(appDatabaseProvider),
      prefs: ref.read(sharedPreferencesProvider),
      remote: gateway,
    );

    try {
      final syncedAt = await engine.synchronize(userId);
      final pending = await engine.countUnsyncedRows(userId);
      if (_isStaleGeneration(gen, userId)) return;
      state = SyncStatusState(
        phase: SyncPhase.idle,
        pendingCount: pending,
        lastSyncedAtUtc: syncedAt,
        consecutiveFailures: 0,
        schemaOutdated: false,
      );
    } on SyncSchemaOutdatedException catch (err) {
      final pending = await engine.countUnsyncedRows(userId);
      if (_isStaleGeneration(gen, userId)) return;
      state = state.copyWith(
        phase: SyncPhase.error,
        pendingCount: pending,
        lastError: err.toString(),
        schemaOutdated: true,
      );
    } catch (err) {
      final failures = state.consecutiveFailures + 1;
      final pending = await engine.countUnsyncedRows(userId);
      if (_isStaleGeneration(gen, userId)) return;
      state = state.copyWith(
        phase: SyncPhase.error,
        pendingCount: pending,
        lastError: err.toString(),
        consecutiveFailures: failures,
        schemaOutdated: false,
      );
      // Exponential backoff (2s, 4s, 8s, ... capped at 60s), max 4 retries.
      if (failures <= 4) {
        final delaySec = math.min(60, 1 << failures);
        _backoffTimer?.cancel();
        _backoffTimer = Timer(Duration(seconds: delaySec), () {
          unawaited(syncNow(isRetry: true));
        });
      }
    } finally {
      _isRunning = false;
    }
  }
}

class _NoopRemoteGateway implements RemoteSyncGateway {
  @override
  Future<int?> fetchServerSchemaVersion() async => null;

  @override
  Future<List<Map<String, dynamic>>> pullDelta({
    required String table,
    required String columns,
    required String userId,
    required String? cursorIso,
    String? cursorId,
    required int limit,
  }) async =>
      const [];

  @override
  Future<void> upsertBatch({
    required String table,
    required List<Map<String, dynamic>> rows,
  }) async {}

  @override
  Future<void> deleteOldTombstones({
    required String table,
    required String userId,
    required String cutoffIso,
  }) async {}
}

final syncControllerProvider =
    NotifierProvider<SyncController, SyncStatusState>(SyncController.new);
