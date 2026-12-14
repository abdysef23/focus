import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/deterministic_uuid.dart';
import '../../core/utils/logical_date.dart';
import '../../core/utils/notes_helper.dart';
import '../../core/utils/pomodoro_math.dart';
import '../../core/utils/utc_time.dart';
import '../../data/local/database.dart';
import '../../data/local/database_provider.dart';
import 'auth_repository.dart';

const String kDefaultLocalUserId = '00000000-0000-0000-0000-000000000001';

class FrozenDayException implements Exception {
  const FrozenDayException(this.date);

  final String date;

  @override
  String toString() =>
      'Day $date is frozen; reopen within 48h or use Carry Over.';
}

class TaskWithSubtasks {
  const TaskWithSubtasks({
    required this.task,
    required this.subtasks,
  });

  final TaskItem task;
  final List<TaskItem> subtasks;

  bool get hasSubtasks => subtasks.isNotEmpty;

  bool get effectiveCompleted =>
      hasSubtasks ? subtasks.every((s) => s.isCompleted) : task.isCompleted;

  int get completedLeafCount => hasSubtasks
      ? subtasks.where((s) => s.isCompleted).length
      : (task.isCompleted ? 1 : 0);

  int get totalLeafCount => hasSubtasks ? subtasks.length : 1;

  int get effectiveEstimatedMinutes {
    if (!hasSubtasks) {
      return task.isCompleted ? 0 : task.estimatedMinutes;
    }
    final subSum = subtasks
        .where((s) => !s.isCompleted)
        .fold<int>(0, (sum, s) => sum + s.estimatedMinutes);
    if (subSum > 0) return subSum;
    return effectiveCompleted ? 0 : task.estimatedMinutes;
  }
}

class RecurringTemplateWithSubtasks {
  const RecurringTemplateWithSubtasks({
    required this.template,
    required this.subtasks,
  });

  final RecurringTask template;
  final List<RecurringTask> subtasks;
}

class DayInitResult {
  const DayInitResult({
    required this.todayDate,
    required this.missedDatesNeedingChoice,
  });

  final String todayDate;
  final List<String> missedDatesNeedingChoice;

  bool get needsAbsencePrompt => missedDatesNeedingChoice.length > 3;
}

class CarryoverCandidateSummary {
  const CarryoverCandidateSummary({
    required this.sourceDate,
    required this.unfinishedLeafCount,
  });

  final String sourceDate;
  final int unfinishedLeafCount;
}

class TaskMoveUndoSnapshot {
  const TaskMoveUndoSnapshot({
    required this.originalRootId,
    required this.previousBucket,
    required this.previousDate,
    required this.previousPlannedWeekStart,
    required this.previousIsTopPriority,
    required this.previousDeferCount,
    required this.childSnapshots,
    this.createdCloneId,
  });

  final String originalRootId;
  final String previousBucket;
  final String? previousDate;
  final String? previousPlannedWeekStart;
  final bool previousIsTopPriority;
  final int previousDeferCount;
  final Map<String, ({bool isTopPriority, int deferCount})> childSnapshots;
  final String? createdCloneId;
}

class TodayRepository {
  TodayRepository(this._db, {this.userId = kDefaultLocalUserId});

  final AppDatabase _db;
  final String userId;

  Future<UserSetting> ensureSettings() async {
    final existing = await (_db.select(_db.settings)
          ..where((t) => t.id.equals(userId)))
        .getSingleOrNull();
    final now = UtcTime.now();
    if (existing != null) {
      if (existing.deletedAt == null) return existing;
      // Revive soft-deleted deterministic settings row rather than ignoring.
      await (_db.update(_db.settings)..where((t) => t.id.equals(existing.id)))
          .write(
        SettingsCompanion(
          deletedAt: const Value(null),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      return (_db.select(_db.settings)..where((t) => t.id.equals(existing.id)))
          .getSingle();
    }

    final companion = SettingsCompanion.insert(
      id: userId,
      userId: userId,
      createdAt: now,
      updatedAt: now,
    );
    await _db.into(_db.settings).insert(
          companion,
          mode: InsertMode.insertOrIgnore,
        );
    return (_db.select(_db.settings)..where((t) => t.id.equals(userId)))
        .getSingle();
  }

  Stream<UserSetting> watchSettings() {
    return (_db.select(_db.settings)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull()))
        .watchSingleOrNull()
        .asyncMap((row) async => row ?? await ensureSettings());
  }

  Future<void> updateSettings({
    int? weekStartDay,
    int? dayCutoffHour,
    String? reminderTime,
    String? morningReminderTime,
    bool clearMorningReminder = false,
    int? streakThresholdDefault,
    int? pomodoroFocusMin,
    int? shortBreakMin,
    int? longBreakMin,
    int? longBreakInterval,
    bool? autoStartPomodoro,
    bool? autoStartBreak,
    bool? disableBreaks,
    int? endingSoonAlertMin,
    int? dailyFocusBudgetMin,
    int? effectiveDayHours,
    int? defaultTaskEstimateMin,
    int? weeklyReviewDay,
  }) async {
    await ensureSettings();
    final now = UtcTime.now();
    await (_db.update(_db.settings)..where((t) => t.id.equals(userId))).write(
      SettingsCompanion(
        weekStartDay:
            weekStartDay != null ? Value(weekStartDay) : const Value.absent(),
        dayCutoffHour:
            dayCutoffHour != null ? Value(dayCutoffHour) : const Value.absent(),
        reminderTime:
            reminderTime != null ? Value(reminderTime) : const Value.absent(),
        morningReminderTime: clearMorningReminder
            ? const Value(null)
            : (morningReminderTime != null
                ? Value(morningReminderTime)
                : const Value.absent()),
        streakThresholdDefault: streakThresholdDefault != null
            ? Value(streakThresholdDefault)
            : const Value.absent(),
        pomodoroFocusMin: pomodoroFocusMin != null
            ? Value(pomodoroFocusMin.clamp(1, 180))
            : const Value.absent(),
        shortBreakMin: shortBreakMin != null
            ? Value(shortBreakMin.clamp(1, 60))
            : const Value.absent(),
        longBreakMin: longBreakMin != null
            ? Value(longBreakMin.clamp(1, 120))
            : const Value.absent(),
        longBreakInterval: longBreakInterval != null
            ? Value(longBreakInterval.clamp(1, 12))
            : const Value.absent(),
        autoStartPomodoro: autoStartPomodoro != null
            ? Value(autoStartPomodoro)
            : const Value.absent(),
        autoStartBreak: autoStartBreak != null
            ? Value(autoStartBreak)
            : const Value.absent(),
        disableBreaks:
            disableBreaks != null ? Value(disableBreaks) : const Value.absent(),
        endingSoonAlertMin: endingSoonAlertMin != null
            ? Value(endingSoonAlertMin.clamp(0, 15))
            : const Value.absent(),
        dailyFocusBudgetMin: dailyFocusBudgetMin != null
            ? Value(dailyFocusBudgetMin.clamp(30, 960))
            : const Value.absent(),
        effectiveDayHours: effectiveDayHours != null
            ? Value(effectiveDayHours.clamp(1, 24))
            : const Value.absent(),
        defaultTaskEstimateMin: defaultTaskEstimateMin != null
            ? Value(defaultTaskEstimateMin.clamp(0, 180))
            : const Value.absent(),
        weeklyReviewDay: weeklyReviewDay != null
            ? Value(weeklyReviewDay.clamp(1, 7))
            : const Value.absent(),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Future<String> computeLogicalToday([DateTime? nowOverride]) async {
    final settings = await ensureSettings();
    return LogicalDate.computeLogicalDate(
      nowOverride ?? DateTime.now(),
      settings.dayCutoffHour,
    );
  }

  static const Duration reopenWindow = Duration(hours: 48);
  static const int maxTaskNoteLength = 2000;

  static bool isDayFrozen(DailyLog? log) => log?.closedAt != null;

  static bool canReopenFrozenDay(DailyLog? log, {DateTime? nowUtc}) {
    if (log == null || log.closedAt == null) return false;
    final now = (nowUtc ?? UtcTime.now()).toUtc();
    return now.difference(log.closedAt!.toUtc()) <= reopenWindow;
  }

  Future<void> assertDayNotFrozen(String date) async {
    final log = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .getSingleOrNull();
    if (log != null && log.closedAt != null) {
      throw FrozenDayException(date);
    }
  }

  /// Automatically freezes any previous open days (`date < todayDate`) that
  /// have not yet been closed.
  Future<void> freezePastOpenDays(String todayDate) async {
    final openPastLogs = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.date.isSmallerThanValue(todayDate) &
              t.closedAt.isNull()))
        .get();
    if (openPastLogs.isEmpty) return;
    final now = UtcTime.now();
    await (_db.update(_db.dailyLogs)
          ..where((t) => t.id.isIn([for (final l in openPastLogs) l.id])))
        .write(
      DailyLogsCompanion(
        closedAt: Value(now),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  /// Reopens a frozen day within 48 hours of `closedAt` and immediately
  /// recomputes its `daily_stats` row.
  Future<void> reopenDay(String date, {DateTime? nowUtc}) async {
    final log = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .getSingleOrNull();
    if (log == null || log.closedAt == null) return;
    if (!canReopenFrozenDay(log, nowUtc: nowUtc)) {
      throw StateError(
        'Cannot reopen a day more than 48 hours after it was closed.',
      );
    }
    final now = (nowUtc ?? UtcTime.now()).toUtc();
    await (_db.update(_db.dailyLogs)..where((t) => t.id.equals(log.id))).write(
      DailyLogsCompanion(
        closedAt: const Value(null),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
    await recomputeDailyStat(date);
  }

  /// Initializes [todayDate] and applies bounded backfill (up to 3 missed
  /// days). When more than 3 days were missed, returns them in
  /// [DayInitResult.missedDatesNeedingChoice] without creating records yet.
  Future<DayInitResult> checkAndInitializeDay(String todayDate) async {
    final settings = await ensureSettings();
    await freezePastOpenDays(todayDate);
    final lastLog = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.date.isSmallerThanValue(todayDate))
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(1))
        .getSingleOrNull();

    List<String> missedForPrompt = const [];

    if (lastLog != null) {
      final missedDates =
          LogicalDate.datesBetweenExclusive(lastLog.date, todayDate);
      if (missedDates.isNotEmpty && missedDates.length <= 3) {
        for (final date in missedDates) {
          await ensureDailyLog(date);
          await generateRecurringTasksForDate(
            date,
            dayCutoffHour: settings.dayCutoffHour,
          );
        }
        // Freeze auto-backfilled past days consistently.
        await freezePastOpenDays(todayDate);
      } else if (missedDates.length > 3) {
        missedForPrompt = missedDates;
      }
    }

    await ensureDailyLog(todayDate);
    await generateRecurringTasksForDate(
      todayDate,
      dayCutoffHour: settings.dayCutoffHour,
    );

    return DayInitResult(
      todayDate: todayDate,
      missedDatesNeedingChoice: missedForPrompt,
    );
  }

  /// Resolves an absence > 3 days according to user choice:
  /// - [markAsOffDays] == true: creates `off` daily logs (no tasks generated).
  /// - [markAsOffDays] == false: creates `normal` logs + recurring tasks.
  Future<void> resolveAbsence({
    required List<String> missedDates,
    required bool markAsOffDays,
  }) async {
    final settings = await ensureSettings();
    final now = UtcTime.now();
    await _db.transaction(() async {
      for (final date in missedDates) {
        final log = await ensureDailyLog(
          date,
          defaultDayType: markAsOffDays ? 'off' : 'normal',
        );
        if (!markAsOffDays) {
          await generateRecurringTasksForDate(
            date,
            dayCutoffHour: settings.dayCutoffHour,
          );
        }
        if (log.closedAt == null) {
          await (_db.update(_db.dailyLogs)..where((t) => t.id.equals(log.id)))
              .write(
            DailyLogsCompanion(
              closedAt: Value(now),
              updatedAt: Value(now),
              isSynced: const Value(false),
            ),
          );
        }
      }
    });
  }

  Future<DailyLog> ensureDailyLog(
    String date, {
    String defaultDayType = 'normal',
  }) async {
    final existing = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .getSingleOrNull();
    if (existing != null) return existing;

    final id = DeterministicUuid.forDailyLog(userId: userId, date: date);
    final now = UtcTime.now();
    final softDeleted = await (_db.select(_db.dailyLogs)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (softDeleted != null) {
      // Revive soft-deleted deterministic daily_log row cleanly.
      await (_db.update(_db.dailyLogs)..where((t) => t.id.equals(id))).write(
        DailyLogsCompanion(
          dayType: Value(defaultDayType),
          closedAt: const Value(null),
          deletedAt: const Value(null),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      return (_db.select(_db.dailyLogs)..where((t) => t.id.equals(id)))
          .getSingle();
    }

    await _db.into(_db.dailyLogs).insert(
          DailyLogsCompanion.insert(
            id: id,
            userId: userId,
            date: date,
            dayType: Value(defaultDayType),
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return (_db.select(_db.dailyLogs)..where((t) => t.id.equals(id)))
        .getSingle();
  }

  Stream<DailyLog?> watchDailyLog(String date) {
    return (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .watchSingleOrNull();
  }

  Future<void> updateNotes({
    required String date,
    required String notesText,
  }) async {
    await ensureDailyLog(date);
    final clamped = NotesHelper.safeClamp(notesText);
    final tags = NotesHelper.extractAndNormalizeTags(clamped);
    final now = UtcTime.now();

    await (_db.update(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .write(
      DailyLogsCompanion(
        notesText: Value(clamped),
        extractedTags: Value(tags),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> appendQuickNote({
    required String date,
    required String lineContent,
  }) async {
    final log = await ensureDailyLog(date);
    final updated = NotesHelper.appendNumberedLine(log.notesText, lineContent);
    await updateNotes(date: date, notesText: updated);
  }

  Future<void> saveDailyCheckIn({
    required String date,
    int? productivityScore,
    int? antiWasteScore,
    String? highlight,
    String? dayType,
    bool freezeDay = true,
  }) async {
    await ensureDailyLog(date);
    final now = UtcTime.now();
    await (_db.update(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .write(
      DailyLogsCompanion(
        productivityScore: productivityScore != null
            ? Value(productivityScore.clamp(0, 10))
            : const Value.absent(),
        antiWasteScore: antiWasteScore != null
            ? Value(antiWasteScore.clamp(0, 10))
            : const Value.absent(),
        highlight: highlight != null
            ? Value(highlight.trim().isEmpty ? null : highlight.trim())
            : const Value.absent(),
        dayType: dayType != null ? Value(dayType) : const Value.absent(),
        closedAt: freezeDay ? Value(now) : const Value.absent(),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
    await recomputeDailyStat(date);
  }

  /// Atomically closes [todayDate] (freezing [daily_stats] FIRST so historical
  /// completion % stays locked) and optionally creates Carry-Over Copies for
  /// remaining incomplete tasks on [tomorrowDate].
  Future<void> closeDayWithCarryover({
    required String todayDate,
    required String tomorrowDate,
    int? productivityScore,
    int? antiWasteScore,
    String? highlight,
    String? dayType,
    bool carryOverToTomorrow = true,
  }) async {
    await saveDailyCheckIn(
      date: todayDate,
      productivityScore: productivityScore,
      antiWasteScore: antiWasteScore,
      highlight: highlight,
      dayType: dayType,
      freezeDay: true,
    );
    if (carryOverToTomorrow) {
      await carryOverUnfinishedTasks(
        fromDate: todayDate,
        toDate: tomorrowDate,
      );
    }
  }

  Future<void> setDayType({
    required String date,
    required String dayType,
  }) async {
    await ensureDailyLog(date);
    final now = UtcTime.now();
    await (_db.update(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .write(
      DailyLogsCompanion(
        dayType: Value(dayType),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
    await recomputeDailyStat(date);
  }

  Stream<List<TaskWithSubtasks>> watchDayTasks(String date) {
    return (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.bucket.equals('scheduled') &
              t.date.equals(date) &
              t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.desc(t.isTopPriority),
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch()
        .map(_groupTasksWithSubtasks);
  }

  /// Watches top-level tasks & subtasks inside a non-date bucket (`this_week` or `someday`).
  Stream<List<TaskWithSubtasks>> watchBucketTasks(
    String bucket, {
    String? plannedWeekStart,
  }) {
    return (_db.select(_db.tasks)
          ..where((t) {
            var pred = t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.bucket.equals(bucket);
            if (plannedWeekStart != null) {
              pred = pred & t.plannedWeekStart.equals(plannedWeekStart);
            }
            return pred;
          })
          ..orderBy([
            (t) => OrderingTerm.asc(t.isCompleted),
            (t) => OrderingTerm.desc(t.isTopPriority),
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch()
        .map(_groupTasksWithSubtasks);
  }

  /// Watches scheduled tasks across [startDate..endDate] grouped by `YYYY-MM-DD`.
  Stream<Map<String, List<TaskWithSubtasks>>> watchWeekScheduledTasks(
    String startDate,
    String endDate,
  ) {
    return (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.bucket.equals('scheduled') &
              t.date.isBiggerOrEqualValue(startDate) &
              t.date.isSmallerOrEqualValue(endDate))
          ..orderBy([
            (t) => OrderingTerm.asc(t.date),
            (t) => OrderingTerm.asc(t.isCompleted),
            (t) => OrderingTerm.desc(t.isTopPriority),
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.sortOrder),
          ]))
        .watch()
        .map((rows) {
      final grouped = _groupTasksWithSubtasks(rows);
      final map = <String, List<TaskWithSubtasks>>{};
      for (final item in grouped) {
        final d = item.task.date;
        if (d != null) {
          map.putIfAbsent(d, () => []).add(item);
        }
      }
      return map;
    });
  }

  static const String _overdueParentsPredicateSql = '''
    user_id = ?
      AND deleted_at IS NULL
      AND parent_task_id IS NULL
      AND bucket = 'scheduled'
      AND date IS NOT NULL
      AND date < ?
      AND is_completed = 0
      AND id NOT IN (
        SELECT carried_from_task_id
        FROM tasks
        WHERE user_id = ?
          AND deleted_at IS NULL
          AND carried_from_task_id IS NOT NULL
      )
      AND (
        NOT EXISTS (
          SELECT 1 FROM tasks c
          WHERE c.parent_task_id = tasks.id
            AND c.deleted_at IS NULL
        )
        OR EXISTS (
          SELECT 1 FROM tasks c
          WHERE c.parent_task_id = tasks.id
            AND c.deleted_at IS NULL
            AND c.is_completed = 0
        )
      )
  ''';

  /// Watches incomplete parent tasks (or parents with incomplete subtasks)
  /// from scheduled dates strictly earlier than [todayDate] that haven't been
  /// carried over to any live bucket yet (bounded in SQL).
  Stream<List<TaskWithSubtasks>> watchOverdueTasks(
    String todayDate, {
    int limit = 200,
  }) {
    final query = _db.customSelect(
      '''
      WITH overdue_parents AS (
        SELECT id
        FROM tasks
        WHERE $_overdueParentsPredicateSql
        ORDER BY date DESC, priority DESC, sort_order ASC
        LIMIT ?
      )
      SELECT *
      FROM tasks
      WHERE id IN (SELECT id FROM overdue_parents)
         OR (parent_task_id IN (SELECT id FROM overdue_parents) AND deleted_at IS NULL)
      ORDER BY date DESC, priority DESC, sort_order ASC
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(todayDate),
        Variable.withString(userId),
        Variable.withInt(limit),
      ],
      readsFrom: {_db.tasks},
    );

    return query.watch().map((rows) {
      final mapped = [for (final r in rows) _db.tasks.map(r.data)];
      final grouped = _groupTasksWithSubtasks(mapped);
      return [for (final item in grouped) if (!item.effectiveCompleted) item];
    });
  }

  /// Watches `this_week` tasks left over from weeks strictly before
  /// [currentWeekStart].
  Stream<List<TaskWithSubtasks>> watchPreviousWeekLeftovers(
    String currentWeekStart,
  ) {
    final query = _db.customSelect(
      '''
      WITH leftover_parents AS (
        SELECT id
        FROM tasks
        WHERE user_id = ?
          AND deleted_at IS NULL
          AND parent_task_id IS NULL
          AND bucket = 'this_week'
          AND planned_week_start IS NOT NULL
          AND planned_week_start < ?
          AND is_completed = 0
        ORDER BY planned_week_start ASC, is_top_priority DESC, priority DESC, sort_order ASC
        LIMIT 200
      )
      SELECT *
      FROM tasks
      WHERE id IN (SELECT id FROM leftover_parents)
         OR (parent_task_id IN (SELECT id FROM leftover_parents) AND deleted_at IS NULL)
      ORDER BY planned_week_start ASC, is_top_priority DESC, priority DESC, sort_order ASC
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(currentWeekStart),
      ],
      readsFrom: {_db.tasks},
    );

    return query.watch().map((rows) {
      final mapped = [for (final r in rows) _db.tasks.map(r.data)];
      final grouped = _groupTasksWithSubtasks(mapped);
      return [for (final item in grouped) if (!item.effectiveCompleted) item];
    });
  }

  /// Watches upcoming tasks (`date > todayDate`).
  Stream<List<TaskWithSubtasks>> watchUpcomingTasks(String todayDate) {
    return (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.date.isBiggerThanValue(todayDate))
          ..orderBy([
            (t) => OrderingTerm.asc(t.date),
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.sortOrder),
          ])
          ..limit(200))
        .watch()
        .map(_groupTasksWithSubtasks);
  }

  /// Watches completed tasks across dates (most recent first, bounded in SQL).
  Stream<List<TaskWithSubtasks>> watchCompletedTasks({int limit = 100}) {
    return (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.isCompleted.equals(true))
          ..orderBy([
            (t) => OrderingTerm.desc(t.date),
            (t) => OrderingTerm.desc(t.completedAt),
            (t) => OrderingTerm.asc(t.sortOrder),
          ])
          ..limit(limit))
        .watch()
        .map(_groupTasksWithSubtasks);
  }

  /// Watches tasks belonging to a specific [projectId] with bounded parent
  /// pagination while keeping all subtasks of included parents intact.
  Stream<List<TaskWithSubtasks>> watchProjectTasks(
    String projectId, {
    int limit = 100,
  }) {
    final query = _db.customSelect(
      '''
      WITH paged_parents AS (
        SELECT id
        FROM tasks
        WHERE user_id = ?
          AND deleted_at IS NULL
          AND parent_task_id IS NULL
          AND project_id = ?
        ORDER BY is_completed ASC, COALESCE(date, planned_week_start, '') DESC, priority DESC, sort_order ASC
        LIMIT ?
      )
      SELECT *
      FROM tasks
      WHERE id IN (SELECT id FROM paged_parents)
         OR (parent_task_id IN (SELECT id FROM paged_parents) AND deleted_at IS NULL)
      ORDER BY is_completed ASC, COALESCE(date, planned_week_start, '') DESC, priority DESC, sort_order ASC
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(projectId),
        Variable.withInt(limit),
      ],
      readsFrom: {_db.tasks},
    );
    return query
        .watch()
        .map((rows) => _groupTasksWithSubtasks([for (final r in rows) _db.tasks.map(r.data)]));
  }

  Future<TaskItem?> getTaskById(String taskId) {
    return (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
  }

  /// Watches incomplete tasks for the Pomodoro timer task picker.
  Stream<List<TaskItem>> watchIncompleteTasksForPicker({
    String? todayDate,
    String? projectId,
  }) {
    return (_db.select(_db.tasks)
          ..where((t) {
            var pred = t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.isCompleted.equals(false);
            if (todayDate != null) {
              pred = pred & t.date.equals(todayDate);
            }
            if (projectId != null) {
              pred = pred & t.projectId.equals(projectId);
            }
            return pred;
          })
          ..orderBy([
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch();
  }

  static List<TaskWithSubtasks> _groupTasksWithSubtasks(List<TaskItem> rows) {
    final parents = <TaskItem>[];
    final byParent = <String, List<TaskItem>>{};

    for (final row in rows) {
      if (row.parentTaskId == null) {
        parents.add(row);
      } else {
        byParent.putIfAbsent(row.parentTaskId!, () => []).add(row);
      }
    }

    return [
      for (final parent in parents)
        TaskWithSubtasks(
          task: parent,
          subtasks: byParent[parent.id] ?? const [],
        ),
    ];
  }

  /// Watches lightweight SQL COUNT(*) totals for the 4 Tasks Hub smart lists.
  Stream<({int today, int upcoming, int inbox, int completed})> watchHubCounts(
    String todayDate,
  ) {
    return _db.customSelect(
      '''
      SELECT
        (SELECT COUNT(*) FROM tasks WHERE user_id = ? AND deleted_at IS NULL AND parent_task_id IS NULL AND date = ?) AS today_cnt,
        (SELECT COUNT(*) FROM tasks WHERE user_id = ? AND deleted_at IS NULL AND parent_task_id IS NULL AND date > ? AND is_completed = 0) AS upcoming_cnt,
        (SELECT COUNT(*) FROM tasks WHERE user_id = ? AND deleted_at IS NULL AND parent_task_id IS NULL AND bucket = 'inbox' AND is_completed = 0) AS inbox_cnt,
        (SELECT COUNT(*) FROM tasks WHERE user_id = ? AND deleted_at IS NULL AND parent_task_id IS NULL AND is_completed = 1) AS completed_cnt
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(todayDate),
        Variable.withString(userId),
        Variable.withString(todayDate),
        Variable.withString(userId),
        Variable.withString(userId),
      ],
      readsFrom: {_db.tasks},
    ).watchSingle().map((r) => (
          today: r.read<int>('today_cnt'),
          upcoming: r.read<int>('upcoming_cnt'),
          inbox: r.read<int>('inbox_cnt'),
          completed: r.read<int>('completed_cnt'),
        ));
  }

  /// Watches the overdue incomplete task count derived from the exact same
  /// exclusion rule as [watchOverdueTasks].
  Stream<int> watchOverdueCount(String todayDate) {
    return _db.customSelect(
      '''
      SELECT COUNT(*) AS cnt
      FROM tasks
      WHERE $_overdueParentsPredicateSql
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(todayDate),
        Variable.withString(userId),
      ],
      readsFrom: {_db.tasks},
    ).watchSingle().map((r) => r.read<int>('cnt'));
  }

  /// Moves incomplete top-level tasks older than [olderThanDays] into Inbox
  /// while respecting frozen days (Carry-Over Copy instead of mutating frozen
  /// history) and preserving subtasks inside one transaction.
  Future<int> moveOldOverdueToInbox(
    String todayDate, {
    int olderThanDays = 7,
  }) async {
    final cutoffDate = LogicalDate.addDays(todayDate, -olderThanDays);
    final oldTasks = await (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.parentTaskId.isNull() &
              t.bucket.equals('scheduled') &
              t.date.isNotNull() &
              t.isCompleted.equals(false) &
              t.date.isSmallerThanValue(cutoffDate)))
        .get();
    if (oldTasks.isEmpty) return 0;

    final now = UtcTime.now();
    final affectedDates = <String>{};
    var movedOrCopied = 0;

    final sourceDates = {
      for (final t in oldTasks)
        if (t.date != null) t.date!,
    };
    final logs = await (_db.select(_db.dailyLogs)
          ..where((l) =>
              l.userId.equals(userId) &
              l.date.isIn(sourceDates.toList()) &
              l.deletedAt.isNull()))
        .get();
    final frozenDates = {
      for (final l in logs)
        if (l.closedAt != null) l.date,
    };

    final existingCarried = await (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.carriedFromTaskId.isNotNull()))
        .get();
    final alreadyCarriedIds = {
      for (final t in existingCarried) t.carriedFromTaskId!,
    };

    await _db.transaction(() async {
      for (final task in oldTasks) {
        final subs = await (_db.select(_db.tasks)
              ..where((t) =>
                  t.parentTaskId.equals(task.id) & t.deletedAt.isNull()))
            .get();
        if (subs.isNotEmpty && subs.every((s) => s.isCompleted)) {
          continue;
        }

        final isFrozen = task.date != null && frozenDates.contains(task.date);
        if (isFrozen) {
          if (alreadyCarriedIds.contains(task.id)) continue;
          final copyParentId = DeterministicUuid.v4();
          await _db.into(_db.tasks).insert(
                TasksCompanion.insert(
                  id: copyParentId,
                  userId: userId,
                  title: task.title,
                  date: const Value(null),
                  bucket: const Value('inbox'),
                  plannedWeekStart: const Value(null),
                  projectId: Value(task.projectId),
                  estimatedMinutes: Value(task.estimatedMinutes),
                  customPomodoroMin: Value(task.customPomodoroMin),
                  priority: Value(task.priority),
                  note: Value(task.note),
                  carriedFromTaskId: Value(task.id),
                  deferCount: Value(task.deferCount + 1),
                  sortOrder: Value(task.sortOrder),
                  createdAt: now,
                  updatedAt: now,
                ),
              );
          for (final sub in subs.where((s) => !s.isCompleted)) {
            await _db.into(_db.tasks).insert(
                  TasksCompanion.insert(
                    id: DeterministicUuid.v4(),
                    userId: userId,
                    title: sub.title,
                    date: const Value(null),
                    bucket: const Value('inbox'),
                    plannedWeekStart: const Value(null),
                    parentTaskId: Value(copyParentId),
                    projectId: Value(sub.projectId),
                    estimatedMinutes: Value(sub.estimatedMinutes),
                    customPomodoroMin: Value(sub.customPomodoroMin),
                    priority: Value(sub.priority),
                    note: Value(sub.note),
                    carriedFromTaskId: Value(sub.id),
                    deferCount: Value(sub.deferCount + 1),
                    sortOrder: Value(sub.sortOrder),
                    createdAt: now,
                    updatedAt: now,
                  ),
                );
          }
          alreadyCarriedIds.add(task.id);
          movedOrCopied++;
        } else {
          if (task.date != null) {
            affectedDates.add(task.date!);
          }
          await (_db.update(_db.tasks)
                ..where((t) =>
                    (t.id.equals(task.id) | t.parentTaskId.equals(task.id)) &
                    t.deletedAt.isNull()))
              .write(
            TasksCompanion(
              bucket: const Value('inbox'),
              date: const Value(null),
              plannedWeekStart: const Value(null),
              isTopPriority: const Value(false),
              updatedAt: Value(now),
              isSynced: const Value(false),
            ),
          );
          movedOrCopied++;
        }
      }
    });

    for (final d in affectedDates) {
      await recomputeDailyStat(d);
    }
    return movedOrCopied;
  }

  static String? _clampTaskNote(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.length > maxTaskNoteLength
        ? trimmed.substring(0, maxTaskNoteLength)
        : trimmed;
  }

  Future<String> addTaskInBucket({
    required String title,
    required String bucket,
    String? date,
    String? plannedWeekStart,
    String? parentTaskId,
    String? projectId,
    int estimatedMinutes = 0,
    int? customPomodoroMin,
    int priority = 0,
    String? note,
    bool isTopPriority = false,
  }) async {
    final valid = switch (bucket) {
      'scheduled' => date != null && plannedWeekStart == null,
      'this_week' => date == null && plannedWeekStart != null,
      'inbox' || 'someday' => date == null && plannedWeekStart == null,
      _ => false,
    };
    if (!valid) {
      throw ArgumentError(
        'Invalid bucket destination matrix: bucket=$bucket, date=$date, week=$plannedWeekStart',
      );
    }
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Task title cannot be empty.');
    }

    var resolvedBucket = bucket;
    var resolvedDate = date;
    var resolvedWeekStart = plannedWeekStart;
    var resolvedProjectId = projectId;
    if (parentTaskId != null) {
      final parent = await (_db.select(_db.tasks)
            ..where((t) => t.id.equals(parentTaskId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (parent == null) {
        throw StateError('Parent task does not exist.');
      }
      if (parent.parentTaskId != null) {
        throw StateError('Subtasks are limited to 1 level only.');
      }
      resolvedBucket = parent.bucket;
      resolvedDate = parent.date;
      resolvedWeekStart = parent.plannedWeekStart;
      resolvedProjectId ??= parent.projectId;
    }

    if (resolvedBucket == 'scheduled' && resolvedDate != null) {
      await ensureDailyLog(resolvedDate);
      await assertDayNotFrozen(resolvedDate);
    }

    final nextOrderRow = await _db.customSelect(
      parentTaskId != null
          ? 'SELECT COALESCE(MAX(sort_order), -1) + 1 AS next_order FROM tasks WHERE user_id = ? AND parent_task_id = ? AND deleted_at IS NULL'
          : 'SELECT COALESCE(MAX(sort_order), -1) + 1 AS next_order FROM tasks WHERE user_id = ? AND bucket = ? AND deleted_at IS NULL',
      variables: [
        Variable.withString(userId),
        Variable.withString(parentTaskId ?? resolvedBucket),
      ],
    ).getSingle();
    final nextOrder = nextOrderRow.read<int>('next_order');

    final id = DeterministicUuid.v4();
    final now = UtcTime.now();
    await _db.transaction(() async {
      await _db.into(_db.tasks).insert(
            TasksCompanion.insert(
              id: id,
              userId: userId,
              title: trimmed,
              bucket: Value(resolvedBucket),
              date: Value(resolvedDate),
              plannedWeekStart: Value(resolvedWeekStart),
              parentTaskId: Value(parentTaskId),
              projectId: Value(resolvedProjectId),
              estimatedMinutes: Value(estimatedMinutes.clamp(0, 1440)),
              customPomodoroMin: Value(customPomodoroMin?.clamp(1, 180)),
              priority: Value(priority.clamp(0, 3)),
              note: Value(_clampTaskNote(note)),
              isTopPriority: Value(isTopPriority),
              sortOrder: Value(nextOrder),
              createdAt: now,
              updatedAt: now,
            ),
          );
      if (parentTaskId != null) {
        await _syncParentCompletionState(parentTaskId, now);
      }
    });
    if (resolvedBucket == 'scheduled' && resolvedDate != null) {
      await recomputeDailyStat(resolvedDate);
    }
    return id;
  }

  /// Toggles `is_top_priority` for a top-level task, enforcing at most 3
  /// pinned top priorities per scheduled day.
  Future<bool> setTaskTopPriority({
    required String taskId,
    required bool isTopPriority,
  }) async {
    final target = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (target == null) return false;
    if (target.date != null) {
      await assertDayNotFrozen(target.date!);
    }

    if (isTopPriority && !target.isTopPriority) {
      if (target.bucket == 'scheduled' && target.date != null) {
        final existingPinned = await (_db.select(_db.tasks)
              ..where((t) =>
                  t.userId.equals(userId) &
                  t.deletedAt.isNull() &
                  t.parentTaskId.isNull() &
                  t.bucket.equals('scheduled') &
                  t.date.equals(target.date!) &
                  t.isCompleted.equals(false) &
                  t.isTopPriority.equals(true)))
            .get();
        if (existingPinned.length >= 3) {
          return false;
        }
      }
    }

    await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
      TasksCompanion(
        isTopPriority: Value(isTopPriority),
        updatedAt: Value(UtcTime.now()),
        isSynced: const Value(false),
      ),
    );
    return true;
  }

  Future<String> addTask({
    required String date,
    required String title,
    String? parentTaskId,
    String? projectId,
    int estimatedMinutes = 0,
    int? customPomodoroMin,
    int priority = 0,
    String? note,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Task title cannot be empty.');
    }

    var resolvedBucket = 'scheduled';
    String? resolvedDate = date;
    String? resolvedWeekStart;
    var resolvedProjectId = projectId;
    if (parentTaskId != null) {
      final parent = await (_db.select(_db.tasks)
            ..where((t) => t.id.equals(parentTaskId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (parent == null) {
        throw StateError('Parent task does not exist.');
      }
      if (parent.parentTaskId != null) {
        throw StateError('Subtasks are limited to 1 level only.');
      }
      resolvedBucket = parent.bucket;
      resolvedDate = parent.date;
      resolvedWeekStart = parent.plannedWeekStart;
      resolvedProjectId ??= parent.projectId;
    }

    if (resolvedBucket == 'scheduled' && resolvedDate != null) {
      await ensureDailyLog(resolvedDate);
      await assertDayNotFrozen(resolvedDate);
    }

    final orderRow = await _db.customSelect(
      parentTaskId != null
          ? 'SELECT COALESCE(MAX(sort_order), -1) + 1 AS next_order FROM tasks WHERE user_id = ? AND parent_task_id = ? AND deleted_at IS NULL'
          : 'SELECT COALESCE(MAX(sort_order), -1) + 1 AS next_order FROM tasks WHERE user_id = ? AND date = ? AND deleted_at IS NULL',
      variables: [
        Variable.withString(userId),
        Variable.withString(parentTaskId ?? resolvedDate ?? ''),
      ],
    ).getSingle();
    final nextOrder = orderRow.read<int>('next_order');

    final id = DeterministicUuid.v4();
    final now = UtcTime.now();
    await _db.transaction(() async {
      await _db.into(_db.tasks).insert(
            TasksCompanion.insert(
              id: id,
              userId: userId,
              title: trimmed,
              bucket: Value(resolvedBucket),
              date: Value(resolvedDate),
              plannedWeekStart: Value(resolvedWeekStart),
              parentTaskId: Value(parentTaskId),
              projectId: Value(resolvedProjectId),
              estimatedMinutes: Value(estimatedMinutes.clamp(0, 1440)),
              customPomodoroMin: Value(customPomodoroMin?.clamp(1, 180)),
              priority: Value(priority.clamp(0, 3)),
              note: Value(_clampTaskNote(note)),
              sortOrder: Value(nextOrder),
              createdAt: now,
              updatedAt: now,
            ),
          );
      if (parentTaskId != null) {
        await _syncParentCompletionState(parentTaskId, now);
      }
    });
    if (resolvedBucket == 'scheduled' && resolvedDate != null) {
      await recomputeDailyStat(resolvedDate);
    }
    return id;
  }

  Future<void> _syncParentCompletionState(
    String parentTaskId,
    DateTime now,
  ) async {
    final siblings = await (_db.select(_db.tasks)
          ..where(
              (t) => t.parentTaskId.equals(parentTaskId) & t.deletedAt.isNull()))
        .get();
    if (siblings.isEmpty) return;
    final allDone = siblings.every((s) => s.isCompleted);
    await (_db.update(_db.tasks)..where((t) => t.id.equals(parentTaskId))).write(
      TasksCompanion(
        isCompleted: Value(allDone),
        completedAt: Value(allDone ? now : null),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> updateTask({
    required String taskId,
    String? title,
    String? projectId,
    bool clearProjectId = false,
    int? estimatedMinutes,
    int? customPomodoroMin,
    bool clearCustomPomodoroMin = false,
    int? priority,
    String? note,
    bool clearNote = false,
  }) async {
    final target = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (target == null) return;
    if (target.date != null) {
      await assertDayNotFrozen(target.date!);
    }

    final now = UtcTime.now();
    await _db.transaction(() async {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
        TasksCompanion(
          title: title != null && title.trim().isNotEmpty
              ? Value(title.trim())
              : const Value.absent(),
          projectId: clearProjectId
              ? const Value(null)
              : (projectId != null ? Value(projectId) : const Value.absent()),
          estimatedMinutes: estimatedMinutes != null
              ? Value(estimatedMinutes.clamp(0, 1440))
              : const Value.absent(),
          customPomodoroMin: clearCustomPomodoroMin
              ? const Value(null)
              : (customPomodoroMin != null
                  ? Value(customPomodoroMin.clamp(1, 180))
                  : const Value.absent()),
          priority: priority != null
              ? Value(priority.clamp(0, 3))
              : const Value.absent(),
          note: clearNote
              ? const Value(null)
              : (note != null ? Value(_clampTaskNote(note)) : const Value.absent()),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      if (target.parentTaskId == null && (clearProjectId || projectId != null)) {
        await (_db.update(_db.tasks)
              ..where((t) =>
                  t.parentTaskId.equals(taskId) & t.deletedAt.isNull()))
            .write(
          TasksCompanion(
            projectId: clearProjectId
                ? const Value(null)
                : Value(projectId),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      }
    });
  }

  /// Promotes a task (and its whole parent/subtask family) from an unscheduled
  /// bucket (`inbox` / `someday` / `this_week`) into `scheduled` on [todayDate].
  Future<String?> promoteUnscheduledTaskToToday({
    required String taskId,
    required String todayDate,
  }) async {
    final target = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (target == null) return null;

    final root = target.parentTaskId == null
        ? target
        : await (_db.select(_db.tasks)
              ..where(
                  (t) => t.id.equals(target.parentTaskId!) & t.deletedAt.isNull()))
            .getSingleOrNull();
    if (root == null) return null;

    if (root.bucket == 'scheduled' && root.date != null) {
      return root.date;
    }

    await ensureDailyLog(todayDate);
    await assertDayNotFrozen(todayDate);

    final now = UtcTime.now();
    await _db.transaction(() async {
      await (_db.update(_db.tasks)
            ..where((t) =>
                (t.id.equals(root.id) | t.parentTaskId.equals(root.id)) &
                t.deletedAt.isNull()))
          .write(
        TasksCompanion(
          bucket: const Value('scheduled'),
          date: Value(todayDate),
          plannedWeekStart: const Value(null),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    });
    await recomputeDailyStat(todayDate);
    return todayDate;
  }

  /// Moves a task tree (parent + all subtasks) to [targetBucket].
  ///
  /// - Preserves frozen source days by creating a Carry-Over Copy (parent +
  ///   incomplete subtasks) with `deferCount + 1` instead of mutating history.
  /// - On open days or unscheduled buckets, updates parent + all children in one
  ///   transaction, resets `isTopPriority`, and increments `deferCount` only when
  ///   deferring from `scheduled` to a later date or to `this_week` (or from
  ///   `this_week` to a later week).
  Future<void> moveTaskBucket({
    required String taskId,
    required String targetBucket,
    String? targetDate,
    String? targetPlannedWeekStart,
  }) async {
    await moveTaskBucketWithUndo(
      taskId: taskId,
      targetBucket: targetBucket,
      targetDate: targetDate,
      targetPlannedWeekStart: targetPlannedWeekStart,
    );
  }

  /// Moves a task tree and returns a [TaskMoveUndoSnapshot] enabling lossless
  /// Undo (both for open-day direct moves and frozen-day Carry-Over Copies).
  Future<TaskMoveUndoSnapshot?> moveTaskBucketWithUndo({
    required String taskId,
    required String targetBucket,
    String? targetDate,
    String? targetPlannedWeekStart,
  }) async {
    final valid = switch (targetBucket) {
      'scheduled' => targetDate != null && targetPlannedWeekStart == null,
      'this_week' => targetDate == null && targetPlannedWeekStart != null,
      'inbox' || 'someday' => targetDate == null && targetPlannedWeekStart == null,
      _ => false,
    };
    if (!valid) {
      throw ArgumentError(
        'Invalid bucket destination matrix: bucket=$targetBucket, date=$targetDate, week=$targetPlannedWeekStart',
      );
    }

    final target = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (target == null) return null;

    final root = target.parentTaskId == null
        ? target
        : await (_db.select(_db.tasks)
              ..where(
                  (t) => t.id.equals(target.parentTaskId!) & t.deletedAt.isNull()))
            .getSingleOrNull();
    if (root == null) return null;

    if (root.bucket == targetBucket &&
        root.date == targetDate &&
        root.plannedWeekStart == targetPlannedWeekStart) {
      return null;
    }

    if (targetBucket == 'scheduled' && targetDate != null) {
      await ensureDailyLog(targetDate);
      await assertDayNotFrozen(targetDate);
    }

    var sourceFrozen = false;
    if (root.bucket == 'scheduled' && root.date != null) {
      final log = await (_db.select(_db.dailyLogs)
            ..where((l) =>
                l.userId.equals(userId) &
                l.date.equals(root.date!) &
                l.deletedAt.isNull()))
          .getSingleOrNull();
      sourceFrozen = isDayFrozen(log);
    }

    final now = UtcTime.now();

    if (sourceFrozen) {
      final subs = await (_db.select(_db.tasks)
            ..where((t) =>
                t.parentTaskId.equals(root.id) & t.deletedAt.isNull()))
          .get();
      if ((subs.isEmpty && root.isCompleted) ||
          (subs.isNotEmpty && subs.every((s) => s.isCompleted))) {
        return null;
      }

      // Avoid duplicating if already carried into the same target destination.
      final existingClones = await (_db.select(_db.tasks)
            ..where((t) =>
                t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.carriedFromTaskId.equals(root.id) &
                t.bucket.equals(targetBucket)))
          .get();
      final alreadyAtTarget = existingClones.any(
        (c) =>
            c.date == targetDate &&
            c.plannedWeekStart == targetPlannedWeekStart,
      );
      if (alreadyAtTarget) return null;

      late final String createdCloneId;
      await _db.transaction(() async {
        createdCloneId = targetBucket == 'scheduled' && targetDate != null
            ? DeterministicUuid.forCarriedTask(
                carriedFromTaskId: root.id,
                targetDate: targetDate,
              )
            : DeterministicUuid.v4();

        await _insertOrReviveCarriedTask(
          id: createdCloneId,
          source: root,
          targetBucket: targetBucket,
          targetDate: targetDate,
          targetPlannedWeekStart: targetPlannedWeekStart,
          now: now,
        );

        for (final sub in subs.where((s) => !s.isCompleted)) {
          final copySubId = targetBucket == 'scheduled' && targetDate != null
              ? DeterministicUuid.forCarriedTask(
                  carriedFromTaskId: sub.id,
                  targetDate: targetDate,
                )
              : DeterministicUuid.v4();
          await _insertOrReviveCarriedTask(
            id: copySubId,
            source: sub,
            targetBucket: targetBucket,
            targetDate: targetDate,
            targetPlannedWeekStart: targetPlannedWeekStart,
            parentTaskId: createdCloneId,
            now: now,
          );
        }
      });
      if (targetBucket == 'scheduled' && targetDate != null) {
        await recomputeDailyStat(targetDate);
      }
      return TaskMoveUndoSnapshot(
        originalRootId: root.id,
        previousBucket: root.bucket,
        previousDate: root.date,
        previousPlannedWeekStart: root.plannedWeekStart,
        previousIsTopPriority: root.isTopPriority,
        previousDeferCount: root.deferCount,
        childSnapshots: const {},
        createdCloneId: createdCloneId,
      );
    }

    final shouldIncrementDefer = (root.bucket == 'scheduled' &&
            targetBucket == 'scheduled' &&
            root.date != null &&
            targetDate != null &&
            targetDate.compareTo(root.date!) > 0) ||
        (root.bucket == 'scheduled' && targetBucket == 'this_week') ||
        (root.bucket == 'this_week' &&
            targetBucket == 'this_week' &&
            root.plannedWeekStart != null &&
            targetPlannedWeekStart != null &&
            targetPlannedWeekStart.compareTo(root.plannedWeekStart!) > 0);

    final children = await (_db.select(_db.tasks)
          ..where((t) =>
              t.parentTaskId.equals(root.id) & t.deletedAt.isNull()))
        .get();
    final childSnapshots = {
      for (final c in children)
        c.id: (isTopPriority: c.isTopPriority, deferCount: c.deferCount),
    };

    final sourceDate = root.bucket == 'scheduled' ? root.date : null;
    await _db.transaction(() async {
      // Prevent duplication if an uncompleted carry-over clone for this task tree
      // already exists on the destination date.
      if (targetBucket == 'scheduled' && targetDate != null) {
        final treeSourceIds = {root.id, for (final c in children) c.id};
        await (_db.update(_db.tasks)
              ..where((t) =>
                  t.userId.equals(userId) &
                  t.bucket.equals('scheduled') &
                  t.date.equals(targetDate) &
                  t.deletedAt.isNull() &
                  t.isCompleted.equals(false) &
                  t.carriedFromTaskId.isIn(treeSourceIds)))
            .write(
          TasksCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      }

      await (_db.update(_db.tasks)..where((t) => t.id.equals(root.id))).write(
        TasksCompanion(
          bucket: Value(targetBucket),
          date: Value(targetDate),
          plannedWeekStart: Value(targetPlannedWeekStart),
          isTopPriority: const Value(false),
          deferCount: shouldIncrementDefer
              ? Value(root.deferCount + 1)
              : const Value.absent(),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      for (final child in children) {
        await (_db.update(_db.tasks)..where((t) => t.id.equals(child.id)))
            .write(
          TasksCompanion(
            bucket: Value(targetBucket),
            date: Value(targetDate),
            plannedWeekStart: Value(targetPlannedWeekStart),
            isTopPriority: const Value(false),
            deferCount: shouldIncrementDefer
                ? Value(child.deferCount + 1)
                : const Value.absent(),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      }
    });
    if (sourceDate != null) {
      await recomputeDailyStat(sourceDate);
    }
    if (targetBucket == 'scheduled' && targetDate != null) {
      await recomputeDailyStat(targetDate);
    }
    return TaskMoveUndoSnapshot(
      originalRootId: root.id,
      previousBucket: root.bucket,
      previousDate: root.date,
      previousPlannedWeekStart: root.plannedWeekStart,
      previousIsTopPriority: root.isTopPriority,
      previousDeferCount: root.deferCount,
      childSnapshots: childSnapshots,
    );
  }

  /// Undoes a previous [moveTaskBucketWithUndo] using [snapshot], blocking
  /// restoration onto or deletion from a frozen day via [FrozenDayException].
  Future<void> undoTaskMove(TaskMoveUndoSnapshot snapshot) async {
    final now = UtcTime.now();

    if (snapshot.createdCloneId != null) {
      final clone = await getTaskById(snapshot.createdCloneId!);
      if (clone == null) return;
      if (clone.bucket == 'scheduled' && clone.date != null) {
        await assertDayNotFrozen(clone.date!);
      }
      await _db.transaction(() async {
        await (_db.update(_db.tasks)
              ..where((t) =>
                  (t.id.equals(clone.id) | t.parentTaskId.equals(clone.id)) &
                  t.deletedAt.isNull()))
            .write(
          TasksCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      });
      if (clone.bucket == 'scheduled' && clone.date != null) {
        await recomputeDailyStat(clone.date!);
      }
      return;
    }

    final current = await getTaskById(snapshot.originalRootId);
    if (current == null) return;
    if (current.bucket == 'scheduled' && current.date != null) {
      await assertDayNotFrozen(current.date!);
    }
    if (snapshot.previousBucket == 'scheduled' &&
        snapshot.previousDate != null) {
      await ensureDailyLog(snapshot.previousDate!);
      await assertDayNotFrozen(snapshot.previousDate!);
    }

    final currentDate = current.bucket == 'scheduled' ? current.date : null;
    await _db.transaction(() async {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(current.id)))
          .write(
        TasksCompanion(
          bucket: Value(snapshot.previousBucket),
          date: Value(snapshot.previousDate),
          plannedWeekStart: Value(snapshot.previousPlannedWeekStart),
          isTopPriority: Value(snapshot.previousIsTopPriority),
          deferCount: Value(snapshot.previousDeferCount),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      final children = await (_db.select(_db.tasks)
            ..where((t) =>
                t.parentTaskId.equals(current.id) & t.deletedAt.isNull()))
          .get();
      for (final child in children) {
        final childSnap = snapshot.childSnapshots[child.id];
        await (_db.update(_db.tasks)..where((t) => t.id.equals(child.id)))
            .write(
          TasksCompanion(
            bucket: Value(snapshot.previousBucket),
            date: Value(snapshot.previousDate),
            plannedWeekStart: Value(snapshot.previousPlannedWeekStart),
            isTopPriority: Value(childSnap?.isTopPriority ?? false),
            deferCount: Value(childSnap?.deferCount ?? child.deferCount),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      }
    });
    if (currentDate != null) {
      await recomputeDailyStat(currentDate);
    }
    if (snapshot.previousBucket == 'scheduled' &&
        snapshot.previousDate != null) {
      await recomputeDailyStat(snapshot.previousDate!);
    }
  }

  /// Reschedules a task (and its subtasks if parent) to [targetDate].
  /// Rejected if either the source date or target date is frozen.
  Future<void> rescheduleTaskDate({
    required String taskId,
    required String targetDate,
  }) async {
    final target = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (target == null || target.date == targetDate) return;

    if (target.date != null) {
      await assertDayNotFrozen(target.date!);
    }
    await moveTaskBucket(
      taskId: taskId,
      targetBucket: 'scheduled',
      targetDate: targetDate,
    );
  }

  Future<void> toggleTaskCompletion({
    required String taskId,
    required bool isCompleted,
    String? logicalTodayDate,
  }) async {
    final target = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (target == null) return;

    final root = target.parentTaskId == null
        ? target
        : await (_db.select(_db.tasks)
              ..where((t) =>
                  t.id.equals(target.parentTaskId!) & t.deletedAt.isNull()))
            .getSingleOrNull();

    final needsPromote = isCompleted &&
        root != null &&
        (root.bucket != 'scheduled' || root.date == null);
    final promotedDate =
        needsPromote ? (logicalTodayDate ?? await computeLogicalToday()) : null;

    if (target.date != null) {
      await assertDayNotFrozen(target.date!);
    }
    if (promotedDate != null) {
      await ensureDailyLog(promotedDate);
      await assertDayNotFrozen(promotedDate);
    }

    final affectedDate = promotedDate ?? target.date;
    await _db.transaction(() async {
      final now = UtcTime.now();
      final completedAt = isCompleted ? now : null;

      if (needsPromote && promotedDate != null) {
        await (_db.update(_db.tasks)
              ..where((t) =>
                  (t.id.equals(root.id) | t.parentTaskId.equals(root.id)) &
                  t.deletedAt.isNull()))
            .write(
          TasksCompanion(
            bucket: const Value('scheduled'),
            date: Value(promotedDate),
            plannedWeekStart: const Value(null),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      }

      final children = await (_db.select(_db.tasks)
            ..where((t) =>
                t.parentTaskId.equals(taskId) & t.deletedAt.isNull()))
          .get();

      if (children.isNotEmpty) {
        for (final child in children) {
          await (_db.update(_db.tasks)..where((t) => t.id.equals(child.id)))
              .write(
            TasksCompanion(
              isCompleted: Value(isCompleted),
              completedAt: Value(completedAt),
              updatedAt: Value(now),
              isSynced: const Value(false),
            ),
          );
        }
      }

      await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
        TasksCompanion(
          isCompleted: Value(isCompleted),
          completedAt: Value(completedAt),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );

      // If this was a subtask, automatically sync parent completion state.
      if (target.parentTaskId != null) {
        final siblings = await (_db.select(_db.tasks)
              ..where((t) =>
                  t.parentTaskId.equals(target.parentTaskId!) &
                  t.deletedAt.isNull()))
            .get();
        final allDone = siblings.isNotEmpty && siblings.every((s) => s.isCompleted);
        await (_db.update(_db.tasks)
              ..where((t) => t.id.equals(target.parentTaskId!)))
            .write(
          TasksCompanion(
            isCompleted: Value(allDone),
            completedAt: Value(allDone ? now : null),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      }
    });
    if (affectedDate != null) {
      await recomputeDailyStat(affectedDate);
    }
  }

  Future<void> softDeleteTask(String taskId) async {
    final now = UtcTime.now();
    final existing = await (_db.select(_db.tasks)..where((t) => t.id.equals(taskId)))
        .getSingleOrNull();
    if (existing != null && existing.date != null) {
      await assertDayNotFrozen(existing.date!);
    }
    await _db.transaction(() async {
      await (_db.update(_db.tasks)
            ..where((t) => t.parentTaskId.equals(taskId) & t.deletedAt.isNull()))
          .write(
        TasksCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
        TasksCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      if (existing?.parentTaskId != null) {
        await _syncParentCompletionState(existing!.parentTaskId!, now);
      }
    });
    if (existing != null && existing.date != null) {
      await recomputeDailyStat(existing.date!);
    }
  }

  Future<void> restoreTask(String taskId) async {
    final now = UtcTime.now();
    final existing = await (_db.select(_db.tasks)..where((t) => t.id.equals(taskId)))
        .getSingleOrNull();
    if (existing == null) return;
    if (existing.date != null) {
      await assertDayNotFrozen(existing.date!);
    }
    TaskItem? parentToRevive;
    if (existing.parentTaskId != null) {
      final parent = await (_db.select(_db.tasks)
            ..where((t) => t.id.equals(existing.parentTaskId!)))
          .getSingleOrNull();
      if (parent != null && parent.deletedAt != null) {
        if (parent.date != null) {
          await assertDayNotFrozen(parent.date!);
        }
        parentToRevive = parent;
      }
    }
    final parentDeletedAt = existing.deletedAt;

    await _db.transaction(() async {
      if (parentToRevive != null) {
        await (_db.update(_db.tasks)
              ..where((t) => t.id.equals(parentToRevive!.id)))
            .write(
          TasksCompanion(
            deletedAt: const Value(null),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      }
      await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
        TasksCompanion(
          deletedAt: const Value(null),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      if (parentDeletedAt != null) {
        await (_db.update(_db.tasks)
              ..where((t) =>
                  t.parentTaskId.equals(taskId) &
                  t.deletedAt.equalsValue(parentDeletedAt)))
            .write(
          TasksCompanion(
            deletedAt: const Value(null),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      }
      if (existing.parentTaskId != null) {
        await _syncParentCompletionState(existing.parentTaskId!, now);
      }
    });
    if (existing.date != null) {
      await recomputeDailyStat(existing.date!);
    }
  }

  /// Generates idempotent task instances for [targetDate] from active recurring
  /// templates whose `days_of_week` include [targetDate]'s ISO weekday and
  /// whose `created_at` logical date is `<= targetDate`.
  Future<void> generateRecurringTasksForDate(
    String targetDate, {
    int? dayCutoffHour,
  }) async {
    final cutoff = dayCutoffHour ?? (await ensureSettings()).dayCutoffHour;
    final weekday = LogicalDate.isoWeekday(targetDate);

    final templates = await (_db.select(_db.recurringTasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.isActive.equals(true) &
              t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();

    final parents =
        templates.where((t) => t.parentRecurringId == null).toList();
    final childrenByParent = <String, List<RecurringTask>>{};
    for (final t in templates) {
      if (t.parentRecurringId != null) {
        childrenByParent.putIfAbsent(t.parentRecurringId!, () => []).add(t);
      }
    }

    await _db.transaction(() async {
      final now = UtcTime.now();
      for (final parent in parents) {
        final templateCreatedDate = LogicalDate.computeLogicalDate(
          parent.createdAt.toLocal(),
          cutoff,
        );
        if (targetDate.compareTo(templateCreatedDate) < 0) continue;
        if (!parent.daysOfWeek.contains(weekday)) continue;

        final parentInstanceId = DeterministicUuid.forRecurringTaskInstance(
          recurringTaskId: parent.id,
          date: targetDate,
        );

        await _db.into(_db.tasks).insert(
              TasksCompanion.insert(
                id: parentInstanceId,
                userId: userId,
                title: parent.title,
                date: Value(targetDate),
                recurringTaskId: Value(parent.id),
                sortOrder: Value(parent.sortOrder),
                createdAt: now,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );

        final subs = childrenByParent[parent.id] ?? const [];
        for (final sub in subs) {
          final subCreatedDate = LogicalDate.computeLogicalDate(
            sub.createdAt.toLocal(),
            cutoff,
          );
          if (targetDate.compareTo(subCreatedDate) < 0) continue;

          final subInstanceId = DeterministicUuid.forRecurringTaskInstance(
            recurringTaskId: sub.id,
            date: targetDate,
          );
          await _db.into(_db.tasks).insert(
                TasksCompanion.insert(
                  id: subInstanceId,
                  userId: userId,
                  title: sub.title,
                  date: Value(targetDate),
                  parentTaskId: Value(parentInstanceId),
                  recurringTaskId: Value(sub.id),
                  sortOrder: Value(sub.sortOrder),
                  createdAt: now,
                  updatedAt: now,
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
      }
    });
    await recomputeDailyStat(targetDate);
  }

  Stream<List<RecurringTemplateWithSubtasks>> watchRecurringTemplates() {
    return (_db.select(_db.recurringTasks)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch()
        .map((rows) {
      final parents = <RecurringTask>[];
      final byParent = <String, List<RecurringTask>>{};
      for (final row in rows) {
        if (row.parentRecurringId == null) {
          parents.add(row);
        } else {
          byParent.putIfAbsent(row.parentRecurringId!, () => []).add(row);
        }
      }
      return [
        for (final p in parents)
          RecurringTemplateWithSubtasks(
            template: p,
            subtasks: byParent[p.id] ?? const [],
          ),
      ];
    });
  }

  Future<void> createRecurringTemplate({
    required String title,
    required List<int> daysOfWeek,
    List<String> subtaskTitles = const [],
    String? currentTodayDate,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Recurring task title cannot be empty.');
    }
    final validDays = daysOfWeek.where((d) => d >= 1 && d <= 7).toSet().toList()
      ..sort();
    if (validDays.isEmpty) {
      throw ArgumentError('At least one weekday must be selected.');
    }

    final parentId = DeterministicUuid.v4();
    final now = UtcTime.now();

    await _db.transaction(() async {
      await _db.into(_db.recurringTasks).insert(
            RecurringTasksCompanion.insert(
              id: parentId,
              userId: userId,
              title: trimmed,
              daysOfWeek: Value(validDays),
              createdAt: now,
              updatedAt: now,
            ),
          );

      for (var i = 0; i < subtaskTitles.length; i++) {
        final subTitle = subtaskTitles[i].trim();
        if (subTitle.isEmpty) continue;
        await _db.into(_db.recurringTasks).insert(
              RecurringTasksCompanion.insert(
                id: DeterministicUuid.v4(),
                userId: userId,
                title: subTitle,
                daysOfWeek: Value(validDays),
                parentRecurringId: Value(parentId),
                sortOrder: Value(i),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }
    });

    if (currentTodayDate != null) {
      await generateRecurringTasksForDate(currentTodayDate);
    }
  }

  Future<void> toggleRecurringTemplateActive(String id, bool isActive) async {
    final now = UtcTime.now();
    await (_db.update(_db.recurringTasks)..where((t) => t.id.equals(id))).write(
      RecurringTasksCompanion(
        isActive: Value(isActive),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> softDeleteRecurringTemplate(String id) async {
    final now = UtcTime.now();
    await _db.transaction(() async {
      await (_db.update(_db.recurringTasks)
            ..where(
                (t) => t.parentRecurringId.equals(id) & t.deletedAt.isNull()))
          .write(
        RecurringTasksCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      await (_db.update(_db.recurringTasks)..where((t) => t.id.equals(id)))
          .write(
        RecurringTasksCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    });
  }

  Future<bool> _insertOrReviveCarriedTask({
    required String id,
    required TaskItem source,
    required String targetBucket,
    String? targetDate,
    String? targetPlannedWeekStart,
    String? parentTaskId,
    required DateTime now,
  }) async {
    final existing = await (_db.select(_db.tasks)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (existing != null) {
      if (existing.deletedAt == null) return false;
      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(
          title: Value(source.title),
          bucket: Value(targetBucket),
          date: Value(targetDate),
          plannedWeekStart: Value(targetPlannedWeekStart),
          parentTaskId: Value(parentTaskId),
          projectId: Value(source.projectId),
          estimatedMinutes: Value(source.estimatedMinutes),
          customPomodoroMin: Value(source.customPomodoroMin),
          priority: Value(source.priority),
          note: Value(source.note),
          carriedFromTaskId: Value(source.id),
          isTopPriority: const Value(false),
          deferCount: Value(source.deferCount + 1),
          sortOrder: Value(source.sortOrder),
          isCompleted: const Value(false),
          completedAt: const Value(null),
          deletedAt: const Value(null),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      return true;
    }
    await _db.into(_db.tasks).insert(
          TasksCompanion.insert(
            id: id,
            userId: userId,
            title: source.title,
            bucket: Value(targetBucket),
            date: Value(targetDate),
            plannedWeekStart: Value(targetPlannedWeekStart),
            parentTaskId: Value(parentTaskId),
            projectId: Value(source.projectId),
            estimatedMinutes: Value(source.estimatedMinutes),
            customPomodoroMin: Value(source.customPomodoroMin),
            priority: Value(source.priority),
            note: Value(source.note),
            carriedFromTaskId: Value(source.id),
            isTopPriority: const Value(false),
            deferCount: Value(source.deferCount + 1),
            sortOrder: Value(source.sortOrder),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return true;
  }

  /// Finds the most recent day before [todayDate] that still has unfinished
  /// leaf tasks not yet carried over to [todayDate].
  Future<CarryoverCandidateSummary?> findCarryoverCandidates(
    String todayDate,
  ) async {
    final rows = await _db.customSelect(
      '''
      SELECT DISTINCT date
      FROM tasks
      WHERE user_id = ? AND deleted_at IS NULL AND bucket = 'scheduled'
        AND date IS NOT NULL AND date < ? AND is_completed = 0
      ORDER BY date DESC
      LIMIT 30
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(todayDate),
      ],
    ).get();

    for (final row in rows) {
      final candidateDate = row.read<String>('date');
      final count = await _countUnfinishedNotCarried(
        fromDate: candidateDate,
        toDate: todayDate,
      );
      if (count > 0) {
        return CarryoverCandidateSummary(
          sourceDate: candidateDate,
          unfinishedLeafCount: count,
        );
      }
    }
    return null;
  }

  Future<int> _countUnfinishedNotCarried({
    required String fromDate,
    required String toDate,
  }) async {
    final sourceTasks = await (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(fromDate) &
              t.deletedAt.isNull()))
        .get();
    final targetCarried = await (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(toDate) &
              t.deletedAt.isNull() &
              t.carriedFromTaskId.isNotNull()))
        .get();
    final alreadyCarriedIds =
        targetCarried.map((t) => t.carriedFromTaskId!).toSet();

    final childrenByParent = <String, List<TaskItem>>{};
    for (final t in sourceTasks) {
      if (t.parentTaskId != null) {
        childrenByParent.putIfAbsent(t.parentTaskId!, () => []).add(t);
      }
    }

    var count = 0;
    for (final t in sourceTasks.where((t) => t.parentTaskId == null)) {
      final subs = childrenByParent[t.id] ?? const [];
      if (subs.isEmpty) {
        if (!t.isCompleted && !alreadyCarriedIds.contains(t.id)) {
          count++;
        }
      } else {
        for (final sub in subs) {
          if (!sub.isCompleted && !alreadyCarriedIds.contains(sub.id)) {
            count++;
          }
        }
      }
    }
    return count;
  }

  /// Carries over unfinished leaf tasks from [fromDate] to [toDate].
  ///
  /// - Standalone incomplete tasks are copied with `carried_from_task_id`.
  /// - Parent tasks with subtasks copy the parent + ONLY incomplete subtasks.
  /// - Never modifies [fromDate] tasks or completion percentage.
  /// - Prevents duplicate carryover of the same task to [toDate].
  Future<int> carryOverUnfinishedTasks({
    required String fromDate,
    required String toDate,
  }) async {
    if (fromDate == toDate) return 0;
    await ensureDailyLog(toDate);
    await assertDayNotFrozen(toDate);

    final carried = await _db.transaction(() async {
      final sourceTasks = await (_db.select(_db.tasks)
            ..where((t) =>
                t.userId.equals(userId) &
                t.date.equals(fromDate) &
                t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.asc(t.sortOrder),
              (t) => OrderingTerm.asc(t.createdAt),
            ]))
          .get();

      final targetCarried = await (_db.select(_db.tasks)
            ..where((t) =>
                t.userId.equals(userId) &
                t.date.equals(toDate) &
                t.deletedAt.isNull() &
                t.carriedFromTaskId.isNotNull()))
          .get();

      final existingByCarriedId = <String, TaskItem>{
        for (final t in targetCarried) t.carriedFromTaskId!: t,
      };

      final childrenByParent = <String, List<TaskItem>>{};
      for (final t in sourceTasks) {
        if (t.parentTaskId != null) {
          childrenByParent.putIfAbsent(t.parentTaskId!, () => []).add(t);
        }
      }

      var carriedLeaves = 0;
      final now = UtcTime.now();

      for (final parent in sourceTasks.where((t) => t.parentTaskId == null)) {
        final subs = childrenByParent[parent.id] ?? const [];
        if (subs.isEmpty) {
          if (parent.isCompleted ||
              existingByCarriedId.containsKey(parent.id)) {
            continue;
          }
          final newId = DeterministicUuid.forCarriedTask(
            carriedFromTaskId: parent.id,
            targetDate: toDate,
          );
          final didCarry = await _insertOrReviveCarriedTask(
            id: newId,
            source: parent,
            targetBucket: 'scheduled',
            targetDate: toDate,
            now: now,
          );
          if (didCarry) carriedLeaves++;
        } else {
          final incompleteSubs = subs
              .where(
                (s) => !s.isCompleted && !existingByCarriedId.containsKey(s.id),
              )
              .toList();
          if (incompleteSubs.isEmpty) continue;

          final carriedParentId = existingByCarriedId[parent.id]?.id ??
              DeterministicUuid.forCarriedTask(
                carriedFromTaskId: parent.id,
                targetDate: toDate,
              );

          if (!existingByCarriedId.containsKey(parent.id)) {
            await _insertOrReviveCarriedTask(
              id: carriedParentId,
              source: parent,
              targetBucket: 'scheduled',
              targetDate: toDate,
              now: now,
            );
          }

          for (final sub in incompleteSubs) {
            final carriedSubId = DeterministicUuid.forCarriedTask(
              carriedFromTaskId: sub.id,
              targetDate: toDate,
            );
            final didCarrySub = await _insertOrReviveCarriedTask(
              id: carriedSubId,
              source: sub,
              targetBucket: 'scheduled',
              targetDate: toDate,
              parentTaskId: carriedParentId,
              now: now,
            );
            if (didCarrySub) carriedLeaves++;
          }
        }
      }

      return carriedLeaves;
    });
    if (carried > 0) {
      await recomputeDailyStat(toDate);
    }
    return carried;
  }

  /// Carries over a single top-level task (and only its incomplete subtasks if
  /// any) to [toDate], preventing duplicates via `carried_from_task_id`.
  Future<bool> carryOverSingleTask({
    required String taskId,
    required String toDate,
  }) async {
    await ensureDailyLog(toDate);
    await assertDayNotFrozen(toDate);

    final carried = await _db.transaction(() async {
      final task = await (_db.select(_db.tasks)
            ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (task == null || task.date == toDate) return false;

      final rootTask = task.parentTaskId == null
          ? task
          : await (_db.select(_db.tasks)
                ..where((t) =>
                    t.id.equals(task.parentTaskId!) & t.deletedAt.isNull()))
              .getSingleOrNull();
      if (rootTask == null) return false;

      final targetCarried = await (_db.select(_db.tasks)
            ..where((t) =>
                t.userId.equals(userId) &
                t.date.equals(toDate) &
                t.deletedAt.isNull() &
                t.carriedFromTaskId.isNotNull()))
          .get();
      final existingByCarriedId = <String, TaskItem>{
        for (final t in targetCarried) t.carriedFromTaskId!: t,
      };

      final now = UtcTime.now();
      final subs = await (_db.select(_db.tasks)
            ..where((t) =>
                t.parentTaskId.equals(rootTask.id) & t.deletedAt.isNull()))
          .get();

      if (subs.isEmpty) {
        if (rootTask.isCompleted ||
            existingByCarriedId.containsKey(rootTask.id)) {
          return false;
        }
        return _insertOrReviveCarriedTask(
          id: DeterministicUuid.forCarriedTask(
            carriedFromTaskId: rootTask.id,
            targetDate: toDate,
          ),
          source: rootTask,
          targetBucket: 'scheduled',
          targetDate: toDate,
          now: now,
        );
      }

      final incompleteSubs = subs
          .where((s) =>
              !s.isCompleted &&
              !existingByCarriedId.containsKey(s.id) &&
              (task.parentTaskId == null || s.id == task.id))
          .toList();
      if (incompleteSubs.isEmpty) return false;

      final carriedParentId = existingByCarriedId[rootTask.id]?.id ??
          DeterministicUuid.forCarriedTask(
            carriedFromTaskId: rootTask.id,
            targetDate: toDate,
          );
      if (!existingByCarriedId.containsKey(rootTask.id)) {
        await _insertOrReviveCarriedTask(
          id: carriedParentId,
          source: rootTask,
          targetBucket: 'scheduled',
          targetDate: toDate,
          now: now,
        );
      }
      var anyCarried = false;
      for (final sub in incompleteSubs) {
        final ok = await _insertOrReviveCarriedTask(
          id: DeterministicUuid.forCarriedTask(
            carriedFromTaskId: sub.id,
            targetDate: toDate,
          ),
          source: sub,
          targetBucket: 'scheduled',
          targetDate: toDate,
          parentTaskId: carriedParentId,
          now: now,
        );
        if (ok) anyCarried = true;
      }
      return anyCarried;
    });
    if (carried) {
      await recomputeDailyStat(toDate);
    }
    return carried;
  }

  Stream<List<TimeWasteEntry>> watchDayTimeWaste(String date) {
    return (_db.select(_db.timeWasteEntries)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]))
        .watch();
  }

  Future<String> addTimeWaste({
    required String date,
    required String reason,
    required int minutes,
    String? note,
  }) async {
    await ensureDailyLog(date);
    final id = DeterministicUuid.v4();
    final now = UtcTime.now();
    await _db.into(_db.timeWasteEntries).insert(
          TimeWasteEntriesCompanion.insert(
            id: id,
            userId: userId,
            date: date,
            reason: reason.trim(),
            minutes: minutes,
            note: Value(note?.trim().isEmpty == true ? null : note?.trim()),
            occurredAt: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
    await recomputeDailyStat(date);
    return id;
  }

  Future<void> softDeleteTimeWaste(String id) async {
    final now = UtcTime.now();
    final existing = await (_db.select(_db.timeWasteEntries)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    await (_db.update(_db.timeWasteEntries)..where((t) => t.id.equals(id)))
        .write(
      TimeWasteEntriesCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
    if (existing != null) {
      await recomputeDailyStat(existing.date);
    }
  }

  Future<void> restoreTimeWaste(String id) async {
    final now = UtcTime.now();
    final existing = await (_db.select(_db.timeWasteEntries)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    await (_db.update(_db.timeWasteEntries)..where((t) => t.id.equals(id)))
        .write(
      TimeWasteEntriesCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
    if (existing != null) {
      await recomputeDailyStat(existing.date);
    }
  }

  /// Recomputes and caches leaf task counts, wasted minutes, and focus minutes
  /// for [date] in the local-only `daily_stats` table (Section 11.12).
  Future<void> recomputeDailyStat(String date) async {
    final tasks = await (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.bucket.equals('scheduled') &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .get();

    final childrenByParent = <String, List<TaskItem>>{};
    for (final t in tasks) {
      if (t.parentTaskId != null) {
        childrenByParent.putIfAbsent(t.parentTaskId!, () => []).add(t);
      }
    }

    var completedLeaves = 0;
    var totalLeaves = 0;
    for (final parent in tasks.where((t) => t.parentTaskId == null)) {
      final subs = childrenByParent[parent.id] ?? const [];
      if (subs.isEmpty) {
        totalLeaves++;
        if (parent.isCompleted) completedLeaves++;
      } else {
        totalLeaves += subs.length;
        completedLeaves += subs.where((s) => s.isCompleted).length;
      }
    }

    final wasteRows = await (_db.select(_db.timeWasteEntries)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .get();
    final wastedMin = wasteRows.fold<int>(0, (sum, e) => sum + e.minutes);

    final pomodoroRows = await (_db.select(_db.pomodoroSessions)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.kind.equals('focus') &
              t.deletedAt.isNull()))
        .get();
    final focusMin = PomodoroMath.mergedFocusSeconds(pomodoroRows) ~/ 60;

    await _db.into(_db.dailyStats).insertOnConflictUpdate(
          DailyStatsCompanion.insert(
            userId: userId,
            date: date,
            completedTasks: Value(completedLeaves),
            totalTasks: Value(totalLeaves),
            wastedMinutes: Value(wastedMin),
            focusMinutes: Value(focusMin),
            updatedAt: UtcTime.now(),
          ),
        );
  }

  /// Computes the active accountability streak ending at or before [todayDate].
  /// Off days (`day_type = 'off'`) never break the streak.
  /// Narrowly reactive to score/day_type/completed-task changes (ignores
  /// `notes_text`-only edits via `.distinct()`).
  Stream<int> watchCurrentStreak(String todayDate) {
    final trigger = _db.customSelect(
      '''
      SELECT
        COALESCE((
          SELECT COUNT(*) || ':' ||
                 COALESCE(SUM(CASE WHEN day_type = 'off' THEN 1 ELSE 0 END), 0) || ':' ||
                 COALESCE(SUM(CASE WHEN productivity_score IS NOT NULL OR anti_waste_score IS NOT NULL THEN 1 ELSE 0 END), 0) || ':' ||
                 COALESCE(SUM(CASE WHEN deleted_at IS NULL THEN 1 ELSE 0 END), 0) || ':' ||
                 COALESCE(MAX(server_updated_at), '')
          FROM daily_logs
          WHERE user_id = ? AND date <= ?
        ), '') || '|' ||
        COALESCE((
          SELECT COUNT(*) || ':' || COUNT(DISTINCT date)
          FROM tasks
          WHERE user_id = ? AND deleted_at IS NULL AND is_completed = 1 AND date <= ?
        ), '') AS sig
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(todayDate),
        Variable.withString(userId),
        Variable.withString(todayDate),
      ],
      readsFrom: {_db.dailyLogs, _db.tasks},
    );

    return trigger
        .watchSingle()
        .map((r) => r.read<String>('sig'))
        .distinct()
        .asyncMap((_) async {
      final logs = await (_db.select(_db.dailyLogs)
            ..where((t) =>
                t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.date.isSmallerOrEqualValue(todayDate))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .get();

      final completedTasks = await (_db.select(_db.tasks)
            ..where((t) =>
                t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.isCompleted.equals(true) &
                t.date.isSmallerOrEqualValue(todayDate)))
          .get();
      final datesWithCompletedTask = <String>{
        for (final t in completedTasks)
          if (t.date != null) t.date!,
      };

      final logByDate = {for (final l in logs) l.date: l};
      var earliestDate = todayDate;
      for (final l in logs) {
        if (l.date.compareTo(earliestDate) < 0) earliestDate = l.date;
      }
      for (final d in datesWithCompletedTask) {
        if (d.compareTo(earliestDate) < 0) earliestDate = d;
      }

      var streak = 0;
      var cursorDate = todayDate;
      while (cursorDate.compareTo(earliestDate) >= 0) {
        final log = logByDate[cursorDate];
        if (log == null) {
          if (cursorDate == todayDate) {
            cursorDate = LogicalDate.addDays(cursorDate, -1);
            continue;
          }
          break;
        }

        if (log.dayType == 'off') {
          cursorDate = LogicalDate.addDays(cursorDate, -1);
          continue;
        }

        final isCheckedIn =
            log.productivityScore != null || log.antiWasteScore != null;
        final hasDoneTask = datesWithCompletedTask.contains(cursorDate);
        if (isCheckedIn || hasDoneTask) {
          streak++;
          cursorDate = LogicalDate.addDays(cursorDate, -1);
        } else if (cursorDate == todayDate) {
          cursorDate = LogicalDate.addDays(cursorDate, -1);
        } else {
          break;
        }
      }
      return streak;
    }).distinct();
  }

  /// Breaks down an un-frozen task into 1-level smaller subtasks atomically.
  Future<void> splitTaskIntoSubtasks({
    required String parentTaskId,
    required List<String> subtaskTitles,
  }) async {
    final cleaned = [
      for (final raw in subtaskTitles)
        if (raw.trim().isNotEmpty) raw.trim(),
    ];
    if (cleaned.isEmpty) return;

    final parent = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(parentTaskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (parent == null) return;
    if (parent.parentTaskId != null) {
      throw StateError('Subtasks are limited to 1 level only.');
    }
    if (parent.bucket == 'scheduled' && parent.date != null) {
      await assertDayNotFrozen(parent.date!);
    }

    final baseOrderRow = await _db.customSelect(
      'SELECT COALESCE(MAX(sort_order), -1) + 1 AS base_order FROM tasks WHERE user_id = ? AND parent_task_id = ? AND deleted_at IS NULL',
      variables: [
        Variable.withString(userId),
        Variable.withString(parent.id),
      ],
    ).getSingle();
    final baseOrder = baseOrderRow.read<int>('base_order');

    final now = UtcTime.now();
    await _db.transaction(() async {
      for (var i = 0; i < cleaned.length; i++) {
        await _db.into(_db.tasks).insert(
              TasksCompanion.insert(
                id: DeterministicUuid.v4(),
                userId: userId,
                title: cleaned[i],
                bucket: Value(parent.bucket),
                date: Value(parent.date),
                plannedWeekStart: Value(parent.plannedWeekStart),
                parentTaskId: Value(parent.id),
                projectId: Value(parent.projectId),
                sortOrder: Value(baseOrder + i),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }
      await (_db.update(_db.tasks)..where((t) => t.id.equals(parent.id))).write(
        TasksCompanion(
          isCompleted: const Value(false),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    });

    if (parent.bucket == 'scheduled' && parent.date != null) {
      await recomputeDailyStat(parent.date!);
    }
  }

  /// Streams the active [WeeklyReview] for [weekStartDate] (`YYYY-MM-DD`).
  Stream<WeeklyReview?> watchWeeklyReview(String weekStartDate) {
    return (_db.select(_db.weeklyReviews)
          ..where((t) =>
              t.userId.equals(userId) &
              t.weekStartDate.equals(weekStartDate) &
              t.deletedAt.isNull())
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Inserts or updates a weekly review note synced cleanly to Supabase.
  Future<void> saveWeeklyReview({
    required String weekStartDate,
    required String nextWeekAdjustment,
  }) async {
    final now = UtcTime.now();
    final deterministicId = DeterministicUuid.forWeeklyReview(
      userId: userId,
      weekStartDate: weekStartDate,
    );
    final existing = await (_db.select(_db.weeklyReviews)
          ..where((t) => t.id.equals(deterministicId)))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.weeklyReviews).insert(
            WeeklyReviewsCompanion.insert(
              id: deterministicId,
              userId: userId,
              weekStartDate: weekStartDate,
              nextWeekAdjustment: Value(nextWeekAdjustment.trim()),
              createdAt: now,
              updatedAt: now,
              isSynced: const Value(false),
            ),
          );
    } else {
      await (_db.update(_db.weeklyReviews)
            ..where((t) => t.id.equals(deterministicId)))
          .write(
        WeeklyReviewsCompanion(
          nextWeekAdjustment: Value(nextWeekAdjustment.trim()),
          deletedAt: const Value(null),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    }
  }
}

final todayRepositoryProvider = Provider<TodayRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  return TodayRepository(db, userId: userId);
});
