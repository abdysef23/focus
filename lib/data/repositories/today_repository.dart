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
    await _db.transaction(() async {
      for (final date in missedDates) {
        await ensureDailyLog(
          date,
          defaultDayType: markAsOffDays ? 'off' : 'normal',
        );
        if (!markAsOffDays) {
          await generateRecurringTasksForDate(
            date,
            dayCutoffHour: settings.dayCutoffHour,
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
    final clamped = notesText.length > NotesHelper.maxNotesLength
        ? notesText.substring(0, NotesHelper.maxNotesLength)
        : notesText;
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
              t.date.equals(date) &
              t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch()
        .map(_groupTasksWithSubtasks);
  }

  /// Watches incomplete parent tasks (or parents with incomplete subtasks)
  /// from dates strictly earlier than [todayDate] that haven't been carried
  /// over to [todayDate] yet (bounded in SQL).
  Stream<List<TaskWithSubtasks>> watchOverdueTasks(
    String todayDate, {
    int limit = 200,
  }) {
    final query = _db.customSelect(
      '''
      SELECT *
      FROM tasks
      WHERE user_id = ?
        AND deleted_at IS NULL
        AND date < ?
        AND is_completed = 0
        AND id NOT IN (
          SELECT carried_from_task_id
          FROM tasks
          WHERE user_id = ?
            AND date = ?
            AND deleted_at IS NULL
            AND carried_from_task_id IS NOT NULL
        )
      ORDER BY date DESC, priority DESC, sort_order ASC
      LIMIT ?
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(todayDate),
        Variable.withString(userId),
        Variable.withString(todayDate),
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

  /// Watches tasks belonging to a specific [projectId].
  Stream<List<TaskWithSubtasks>> watchProjectTasks(String projectId) {
    return (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.projectId.equals(projectId))
          ..orderBy([
            (t) => OrderingTerm.asc(t.isCompleted),
            (t) => OrderingTerm.desc(t.date),
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.asc(t.sortOrder),
          ]))
        .watch()
        .map(_groupTasksWithSubtasks);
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
        (SELECT COUNT(*) FROM inbox_items WHERE user_id = ? AND deleted_at IS NULL AND is_archived = 0) AS inbox_cnt,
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
      readsFrom: {_db.tasks, _db.inboxItems},
    ).watchSingle().map((r) => (
          today: r.read<int>('today_cnt'),
          upcoming: r.read<int>('upcoming_cnt'),
          inbox: r.read<int>('inbox_cnt'),
          completed: r.read<int>('completed_cnt'),
        ));
  }

  /// Watches only the overdue incomplete task count until expanded in UI.
  Stream<int> watchOverdueCount(String todayDate) {
    return _db.customSelect(
      '''
      SELECT COUNT(*) AS cnt
      FROM tasks
      WHERE user_id = ? AND deleted_at IS NULL AND parent_task_id IS NULL AND date < ? AND is_completed = 0
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(todayDate),
      ],
      readsFrom: {_db.tasks},
    ).watchSingle().map((r) => r.read<int>('cnt'));
  }

  /// Moves incomplete top-level tasks older than [olderThanDays] into Inbox
  /// to eliminate stale overdue backlog fatigue. Returns moved task count.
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
              t.isCompleted.equals(false) &
              t.date.isSmallerThanValue(cutoffDate)))
        .get();
    if (oldTasks.isEmpty) return 0;

    final now = UtcTime.now();
    final affectedDates = <String>{};

    await _db.transaction(() async {
      for (final task in oldTasks) {
        affectedDates.add(task.date);
        await _db.into(_db.inboxItems).insert(
              InboxItemsCompanion.insert(
                id: DeterministicUuid.v4(),
                userId: userId,
                title: task.title,
                projectId: Value(task.projectId),
                estimatedMinutes: Value(task.estimatedMinutes),
                priority: Value(task.priority),
                note: Value(task.note),
                createdAt: now,
                updatedAt: now,
              ),
            );
        await (_db.update(_db.tasks)
              ..where((t) =>
                  (t.id.equals(task.id) | t.parentTaskId.equals(task.id)) &
                  t.deletedAt.isNull()))
            .write(
          TasksCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
            isSynced: const Value(false),
          ),
        );
      }
    });

    for (final d in affectedDates) {
      await recomputeDailyStat(d);
    }
    return oldTasks.length;
  }

  static String? _clampTaskNote(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.length > maxTaskNoteLength
        ? trimmed.substring(0, maxTaskNoteLength)
        : trimmed;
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

    await ensureDailyLog(date);
    await assertDayNotFrozen(date);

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
      resolvedProjectId ??= parent.projectId;
    }

    final orderRow = await _db.customSelect(
      'SELECT COALESCE(MAX(sort_order), -1) + 1 AS next_order FROM tasks WHERE user_id = ? AND date = ? AND deleted_at IS NULL',
      variables: [
        Variable.withString(userId),
        Variable.withString(date),
      ],
    ).getSingle();
    final nextOrder = orderRow.read<int>('next_order');

    final id = DeterministicUuid.v4();
    final now = UtcTime.now();
    await _db.into(_db.tasks).insert(
          TasksCompanion.insert(
            id: id,
            userId: userId,
            title: trimmed,
            date: date,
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
    await recomputeDailyStat(date);
    return id;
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
    await assertDayNotFrozen(target.date);

    final now = UtcTime.now();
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

    await assertDayNotFrozen(target.date);
    await ensureDailyLog(targetDate);
    await assertDayNotFrozen(targetDate);

    final sourceDate = target.date;
    final now = UtcTime.now();
    await _db.transaction(() async {
      await (_db.update(_db.tasks)
            ..where((t) => t.parentTaskId.equals(taskId) & t.deletedAt.isNull()))
          .write(
        TasksCompanion(
          date: Value(targetDate),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      await (_db.update(_db.tasks)..where((t) => t.id.equals(taskId))).write(
        TasksCompanion(
          date: Value(targetDate),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    });
    await recomputeDailyStat(sourceDate);
    await recomputeDailyStat(targetDate);
  }

  Future<void> toggleTaskCompletion({
    required String taskId,
    required bool isCompleted,
  }) async {
    final target = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (target == null) return;
    await assertDayNotFrozen(target.date);

    final affectedDate = target.date;
    await _db.transaction(() async {
      final now = UtcTime.now();
      final completedAt = isCompleted ? now : null;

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
    await recomputeDailyStat(affectedDate);
  }

  Future<void> softDeleteTask(String taskId) async {
    final now = UtcTime.now();
    final existing = await (_db.select(_db.tasks)..where((t) => t.id.equals(taskId)))
        .getSingleOrNull();
    if (existing != null) {
      await assertDayNotFrozen(existing.date);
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
    });
    if (existing != null) {
      await recomputeDailyStat(existing.date);
    }
  }

  Future<void> restoreTask(String taskId) async {
    final now = UtcTime.now();
    final existing = await (_db.select(_db.tasks)..where((t) => t.id.equals(taskId)))
        .getSingleOrNull();
    if (existing == null) return;
    await assertDayNotFrozen(existing.date);
    final parentDeletedAt = existing.deletedAt;

    await _db.transaction(() async {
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
    });
    await recomputeDailyStat(existing.date);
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
                date: targetDate,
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
                  date: targetDate,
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

  /// Finds the most recent day before [todayDate] that still has unfinished
  /// leaf tasks not yet carried over to [todayDate].
  Future<CarryoverCandidateSummary?> findCarryoverCandidates(
    String todayDate,
  ) async {
    final previousDay = await (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.date.isSmallerThanValue(todayDate) &
              t.isCompleted.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(1))
        .getSingleOrNull();

    if (previousDay == null) return null;

    final count = await _countUnfinishedNotCarried(
      fromDate: previousDay.date,
      toDate: todayDate,
    );
    if (count == 0) return null;
    return CarryoverCandidateSummary(
      sourceDate: previousDay.date,
      unfinishedLeafCount: count,
    );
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
          await _db.into(_db.tasks).insert(
                TasksCompanion.insert(
                  id: newId,
                  userId: userId,
                  title: parent.title,
                  date: toDate,
                  projectId: Value(parent.projectId),
                  estimatedMinutes: Value(parent.estimatedMinutes),
                  customPomodoroMin: Value(parent.customPomodoroMin),
                  priority: Value(parent.priority),
                  note: Value(parent.note),
                  carriedFromTaskId: Value(parent.id),
                  sortOrder: Value(parent.sortOrder),
                  createdAt: now,
                  updatedAt: now,
                ),
                mode: InsertMode.insertOrIgnore,
              );
          carriedLeaves++;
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
            await _db.into(_db.tasks).insert(
                  TasksCompanion.insert(
                    id: carriedParentId,
                    userId: userId,
                    title: parent.title,
                    date: toDate,
                    projectId: Value(parent.projectId),
                    estimatedMinutes: Value(parent.estimatedMinutes),
                    customPomodoroMin: Value(parent.customPomodoroMin),
                    priority: Value(parent.priority),
                    note: Value(parent.note),
                    carriedFromTaskId: Value(parent.id),
                    sortOrder: Value(parent.sortOrder),
                    createdAt: now,
                    updatedAt: now,
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
          }

          for (final sub in incompleteSubs) {
            final carriedSubId = DeterministicUuid.forCarriedTask(
              carriedFromTaskId: sub.id,
              targetDate: toDate,
            );
            await _db.into(_db.tasks).insert(
                  TasksCompanion.insert(
                    id: carriedSubId,
                    userId: userId,
                    title: sub.title,
                    date: toDate,
                    parentTaskId: Value(carriedParentId),
                    projectId: Value(sub.projectId),
                    estimatedMinutes: Value(sub.estimatedMinutes),
                    customPomodoroMin: Value(sub.customPomodoroMin),
                    priority: Value(sub.priority),
                    note: Value(sub.note),
                    carriedFromTaskId: Value(sub.id),
                    sortOrder: Value(sub.sortOrder),
                    createdAt: now,
                    updatedAt: now,
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
            carriedLeaves++;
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
              .getSingle();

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
        await _db.into(_db.tasks).insert(
              TasksCompanion.insert(
                id: DeterministicUuid.forCarriedTask(
                  carriedFromTaskId: rootTask.id,
                  targetDate: toDate,
                ),
                userId: userId,
                title: rootTask.title,
                date: toDate,
                projectId: Value(rootTask.projectId),
                estimatedMinutes: Value(rootTask.estimatedMinutes),
                customPomodoroMin: Value(rootTask.customPomodoroMin),
                priority: Value(rootTask.priority),
                note: Value(rootTask.note),
                carriedFromTaskId: Value(rootTask.id),
                sortOrder: Value(rootTask.sortOrder),
                createdAt: now,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );
        return true;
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
        await _db.into(_db.tasks).insert(
              TasksCompanion.insert(
                id: carriedParentId,
                userId: userId,
                title: rootTask.title,
                date: toDate,
                projectId: Value(rootTask.projectId),
                estimatedMinutes: Value(rootTask.estimatedMinutes),
                customPomodoroMin: Value(rootTask.customPomodoroMin),
                priority: Value(rootTask.priority),
                note: Value(rootTask.note),
                carriedFromTaskId: Value(rootTask.id),
                sortOrder: Value(rootTask.sortOrder),
                createdAt: now,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      for (final sub in incompleteSubs) {
        await _db.into(_db.tasks).insert(
              TasksCompanion.insert(
                id: DeterministicUuid.forCarriedTask(
                  carriedFromTaskId: sub.id,
                  targetDate: toDate,
                ),
                userId: userId,
                title: sub.title,
                date: toDate,
                parentTaskId: Value(carriedParentId),
                projectId: Value(sub.projectId),
                estimatedMinutes: Value(sub.estimatedMinutes),
                customPomodoroMin: Value(sub.customPomodoroMin),
                priority: Value(sub.priority),
                note: Value(sub.note),
                carriedFromTaskId: Value(sub.id),
                sortOrder: Value(sub.sortOrder),
                createdAt: now,
                updatedAt: now,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      return true;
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
  /// Reactive to both `daily_logs` and `tasks` (bounded to last 90 days).
  Stream<int> watchCurrentStreak(String todayDate) {
    final lowerBoundDate = LogicalDate.addDays(todayDate, -90);
    final trigger = _db.customSelect(
      'SELECT 1',
      readsFrom: {_db.dailyLogs, _db.tasks},
    );

    return trigger.watch().asyncMap((_) async {
      final logs = await (_db.select(_db.dailyLogs)
            ..where((t) =>
                t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.date.isBiggerOrEqualValue(lowerBoundDate) &
                t.date.isSmallerOrEqualValue(todayDate))
            ..orderBy([(t) => OrderingTerm.desc(t.date)])
            ..limit(92))
          .get();

      final completedTasks = await (_db.select(_db.tasks)
            ..where((t) =>
                t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.isCompleted.equals(true) &
                t.date.isBiggerOrEqualValue(lowerBoundDate) &
                t.date.isSmallerOrEqualValue(todayDate)))
          .get();
      final datesWithCompletedTask =
          completedTasks.map((t) => t.date).toSet();

      final logByDate = {for (final l in logs) l.date: l};

      var streak = 0;
      var cursorDate = todayDate;
      for (var i = 0; i < 90; i++) {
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
    });
  }
}

final todayRepositoryProvider = Provider<TodayRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  return TodayRepository(db, userId: userId);
});
