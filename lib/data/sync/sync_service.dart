import 'dart:async';
import 'dart:convert';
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

  Future<Map<String, dynamic>> syncPushBatch({
    required int clientSchemaVersion,
    required Map<String, List<Map<String, dynamic>>> payload,
  });

  Future<Map<String, dynamic>> syncPullDelta({
    required int clientSchemaVersion,
    required Map<String, dynamic> cursors,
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
  Future<Map<String, dynamic>> syncPushBatch({
    required int clientSchemaVersion,
    required Map<String, List<Map<String, dynamic>>> payload,
  }) async {
    try {
      final res = await _client.rpc<dynamic>(
        'sync_push_batch',
        params: {
          'client_schema_version': clientSchemaVersion,
          'payload': payload,
        },
      );
      return Map<String, dynamic>.from(res as Map);
    } on PostgrestException catch (err) {
      _rethrowIfSchemaMismatch(err.message, clientSchemaVersion);
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> syncPullDelta({
    required int clientSchemaVersion,
    required Map<String, dynamic> cursors,
  }) async {
    try {
      final res = await _client.rpc<dynamic>(
        'sync_pull_delta',
        params: {
          'client_schema_version': clientSchemaVersion,
          'cursors': cursors,
        },
      );
      return Map<String, dynamic>.from(res as Map);
    } on PostgrestException catch (err) {
      _rethrowIfSchemaMismatch(err.message, clientSchemaVersion);
      rethrow;
    }
  }

  void _rethrowIfSchemaMismatch(String message, int clientVersion) {
    if (!message.contains('SCHEMA_MISMATCH')) return;
    final match = RegExp(r'server=(\d+)').firstMatch(message);
    final serverVersion =
        match != null ? int.tryParse(match.group(1)!) ?? 0 : 0;
    throw SyncSchemaOutdatedException(
      serverVersion: serverVersion,
      clientVersion: clientVersion,
    );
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
  static const int supportedSchemaVersion = AppDatabase.currentSchemaVersion;
  static const int _maxCasRetries = 2;

  static const List<String> syncTableOrder = [
    'settings',
    'projects',
    'recurring_tasks',
    'tasks',
    'daily_logs',
    'challenges',
    'challenge_logs',
    'weekly_reviews',
    'pomodoro_sessions',
    'time_waste_entries',
    'calendar_events',
  ];

  static final Set<String> _validSyncTables = syncTableOrder.toSet();

  final AppDatabase db;
  final SharedPreferences prefs;
  final RemoteSyncGateway remote;

  AppDatabase get _db => db;
  SharedPreferences get _prefs => prefs;
  RemoteSyncGateway get _remote => remote;

  String _cursorJsonKey(String userId, String table) =>
      'sync_rpc_cursor_${userId}_$table';

  String _legacyCursorKey(String userId, String table) =>
      'sync_cursor_${userId}_$table';

  String _legacyCursorIdKey(String userId, String table) =>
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
        (SELECT COUNT(*) FROM daily_logs WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM recurring_tasks WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM tasks WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM challenges WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM challenge_logs WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM weekly_reviews WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM pomodoro_sessions WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM time_waste_entries WHERE user_id = ? AND is_synced = 0) +
        (SELECT COUNT(*) FROM calendar_events WHERE user_id = ? AND is_synced = 0)
        AS cnt
      ''',
      variables: [
        for (var i = 0; i < 11; i++) Variable.withString(userId),
      ],
    ).getSingle();
    return row.read<int>('cnt');
  }

  Future<void> _assertSchemaVersionMatches() async {
    final serverSchemaVersion = await _remote.fetchServerSchemaVersion();
    if (serverSchemaVersion != null &&
        serverSchemaVersion != supportedSchemaVersion) {
      throw SyncSchemaOutdatedException(
        serverVersion: serverSchemaVersion,
        clientVersion: supportedSchemaVersion,
      );
    }
  }

  /// Runs a full Pull-then-Push batched RPC sync cycle for [userId].
  Future<DateTime> synchronize(String userId) async {
    await _assertSchemaVersionMatches();

    final affectedDates = <String>{};

    // 1. Batched Delta Pull via sync_pull_delta RPC (2m overlap + dedupe).
    await _pullViaBatchRpc(userId, affectedDates);

    // 2. Batched Push via sync_push_batch RPC (with CAS & rejected-row guards).
    await _pushViaBatchRpc(userId, affectedDates);

    if (affectedDates.isNotEmpty) {
      final todayRepo = TodayRepository(_db, userId: userId);
      for (final d in affectedDates) {
        await todayRepo.recomputeDailyStat(d);
      }
    }

    // 3. Local-only tombstone compaction (>30d, already synced). Never deletes from server.
    await _cleanupTombstonesIfDue(userId);

    final syncedAt = UtcTime.now();
    await _prefs.setString(_lastSyncKey(userId), syncedAt.toIso8601String());
    return syncedAt;
  }

  /// Pushes pending dirty local rows via `sync_push_batch` without full pull.
  Future<DateTime> pushOnly(String userId) async {
    await _assertSchemaVersionMatches();

    final affectedDates = <String>{};
    await _pushViaBatchRpc(userId, affectedDates);

    if (affectedDates.isNotEmpty) {
      final todayRepo = TodayRepository(_db, userId: userId);
      for (final d in affectedDates) {
        await todayRepo.recomputeDailyStat(d);
      }
    }

    final syncedAt = UtcTime.now();
    await _prefs.setString(_lastSyncKey(userId), syncedAt.toIso8601String());
    return syncedAt;
  }

  Map<String, dynamic> _loadStoredCursors(String userId) {
    final cursors = <String, dynamic>{};
    for (final table in syncTableOrder) {
      final rawJson = _prefs.getString(_cursorJsonKey(userId, table));
      if (rawJson != null && rawJson.isNotEmpty) {
        try {
          final decoded = jsonDecode(rawJson);
          if (decoded is Map) {
            cursors[table] = Map<String, dynamic>.from(decoded);
            continue;
          }
        } catch (_) {}
      }
      final legacyTs = _prefs.getString(_legacyCursorKey(userId, table));
      if (legacyTs != null && legacyTs.isNotEmpty) {
        final legacyId = _prefs.getString(_legacyCursorIdKey(userId, table));
        cursors[table] = {
          'ts': legacyTs,
          if (legacyId != null && legacyId.isNotEmpty) 'id': legacyId,
        };
      }
    }
    return cursors;
  }

  Future<void> _pullViaBatchRpc(
    String userId,
    Set<String> affectedDates,
  ) async {
    final persistedCursors = _loadStoredCursors(userId);
    var requestCursors = <String, dynamic>{
      for (final e in persistedCursors.entries)
        e.key: e.value is Map
            ? {
                ...Map<String, dynamic>.from(e.value as Map),
                'strict_keyset': false,
              }
            : e.value,
    };

    while (true) {
      final response = await _remote.syncPullDelta(
        clientSchemaVersion: supportedSchemaVersion,
        cursors: requestCursors,
      );

      final rowsMap =
          Map<String, dynamic>.from(response['rows'] as Map? ?? const {});
      final hasMoreMap =
          Map<String, dynamic>.from(response['has_more'] as Map? ?? const {});
      final nextCursorsRaw = Map<String, dynamic>.from(
        response['next_cursors'] as Map? ?? const {},
      );

      var appliedCount = 0;
      await _db.transaction(() async {
        for (final table in syncTableOrder) {
          final rawList = rowsMap[table] as List<dynamic>? ?? const [];
          if (rawList.isEmpty) continue;
          final rows = [
            for (final item in rawList) Map<String, dynamic>.from(item as Map),
          ];
          appliedCount += rows.length;
          await _applyPulledRowsForTable(userId, table, rows, affectedDates);
        }
      });

      // Persist clean (non-strict) cursors atomically ONLY after DB commit.
      for (final table in syncTableOrder) {
        final next = nextCursorsRaw[table];
        if (next is Map) {
          final clean = <String, dynamic>{
            'ts': next['ts'],
            if (next['id'] != null) 'id': next['id'],
          };
          persistedCursors[table] = clean;
          await _prefs.setString(
            _cursorJsonKey(userId, table),
            jsonEncode(clean),
          );
        }
      }

      final anyMore = syncTableOrder.any((t) => hasMoreMap[t] == true);
      if (!anyMore || appliedCount == 0) break;

      // For continuation pages inside the same cycle, advance via strict_keyset
      // so tables never get stuck inside a dense 2-minute overlap window.
      requestCursors = {
        for (final table in syncTableOrder)
          if (persistedCursors[table] is Map)
            table: {
              ...Map<String, dynamic>.from(persistedCursors[table] as Map),
              'strict_keyset': true,
            },
      };
    }
  }

  Future<void> _applyRowWithSavepoint({
    required String table,
    required String userId,
    required Map<String, dynamic> row,
    required Future<void> Function() action,
  }) async {
    await _db.customStatement('SAVEPOINT sp_sync_row;');
    try {
      await action();
      await _db.customStatement('RELEASE SAVEPOINT sp_sync_row;');
    } catch (err) {
      await _db.customStatement('ROLLBACK TO SAVEPOINT sp_sync_row;');
      await _db.customStatement('RELEASE SAVEPOINT sp_sync_row;');
      final qKey = 'sync_quarantine_$userId';
      final existingRaw = _prefs.getString(qKey);
      final list = <dynamic>[];
      if (existingRaw != null && existingRaw.isNotEmpty) {
        try {
          final decoded = jsonDecode(existingRaw);
          if (decoded is List) {
            list.addAll(decoded);
          }
        } catch (_) {}
      }
      list.add({
        'table': table,
        'id': row['id'],
        'error': err.toString(),
        'quarantined_at': UtcTime.toIso(UtcTime.now()),
      });
      if (list.length > 50) {
        list.removeRange(0, list.length - 50);
      }
      await _prefs.setString(qKey, jsonEncode(list));
    }
  }

  Future<void> _applyPulledRowsForTable(
    String userId,
    String table,
    List<Map<String, dynamic>> rows,
    Set<String> affectedDates,
  ) async {
    switch (table) {
      case 'settings':
        for (final r in rows) {
          await _applyRowWithSavepoint(
            table: table,
            userId: userId,
            row: r,
            action: () => _mergeRemoteSetting(r),
          );
        }
      case 'projects':
        for (final r in rows) {
          await _applyRowWithSavepoint(
            table: table,
            userId: userId,
            row: r,
            action: () => _mergeRemoteProject(r),
          );
        }
      case 'recurring_tasks':
        final ordered = [
          ...rows.where((r) => r['parent_recurring_id'] == null),
          ...rows.where((r) => r['parent_recurring_id'] != null),
        ];
        for (final r in ordered) {
          await _applyRowWithSavepoint(
            table: table,
            userId: userId,
            row: r,
            action: () => _mergeRemoteRecurringTask(r),
          );
        }
      case 'tasks':
        final ordered = [
          ...rows.where((r) => r['parent_task_id'] == null),
          ...rows.where((r) => r['parent_task_id'] != null),
        ];
        for (final r in ordered) {
          await _applyRowWithSavepoint(
            table: table,
            userId: userId,
            row: r,
            action: () => _mergeRemoteTask(r, affectedDates),
          );
        }
      case 'daily_logs':
        for (final r in rows) {
          await _applyRowWithSavepoint(
            table: table,
            userId: userId,
            row: r,
            action: () => _mergeRemoteDailyLog(r, affectedDates),
          );
        }
      case 'challenges':
        for (final r in rows) {
          await _applyRowWithSavepoint(
            table: table,
            userId: userId,
            row: r,
            action: () => _mergeRemoteChallenge(r),
          );
        }
      case 'challenge_logs':
        for (final r in rows) {
          await _applyRowWithSavepoint(
            table: table,
            userId: userId,
            row: r,
            action: () => _mergeRemoteChallengeLog(r),
          );
        }
      case 'weekly_reviews':
        for (final r in rows) {
          await _applyRowWithSavepoint(
            table: table,
            userId: userId,
            row: r,
            action: () => _mergeRemoteWeeklyReview(r),
          );
        }
      case 'pomodoro_sessions':
        for (final r in rows) {
          await _applyRowWithSavepoint(
            table: table,
            userId: userId,
            row: r,
            action: () => _mergeRemotePomodoroSession(r, affectedDates),
          );
        }
      case 'time_waste_entries':
        for (final r in rows) {
          await _applyRowWithSavepoint(
            table: table,
            userId: userId,
            row: r,
            action: () => _mergeRemoteTimeWasteEntry(r, affectedDates),
          );
        }
      case 'calendar_events':
        for (final r in rows) {
          await _applyRowWithSavepoint(
            table: table,
            userId: userId,
            row: r,
            action: () => _mergeRemoteCalendarEvent(r),
          );
        }
    }
  }

  Future<void> _pushViaBatchRpc(
    String userId,
    Set<String> affectedDates,
  ) async {
    for (var attempt = 0; attempt <= _maxCasRetries; attempt++) {
      final flatEntries = await _collectDirtyEntries(userId);
      if (flatEntries.isEmpty) return;

      var hasConflicts = false;

      for (var i = 0; i < flatEntries.length; i += pushBatchSize) {
        final chunk = flatEntries.sublist(
          i,
          math.min(i + pushBatchSize, flatEntries.length),
        );

        final payload = <String, List<Map<String, dynamic>>>{};
        final sentUpdatedByKey = <String, String>{};
        for (final entry in chunk) {
          payload.putIfAbsent(entry.table, () => []).add(entry.row);
          sentUpdatedByKey['${entry.table}::${entry.row['id']}'] =
              entry.row['updated_at'] as String;
        }

        final response = await _remote.syncPushBatch(
          clientSchemaVersion: supportedSchemaVersion,
          payload: payload,
        );

        final applied =
            response['applied'] as List<dynamic>? ?? const <dynamic>[];
        final rejected =
            response['rejected'] as List<dynamic>? ?? const <dynamic>[];
        final conflicts =
            response['conflicts'] as List<dynamic>? ?? const <dynamic>[];

        if (conflicts.isNotEmpty) {
          hasConflicts = true;
        }

        await _db.transaction(() async {
          for (final raw in applied) {
            final item = Map<String, dynamic>.from(raw as Map);
            final table = item['table'] as String;
            if (!_validSyncTables.contains(table)) continue;
            final id = item['id'] as String;
            final updatedIso =
                sentUpdatedByKey['$table::$id'] ?? (item['updated_at'] as String);
            final srvRaw = item['server_updated_at'] as String?;
            final srvIso =
                srvRaw != null ? UtcTime.toIso(UtcTime.fromIso(srvRaw)) : null;
            await _db.customStatement(
              '''
              UPDATE $table
              SET is_synced = 1,
                  server_updated_at = COALESCE(?, server_updated_at)
              WHERE id = ? AND updated_at = ?
              ''',
              [srvIso, id, updatedIso],
            );
          }

          for (final raw in rejected) {
            final item = Map<String, dynamic>.from(raw as Map);
            final table = item['table'] as String;
            if (!_validSyncTables.contains(table)) continue;
            final id = item['id'] as String;
            final serverRowRaw = item['server_row'];
            if (serverRowRaw is! Map) continue;

            final sentUpdated = sentUpdatedByKey['$table::$id'];
            final currentUpdated = await _readLocalUpdatedAtIso(table, id);
            // Apply server authoritative row ONLY if user did not edit locally
            // after this push batch was snapshotted.
            if (sentUpdated != null && currentUpdated == sentUpdated) {
              await _applyServerRowAuthoritative(
                table,
                Map<String, dynamic>.from(serverRowRaw),
                affectedDates,
              );
            }
          }

          for (final raw in conflicts) {
            final item = Map<String, dynamic>.from(raw as Map);
            final table = item['table'] as String?;
            if (table != 'daily_logs') continue;
            final id = item['id'] as String;
            final serverRowRaw = item['server_row'];
            if (serverRowRaw is! Map) continue;
            await _resolveDailyLogCasConflict(
              id: id,
              serverRow: Map<String, dynamic>.from(serverRowRaw),
              affectedDates: affectedDates,
            );
          }
        });
      }

      if (!hasConflicts) return;
    }
  }

  Future<String?> _readLocalUpdatedAtIso(String table, String id) async {
    if (!_validSyncTables.contains(table)) return null;
    final row = await _db.customSelect(
      'SELECT updated_at FROM $table WHERE id = ? LIMIT 1',
      variables: [Variable.withString(id)],
    ).getSingleOrNull();
    return row?.readNullable<String>('updated_at');
  }

  Future<void> _applyServerRowAuthoritative(
    String table,
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    switch (table) {
      case 'settings':
        await _insertRemoteSetting(row);
      case 'projects':
        await _insertRemoteProject(row);
      case 'recurring_tasks':
        await _insertRemoteRecurringTask(row);
      case 'tasks':
        await _insertRemoteTask(row, affectedDates, null);
      case 'daily_logs':
        await _insertRemoteDailyLog(row, affectedDates);
      case 'challenges':
        await _insertRemoteChallenge(row);
      case 'challenge_logs':
        await _insertRemoteChallengeLog(row);
      case 'weekly_reviews':
        await _insertRemoteWeeklyReview(row);
      case 'pomodoro_sessions':
        await _insertRemotePomodoroSession(row, affectedDates);
      case 'time_waste_entries':
        await _insertRemoteTimeWasteEntry(row, affectedDates, null);
      case 'calendar_events':
        await _insertRemoteCalendarEvent(row);
    }
  }

  Future<void> _resolveDailyLogCasConflict({
    required String id,
    required Map<String, dynamic> serverRow,
    required Set<String> affectedDates,
  }) async {
    final local = await (_db.select(_db.dailyLogs)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (local == null) {
      await _insertRemoteDailyLog(serverRow, affectedDates);
      return;
    }

    affectedDates.add(local.date);
    final remoteNotes = serverRow['notes_text'] as String? ?? '';
    final mergedNotes = NotesMergeHelper.merge(
      localText: local.notesText,
      remoteText: remoteNotes,
    );
    final mergedTags = NotesHelper.extractAndNormalizeTags(mergedNotes);
    final remoteUpdated = UtcTime.fromIso(serverRow['updated_at'] as String);
    final remoteSrvUpdated =
        UtcTime.fromIso(serverRow['server_updated_at'] as String);
    final localWinsScalars = !local.updatedAt.isBefore(remoteUpdated);
    final bumpUpdated = local.updatedAt.isAfter(remoteUpdated)
        ? local.updatedAt
        : remoteUpdated.add(const Duration(milliseconds: 1));

    await (_db.update(_db.dailyLogs)..where((t) => t.id.equals(id))).write(
      DailyLogsCompanion(
        notesText: Value(mergedNotes),
        extractedTags: Value(mergedTags),
        productivityScore: localWinsScalars
            ? Value(local.productivityScore)
            : Value((serverRow['productivity_score'] as num?)?.toInt()),
        antiWasteScore: localWinsScalars
            ? Value(local.antiWasteScore)
            : Value((serverRow['anti_waste_score'] as num?)?.toInt()),
        highlight: localWinsScalars
            ? Value(local.highlight)
            : Value(serverRow['highlight'] as String?),
        dayType: localWinsScalars
            ? Value(local.dayType)
            : Value(serverRow['day_type'] as String? ?? 'normal'),
        sleepHours: localWinsScalars
            ? Value(local.sleepHours)
            : Value((serverRow['sleep_hours'] as num?)?.toDouble()),
        energyLevel: localWinsScalars
            ? Value(local.energyLevel)
            : Value((serverRow['energy_level'] as num?)?.toInt()),
        closedAt: localWinsScalars
            ? Value(local.closedAt)
            : Value(
                serverRow['closed_at'] != null
                    ? UtcTime.fromIso(serverRow['closed_at'] as String)
                    : null,
              ),
        deletedAt: localWinsScalars
            ? Value(local.deletedAt)
            : Value(
                serverRow['deleted_at'] != null
                    ? UtcTime.fromIso(serverRow['deleted_at'] as String)
                    : null,
              ),
        updatedAt: Value(bumpUpdated),
        serverUpdatedAt: Value(remoteSrvUpdated),
        isSynced: const Value(false),
      ),
    );
  }

  Future<List<({String table, Map<String, dynamic> row})>> _collectDirtyEntries(
    String userId,
  ) async {
    final entries = <({String table, Map<String, dynamic> row})>[];

    final dirtySettings = await (_db.select(_db.settings)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtySettings) {
      entries.add((
        table: 'settings',
        row: {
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
          'daily_focus_budget_min': row.dailyFocusBudgetMin,
          'effective_day_hours': row.effectiveDayHours,
          'default_task_estimate_min': row.defaultTaskEstimateMin,
          'weekly_review_day': row.weeklyReviewDay,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    final dirtyProjects = await (_db.select(_db.projects)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyProjects) {
      entries.add((
        table: 'projects',
        row: {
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
      ));
    }

    final dirtyRec = await (_db.select(_db.recurringTasks)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.parentRecurringId)]))
        .get();
    for (final row in [
      ...dirtyRec.where((r) => r.parentRecurringId == null),
      ...dirtyRec.where((r) => r.parentRecurringId != null),
    ]) {
      entries.add((
        table: 'recurring_tasks',
        row: {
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
      ));
    }

    final dirtyTasks = await (_db.select(_db.tasks)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false))
          ..orderBy([
            (t) => OrderingTerm.asc(t.date),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .get();
    for (final row in [
      ...dirtyTasks.where((r) => r.parentTaskId == null),
      ...dirtyTasks.where((r) => r.parentTaskId != null),
    ]) {
      entries.add((
        table: 'tasks',
        row: {
          'id': row.id,
          'user_id': row.userId,
          'title': row.title,
          'date': row.date,
          'bucket': row.bucket,
          'planned_week_start': row.plannedWeekStart,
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
          'is_top_priority': row.isTopPriority,
          'defer_count': row.deferCount,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    final dirtyLogs = await (_db.select(_db.dailyLogs)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyLogs) {
      entries.add((
        table: 'daily_logs',
        row: {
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
          'base_server_updated_at': row.serverUpdatedAt != null
              ? UtcTime.toIso(row.serverUpdatedAt!)
              : null,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    final dirtyChallenges = await (_db.select(_db.challenges)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyChallenges) {
      entries.add((
        table: 'challenges',
        row: {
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
      ));
    }

    final dirtyChallengeLogs = await (_db.select(_db.challengeLogs)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyChallengeLogs) {
      entries.add((
        table: 'challenge_logs',
        row: {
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
      ));
    }

    final dirtyReviews = await (_db.select(_db.weeklyReviews)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyReviews) {
      entries.add((
        table: 'weekly_reviews',
        row: {
          'id': row.id,
          'user_id': row.userId,
          'week_start_date': row.weekStartDate,
          'next_week_adjustment': row.nextWeekAdjustment,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    final dirtyPomodoro = await (_db.select(_db.pomodoroSessions)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyPomodoro) {
      entries.add((
        table: 'pomodoro_sessions',
        row: {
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
      ));
    }

    final dirtyWaste = await (_db.select(_db.timeWasteEntries)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyWaste) {
      entries.add((
        table: 'time_waste_entries',
        row: {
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
      ));
    }

    final dirtyEvents = await (_db.select(_db.calendarEvents)
          ..where((t) => t.userId.equals(userId) & t.isSynced.equals(false)))
        .get();
    for (final row in dirtyEvents) {
      entries.add((
        table: 'calendar_events',
        row: {
          'id': row.id,
          'user_id': row.userId,
          'title': row.title,
          'start_date': row.startDate,
          'end_date': row.endDate,
          'start_time': row.startTime,
          'end_time': row.endTime,
          'days_of_week': row.daysOfWeek,
          'note': row.note,
          'created_at': UtcTime.toIso(row.createdAt),
          'updated_at': UtcTime.toIso(row.updatedAt),
          'deleted_at':
              row.deletedAt != null ? UtcTime.toIso(row.deletedAt!) : null,
        },
      ));
    }

    return entries;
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
    await _insertRemoteSetting(row);
  }

  Future<void> _insertRemoteSetting(Map<String, dynamic> row) async {
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    await _db.into(_db.settings).insertOnConflictUpdate(
          SettingsCompanion.insert(
            id: row['id'] as String,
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
            dailyFocusBudgetMin: Value(
              ((row['daily_focus_budget_min'] as num? ?? 300).toInt())
                  .clamp(30, 960),
            ),
            effectiveDayHours: Value(
              ((row['effective_day_hours'] as num? ?? 10).toInt())
                  .clamp(1, 24),
            ),
            defaultTaskEstimateMin: Value(
              ((row['default_task_estimate_min'] as num? ?? 0).toInt())
                  .clamp(0, 180),
            ),
            weeklyReviewDay: Value(
              ((row['weekly_review_day'] as num? ?? 5).toInt()).clamp(1, 7),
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
    await _insertRemoteProject(row);
  }

  Future<void> _insertRemoteProject(Map<String, dynamic> row) async {
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    await _db.into(_db.projects).insertOnConflictUpdate(
          ProjectsCompanion.insert(
            id: row['id'] as String,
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
    await _insertRemoteRecurringTask(row);
  }

  Future<void> _insertRemoteRecurringTask(Map<String, dynamic> row) async {
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final days = (row['days_of_week'] as List<dynamic>? ?? const [])
        .map((e) => (e as num).toInt())
        .toList();

    await _db.into(_db.recurringTasks).insertOnConflictUpdate(
          RecurringTasksCompanion.insert(
            id: row['id'] as String,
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
    await _insertRemoteTask(row, affectedDates, local);
  }

  Future<void> _insertRemoteTask(
    Map<String, dynamic> row,
    Set<String> affectedDates,
    TaskItem? existingLocal,
  ) async {
    final id = row['id'] as String;
    final local = existingLocal ??
        await (_db.select(_db.tasks)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
    final rawDate = row['date'] as String?;
    final rawPlannedWeekStart = row['planned_week_start'] as String?;
    final rawBucket = row['bucket'] as String?;
    final String bucket;
    final String? date;
    final String? plannedWeekStart;
    if (rawBucket == 'scheduled' && rawDate != null) {
      bucket = 'scheduled';
      date = rawDate;
      plannedWeekStart = null;
    } else if (rawBucket == 'this_week' && rawPlannedWeekStart != null) {
      bucket = 'this_week';
      date = null;
      plannedWeekStart = rawPlannedWeekStart;
    } else if (rawBucket == 'someday') {
      bucket = 'someday';
      date = null;
      plannedWeekStart = null;
    } else if (rawBucket == 'inbox') {
      bucket = 'inbox';
      date = null;
      plannedWeekStart = null;
    } else if (rawDate != null) {
      bucket = 'scheduled';
      date = rawDate;
      plannedWeekStart = null;
    } else if (rawPlannedWeekStart != null) {
      bucket = 'this_week';
      date = null;
      plannedWeekStart = rawPlannedWeekStart;
    } else {
      bucket = 'inbox';
      date = null;
      plannedWeekStart = null;
    }

    var resolvedParentId = row['parent_task_id'] as String?;
    if (resolvedParentId == id) {
      resolvedParentId = null;
    } else if (resolvedParentId != null) {
      final parentRow = await (_db.select(_db.tasks)
            ..where((t) => t.id.equals(resolvedParentId!)))
          .getSingleOrNull();
      if (parentRow != null && parentRow.parentTaskId != null) {
        resolvedParentId = null;
      }
    }
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);

    if (date != null) {
      affectedDates.add(date);
    }
    if (local != null && local.date != null && local.date != date) {
      affectedDates.add(local.date!);
    }

    await _db.into(_db.tasks).insertOnConflictUpdate(
          TasksCompanion.insert(
            id: id,
            userId: row['user_id'] as String,
            title: row['title'] as String,
            date: Value(date),
            bucket: Value(bucket),
            plannedWeekStart: Value(plannedWeekStart),
            isCompleted: Value(row['is_completed'] as bool? ?? false),
            completedAt: Value(
              row['completed_at'] != null
                  ? UtcTime.fromIso(row['completed_at'] as String)
                  : null,
            ),
            parentTaskId: Value(resolvedParentId),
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
            isTopPriority: Value(row['is_top_priority'] as bool? ?? false),
            deferCount: Value((row['defer_count'] as num? ?? 0).toInt()),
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

    final byId = await (_db.select(_db.dailyLogs)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    final activeByDate = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();

    if (byId != null &&
        activeByDate != null &&
        byId.id != activeByDate.id &&
        byId.deletedAt != null) {
      await (_db.delete(_db.dailyLogs)..where((t) => t.id.equals(byId.id))).go();
    }
    final local = activeByDate ?? byId;

    if (local == null) {
      await _insertRemoteDailyLog(row, affectedDates);
      return;
    }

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
        deletedAt: localWinsScalars
            ? Value(local.deletedAt)
            : Value(
                row['deleted_at'] != null
                    ? UtcTime.fromIso(row['deleted_at'] as String)
                    : null,
              ),
        isSynced: Value(!(keepDirty || localWinsScalars)),
      ),
    );
  }

  Future<void> _insertRemoteDailyLog(
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    final date = row['date'] as String;
    affectedDates.add(date);
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final remoteNotes = row['notes_text'] as String? ?? '';
    final remoteTags = (row['extracted_tags'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();

    await _db.into(_db.dailyLogs).insertOnConflictUpdate(
          DailyLogsCompanion.insert(
            id: row['id'] as String,
            userId: row['user_id'] as String,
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
    await _insertRemoteChallenge(row);
  }

  Future<void> _insertRemoteChallenge(Map<String, dynamic> row) async {
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    await _db.into(_db.challenges).insertOnConflictUpdate(
          ChallengesCompanion.insert(
            id: row['id'] as String,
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
    await _insertRemoteChallengeLog(row);
  }

  Future<void> _insertRemoteChallengeLog(Map<String, dynamic> row) async {
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    await _db.into(_db.challengeLogs).insertOnConflictUpdate(
          ChallengeLogsCompanion.insert(
            id: row['id'] as String,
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
    final userId = row['user_id'] as String;
    final weekStartDate = row['week_start_date'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final byId = await (_db.select(_db.weeklyReviews)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    final activeByWeek = await (_db.select(_db.weeklyReviews)
          ..where((t) =>
              t.userId.equals(userId) &
              t.weekStartDate.equals(weekStartDate) &
              t.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();

    final local = byId ?? activeByWeek;
    if (local != null &&
        _localWinsLww(
          localIsSynced: local.isSynced,
          localUpdatedAt: local.updatedAt,
          remoteUpdatedAt: remoteUpdated,
        )) {
      return;
    }
    if (activeByWeek != null && activeByWeek.id != id) {
      if (_localWinsLww(
        localIsSynced: activeByWeek.isSynced,
        localUpdatedAt: activeByWeek.updatedAt,
        remoteUpdatedAt: remoteUpdated,
      )) {
        return;
      }
      await (_db.delete(_db.weeklyReviews)
            ..where((t) => t.id.equals(activeByWeek.id)))
          .go();
    }
    await _insertRemoteWeeklyReview(row);
  }

  Future<void> _insertRemoteWeeklyReview(Map<String, dynamic> row) async {
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    await _db.into(_db.weeklyReviews).insertOnConflictUpdate(
          WeeklyReviewsCompanion.insert(
            id: row['id'] as String,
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

  Future<void> _insertRemotePomodoroSession(
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    final date = row['date'] as String;
    affectedDates.add(date);
    final remoteDeletedAt = row['deleted_at'] != null
        ? UtcTime.fromIso(row['deleted_at'] as String)
        : null;
    await _db.into(_db.pomodoroSessions).insertOnConflictUpdate(
          PomodoroSessionsCompanion.insert(
            id: row['id'] as String,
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
        );
  }

  Future<void> _mergeRemoteTimeWasteEntry(
    Map<String, dynamic> row,
    Set<String> affectedDates,
  ) async {
    final id = row['id'] as String;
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
    await _insertRemoteTimeWasteEntry(row, affectedDates, local);
  }

  Future<void> _insertRemoteTimeWasteEntry(
    Map<String, dynamic> row,
    Set<String> affectedDates,
    TimeWasteEntry? existingLocal,
  ) async {
    final id = row['id'] as String;
    final local = existingLocal ??
        await (_db.select(_db.timeWasteEntries)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
    final date = row['date'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);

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

  Future<void> _mergeRemoteCalendarEvent(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final local = await (_db.select(_db.calendarEvents)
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
    await _insertRemoteCalendarEvent(row);
  }

  Future<void> _insertRemoteCalendarEvent(Map<String, dynamic> row) async {
    final remoteUpdated = UtcTime.fromIso(row['updated_at'] as String);
    final rawDays = row['days_of_week'] as List<dynamic>?;
    final daysOfWeek = rawDays?.map((e) => (e as num).toInt()).toList();

    await _db.into(_db.calendarEvents).insertOnConflictUpdate(
          CalendarEventsCompanion.insert(
            id: row['id'] as String,
            userId: row['user_id'] as String,
            title: row['title'] as String,
            startDate: row['start_date'] as String,
            endDate: Value(row['end_date'] as String?),
            startTime: row['start_time'] as String,
            endTime: row['end_time'] as String,
            daysOfWeek: Value(daysOfWeek),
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

    for (final tbl in syncTableOrder) {
      await _db.customStatement(
        'DELETE FROM $tbl WHERE user_id = ? AND is_synced = 1 AND deleted_at IS NOT NULL AND deleted_at < ?',
        [userId, cutoffIso],
      );
      // Never purge tombstones from Supabase so devices offline >30d
      // always receive deleted_at tombstones cleanly.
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
    final override = ref.read(syncRemoteGatewayOverrideProvider);
    if (override != null) return override;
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

  Future<bool> syncNow({bool isRetry = false}) async {
    if (_isRunning) return false;
    if (ref.read(timerControllerProvider).status == TimerStatus.running) {
      return false;
    }
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated) return false;
    final gateway = _buildGateway();
    if (gateway == null) return false;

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
      if (_isStaleGeneration(gen, userId)) return false;
      state = SyncStatusState(
        phase: SyncPhase.idle,
        pendingCount: pending,
        lastSyncedAtUtc: syncedAt,
        consecutiveFailures: 0,
        schemaOutdated: false,
      );
      return true;
    } on SyncSchemaOutdatedException catch (err) {
      final pending = await engine.countUnsyncedRows(userId);
      if (_isStaleGeneration(gen, userId)) return false;
      state = state.copyWith(
        phase: SyncPhase.error,
        pendingCount: pending,
        lastError: err.toString(),
        schemaOutdated: true,
      );
      return false;
    } catch (err) {
      final failures = state.consecutiveFailures + 1;
      final pending = await engine.countUnsyncedRows(userId);
      if (_isStaleGeneration(gen, userId)) return false;
      state = state.copyWith(
        phase: SyncPhase.error,
        pendingCount: pending,
        lastError: err.toString(),
        consecutiveFailures: failures,
        schemaOutdated: false,
      );
      if (failures <= 4) {
        final delaySec = math.min(60, 1 << failures);
        _backoffTimer?.cancel();
        _backoffTimer = Timer(Duration(seconds: delaySec), () {
          unawaited(syncNow(isRetry: true));
        });
      }
      return false;
    } finally {
      _isRunning = false;
    }
  }

  /// Wipes all locally stored data and sync cursors/quarantine for the active user.
  Future<void> clearLocalData() async {
    final auth = ref.read(authControllerProvider);
    final userId = auth.userId;
    final db = ref.read(appDatabaseProvider);
    final prefs = ref.read(sharedPreferencesProvider);

    _inactivityTimer?.cancel();
    _backoffTimer?.cancel();

    await db.transaction(() async {
      await (db.delete(db.activeTimers)).go();
      await (db.delete(db.dailyStats)..where((t) => t.userId.equals(userId)))
          .go();
      await (db.delete(db.challengeLogs)..where((t) => t.userId.equals(userId)))
          .go();
      await (db.delete(db.challenges)..where((t) => t.userId.equals(userId)))
          .go();
      await (db.delete(db.pomodoroSessions)
            ..where((t) => t.userId.equals(userId)))
          .go();
      await (db.delete(db.timeWasteEntries)
            ..where((t) => t.userId.equals(userId)))
          .go();
      await (db.delete(db.calendarEvents)
            ..where((t) => t.userId.equals(userId)))
          .go();
      await (db.delete(db.weeklyReviews)..where((t) => t.userId.equals(userId)))
          .go();
      await (db.delete(db.dailyLogs)..where((t) => t.userId.equals(userId)))
          .go();
      await (db.delete(db.tasks)..where((t) => t.userId.equals(userId))).go();
      await (db.delete(db.inboxItems)..where((t) => t.userId.equals(userId)))
          .go();
      await (db.delete(db.recurringTasks)
            ..where((t) => t.userId.equals(userId)))
          .go();
      await (db.delete(db.projects)..where((t) => t.userId.equals(userId)))
          .go();
      await (db.delete(db.settings)..where((t) => t.userId.equals(userId))).go();
    });

    final keysToRemove = prefs.getKeys().where((k) =>
        k.startsWith('sync_rpc_cursor_${userId}_') ||
        k.startsWith('sync_cursor_${userId}_') ||
        k.startsWith('sync_cursor_id_${userId}_') ||
        k == 'sync_last_at_$userId' ||
        k == 'sync_quarantine_$userId' ||
        k == 'last_tombstone_cleanup_at_$userId');
    for (final key in keysToRemove.toList()) {
      await prefs.remove(key);
    }

    if (!ref.mounted) return;
    state = SyncStatusState.initial;
  }
}

class _NoopRemoteGateway implements RemoteSyncGateway {
  @override
  Future<int?> fetchServerSchemaVersion() async => null;

  @override
  Future<Map<String, dynamic>> syncPushBatch({
    required int clientSchemaVersion,
    required Map<String, List<Map<String, dynamic>>> payload,
  }) async =>
      const {
        'applied': <Map<String, dynamic>>[],
        'rejected': <Map<String, dynamic>>[],
        'conflicts': <Map<String, dynamic>>[],
      };

  @override
  Future<Map<String, dynamic>> syncPullDelta({
    required int clientSchemaVersion,
    required Map<String, dynamic> cursors,
  }) async =>
      const {
        'rows': <String, dynamic>{},
        'has_more': <String, dynamic>{},
        'next_cursors': <String, dynamic>{},
      };
}

final syncRemoteGatewayOverrideProvider =
    Provider<RemoteSyncGateway?>((ref) => null);

final syncControllerProvider =
    NotifierProvider<SyncController, SyncStatusState>(SyncController.new);
