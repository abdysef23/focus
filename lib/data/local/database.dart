import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'local_backup_service.dart';

part 'database.g.dart';

/// Stores all DateTime fields strictly as UTC ISO-8601 strings in SQLite.
class UtcDateTimeConverter extends TypeConverter<DateTime, String> {
  const UtcDateTimeConverter();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse(fromDb).toUtc();

  @override
  String toSql(DateTime value) => value.toUtc().toIso8601String();
}

/// Stores `List<String>` fields (e.g. extracted hashtags) as JSON arrays.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb);
    if (decoded is List) {
      return decoded.map((e) => e.toString()).toList();
    }
    return const [];
  }

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// Stores `List<int>` fields (e.g. ISO weekdays 1..7) as JSON arrays.
class IntListConverter extends TypeConverter<List<int>, String> {
  const IntListConverter();

  @override
  List<int> fromSql(String fromDb) {
    final decoded = jsonDecode(fromDb);
    if (decoded is List) {
      return decoded.map((e) => (e as num).toInt()).toList();
    }
    return const [];
  }

  @override
  String toSql(List<int> value) => jsonEncode(value);
}

@DataClassName('UserSetting')
class Settings extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  IntColumn get weekStartDay => integer().withDefault(const Constant(6))();
  IntColumn get dayCutoffHour => integer().withDefault(const Constant(4))();
  TextColumn get reminderTime => text().withDefault(const Constant('21:30'))();
  TextColumn get morningReminderTime => text().nullable()();
  IntColumn get streakThresholdDefault =>
      integer().withDefault(const Constant(7))();
  IntColumn get pomodoroFocusMin => integer().withDefault(const Constant(25))();
  IntColumn get pomodoroBreakMin => integer().withDefault(const Constant(5))();
  IntColumn get monthlyTargetPercent =>
      integer().withDefault(const Constant(80))();
  // Phase 5A break/alert automation columns
  IntColumn get shortBreakMin => integer().withDefault(const Constant(5))();
  IntColumn get longBreakMin => integer().withDefault(const Constant(15))();
  IntColumn get longBreakInterval => integer().withDefault(const Constant(4))();
  BoolColumn get autoStartPomodoro =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get autoStartBreak =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get disableBreaks =>
      boolean().withDefault(const Constant(false))();
  IntColumn get endingSoonAlertMin =>
      integer().withDefault(const Constant(1))();
  // Phase 5D-1A-i capacity & weekly review columns
  IntColumn get dailyFocusBudgetMin =>
      integer().withDefault(const Constant(300))();
  IntColumn get effectiveDayHours =>
      integer().withDefault(const Constant(10))();
  IntColumn get defaultTaskEstimateMin =>
      integer().withDefault(const Constant(0))();
  IntColumn get weeklyReviewDay => integer().withDefault(const Constant(5))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'CHECK (daily_focus_budget_min >= 30 AND daily_focus_budget_min <= 960)',
        'CHECK (effective_day_hours >= 1 AND effective_day_hours <= 24)',
        'CHECK (default_task_estimate_min >= 0 AND default_task_estimate_min <= 180)',
        'CHECK (weekly_review_day >= 1 AND weekly_review_day <= 7)',
      ];
}

@DataClassName('Project')
class Projects extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get colorHex => text().withDefault(const Constant('#1F4E43'))();
  TextColumn get icon => text().withDefault(const Constant('folder'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('InboxItem')
class InboxItems extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get projectId => text().nullable()();
  IntColumn get estimatedMinutes => integer().withDefault(const Constant(0))();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  TextColumn get note => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('DailyLog')
class DailyLogs extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get date => text()();
  IntColumn get productivityScore => integer().nullable()();
  IntColumn get antiWasteScore => integer().nullable()();
  TextColumn get notesText => text().withDefault(const Constant(''))();
  TextColumn get extractedTags =>
      text().withDefault(const Constant('[]')).map(const StringListConverter())();
  TextColumn get highlight => text().nullable()();
  TextColumn get dayType => text().withDefault(const Constant('normal'))();
  RealColumn get sleepHours => real().nullable()();
  IntColumn get energyLevel => integer().nullable()();
  TextColumn get closedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('RecurringTask')
class RecurringTasks extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get daysOfWeek =>
      text().withDefault(const Constant('[]')).map(const IntListConverter())();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get parentRecurringId => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('TaskItem')
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get date => text().nullable()();
  TextColumn get bucket => text().withDefault(const Constant('scheduled'))();
  TextColumn get plannedWeekStart => text().nullable()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  TextColumn get completedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get parentTaskId => text().nullable()();
  TextColumn get recurringTaskId => text().nullable()();
  TextColumn get carriedFromTaskId => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get projectId => text().nullable()();
  IntColumn get estimatedMinutes => integer().withDefault(const Constant(0))();
  IntColumn get customPomodoroMin => integer().nullable()();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  TextColumn get note => text().nullable()();
  BoolColumn get isTopPriority =>
      boolean().withDefault(const Constant(false))();
  IntColumn get deferCount => integer().withDefault(const Constant(0))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
        'CHECK (defer_count >= 0)',
        "CHECK ((bucket = 'scheduled' AND date IS NOT NULL AND planned_week_start IS NULL) OR (bucket = 'this_week' AND date IS NULL AND planned_week_start IS NOT NULL) OR (bucket IN ('inbox', 'someday') AND date IS NULL AND planned_week_start IS NULL))",
      ];
}

@DataClassName('Challenge')
class Challenges extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get streakThreshold => integer().withDefault(const Constant(7))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ChallengeLog')
class ChallengeLogs extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get challengeId => text()();
  TextColumn get date => text()();
  IntColumn get score => integer()();
  TextColumn get lowScoreReason => text().nullable()();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('WeeklyReview')
class WeeklyReviews extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get weekStartDate => text()();
  TextColumn get nextWeekAdjustment =>
      text().withDefault(const Constant(''))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PomodoroSession')
class PomodoroSessions extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get date => text()();
  TextColumn get startedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get endedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  IntColumn get durationSec => integer().withDefault(const Constant(0))();
  TextColumn get kind => text().withDefault(const Constant('focus'))();
  TextColumn get taskId => text().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  TextColumn get projectId => text().nullable()();
  TextColumn get mode => text().withDefault(const Constant('countdown'))();
  IntColumn get plannedDurationSec =>
      integer().withDefault(const Constant(0))();
  IntColumn get actualDurationSec => integer().withDefault(const Constant(0))();
  BoolColumn get wasInterrupted =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isManual => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('TimeWasteEntry')
class TimeWasteEntries extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get date => text()();
  TextColumn get reason => text()();
  IntColumn get minutes => integer()();
  TextColumn get note => text().nullable()();
  TextColumn get occurredAt => text().map(const UtcDateTimeConverter())();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Local-only table (Android app blocking in Phase 2, never synced).
@DataClassName('BlockedApp')
class BlockedApps extends Table {
  TextColumn get packageName => text()();
  TextColumn get appName => text()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();

  @override
  Set<Column<Object>> get primaryKey => {packageName};
}

/// Local-only daily summary cache for fast analytics queries (never synced).
@DataClassName('DailyStat')
class DailyStats extends Table {
  TextColumn get userId => text()();
  TextColumn get date => text()();
  IntColumn get completedTasks => integer().withDefault(const Constant(0))();
  IntColumn get totalTasks => integer().withDefault(const Constant(0))();
  IntColumn get wastedMinutes => integer().withDefault(const Constant(0))();
  IntColumn get focusMinutes => integer().withDefault(const Constant(0))();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();

  @override
  Set<Column<Object>> get primaryKey => {userId, date};
}

/// Local-only crash-recovery state for an active Pomodoro timer (never synced).
@DataClassName('ActiveTimer')
class ActiveTimers extends Table {
  TextColumn get id => text().withDefault(const Constant('current'))();
  TextColumn get userId => text()();
  TextColumn get sessionId => text()();
  TextColumn get logicalDate => text()();
  TextColumn get taskId => text().nullable()();
  TextColumn get projectId => text().nullable()();
  TextColumn get mode => text().withDefault(const Constant('countdown'))();
  IntColumn get plannedDurationSec =>
      integer().withDefault(const Constant(0))();
  TextColumn get startedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get pausedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  IntColumn get accumulatedPausedSec =>
      integer().withDefault(const Constant(0))();
  TextColumn get phase => text().withDefault(const Constant('focus'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CalendarEvent')
class CalendarEvents extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text().nullable()();
  TextColumn get startTime => text()();
  TextColumn get endTime => text()();
  TextColumn get daysOfWeek =>
      text().nullable().map(const IntListConverter())();
  TextColumn get note => text().nullable()();
  TextColumn get createdAt => text().map(const UtcDateTimeConverter())();
  TextColumn get updatedAt => text().map(const UtcDateTimeConverter())();
  TextColumn get serverUpdatedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  TextColumn get deletedAt =>
      text().nullable().map(const UtcDateTimeConverter())();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Settings,
    Projects,
    InboxItems,
    DailyLogs,
    RecurringTasks,
    Tasks,
    Challenges,
    ChallengeLogs,
    WeeklyReviews,
    PomodoroSessions,
    TimeWasteEntries,
    BlockedApps,
    DailyStats,
    ActiveTimers,
    CalendarEvents,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : _preMigrationBackupDir = null,
        _sqliteFilePath = null,
        super(executor ?? _openConnection());

  AppDatabase.withBackup(
    QueryExecutor? executor, {
    Directory? preMigrationBackupDir,
    String? sqliteFilePath,
  }) : this._internal(preMigrationBackupDir, sqliteFilePath, executor);

  AppDatabase._internal(
    this._preMigrationBackupDir,
    this._sqliteFilePath, [
    QueryExecutor? executor,
  ]) : super(executor ?? _openConnection());

  final Directory? _preMigrationBackupDir;
  final String? _sqliteFilePath;

  BackupArtifacts? lastPreMigrationBackup;

  static const int currentSchemaVersion = 5;

  @override
  int get schemaVersion => currentSchemaVersion;

  static const int localTableCount = 15;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _createIndexesAndTriggers();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < to &&
              (_preMigrationBackupDir != null || _sqliteFilePath != null)) {
            // When explicitly opened via withBackup, require backup without
            // silently swallowing errors. Production app startup validates and
            // runs backup before Drift ever opens via PreMigrationSafety.
            lastPreMigrationBackup =
                await LocalBackupService(this).createLocalBackup(
              backupDir: _preMigrationBackupDir,
              sqliteFilePath: _sqliteFilePath,
              prefix: 'pre_upgrade_v${from}_to_v$to',
            );
          }

          if (from < 2) {
            await m.createTable(projects);
            await m.createTable(inboxItems);
            await m.createTable(activeTimers);

            await m.addColumn(settings, settings.shortBreakMin);
            await m.addColumn(settings, settings.longBreakMin);
            await m.addColumn(settings, settings.longBreakInterval);
            await m.addColumn(settings, settings.autoStartPomodoro);
            await m.addColumn(settings, settings.autoStartBreak);
            await m.addColumn(settings, settings.disableBreaks);
            await m.addColumn(settings, settings.endingSoonAlertMin);

            await m.addColumn(dailyLogs, dailyLogs.closedAt);

            await m.addColumn(tasks, tasks.projectId);
            await m.addColumn(tasks, tasks.estimatedMinutes);
            await m.addColumn(tasks, tasks.customPomodoroMin);
            await m.addColumn(tasks, tasks.priority);
            await m.addColumn(tasks, tasks.note);

            await m.addColumn(pomodoroSessions, pomodoroSessions.projectId);
            await m.addColumn(pomodoroSessions, pomodoroSessions.mode);
            await m.addColumn(
              pomodoroSessions,
              pomodoroSessions.plannedDurationSec,
            );
            await m.addColumn(
              pomodoroSessions,
              pomodoroSessions.actualDurationSec,
            );
            await m.addColumn(
              pomodoroSessions,
              pomodoroSessions.wasInterrupted,
            );
            await m.addColumn(pomodoroSessions, pomodoroSessions.isManual);
          }

          if (from < 4) {
            await m.createTable(calendarEvents);
          }

          if (from < 5) {
            await m.alterTable(
              TableMigration(
                tasks,
                newColumns: [
                  tasks.bucket,
                  tasks.plannedWeekStart,
                  tasks.isTopPriority,
                  tasks.deferCount,
                ],
              ),
            );
            await m.alterTable(
              TableMigration(
                settings,
                newColumns: [
                  settings.dailyFocusBudgetMin,
                  settings.effectiveDayHours,
                  settings.defaultTaskEstimateMin,
                  settings.weeklyReviewDay,
                ],
              ),
            );
            if (!await _columnExists('active_timers', 'phase')) {
              await m.addColumn(activeTimers, activeTimers.phase);
            }

            await customStatement('DROP INDEX IF EXISTS idx_tasks_user_date;');
            await customStatement(
              'DROP TRIGGER IF EXISTS trg_tasks_single_level_insert;',
            );
            await customStatement(
              'DROP TRIGGER IF EXISTS trg_tasks_single_level_update;',
            );
            await customStatement(
              'DROP TRIGGER IF EXISTS trg_recurring_tasks_single_level_insert;',
            );
            await customStatement(
              'DROP TRIGGER IF EXISTS trg_recurring_tasks_single_level_update;',
            );

            await transaction(() async {
              await customStatement('''
                INSERT INTO tasks (
                  id, user_id, title, date, bucket, planned_week_start,
                  is_completed, completed_at, parent_task_id, recurring_task_id,
                  carried_from_task_id, sort_order, project_id, estimated_minutes,
                  custom_pomodoro_min, priority, note, is_top_priority, defer_count,
                  created_at, updated_at, server_updated_at, deleted_at, is_synced
                )
                SELECT
                  id, user_id, title, NULL, 'inbox', NULL,
                  0, NULL, NULL, NULL,
                  NULL, 0, project_id, estimated_minutes,
                  NULL, priority, note, 0, 0,
                  created_at, updated_at, NULL, NULL, 0
                FROM inbox_items
                WHERE is_archived = 0 AND deleted_at IS NULL
                ON CONFLICT(id) DO NOTHING;
              ''');

              await customStatement('''
                UPDATE inbox_items
                SET is_archived = 1,
                    is_synced = 1
                WHERE is_archived = 0
                  AND deleted_at IS NULL
                  AND EXISTS (SELECT 1 FROM tasks WHERE tasks.id = inbox_items.id);
              ''');
            });
          }

          await _createIndexesAndTriggers();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA busy_timeout = 5000;');
          await customStatement('PRAGMA temp_store = MEMORY;');
          await customStatement('PRAGMA journal_mode = WAL;');
          await customStatement('PRAGMA synchronous = NORMAL;');
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  Future<void> _createIndexesAndTriggers() async {
    const statements = <String>[
      // Pull / sync indexes
      'CREATE INDEX IF NOT EXISTS idx_settings_pull ON settings (user_id, server_updated_at);',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_settings_user_active ON settings (user_id) WHERE deleted_at IS NULL;',
      'CREATE INDEX IF NOT EXISTS idx_projects_pull ON projects (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_inbox_items_pull ON inbox_items (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_inbox_items_project_id ON inbox_items (project_id);',
      'CREATE INDEX IF NOT EXISTS idx_daily_logs_pull ON daily_logs (user_id, server_updated_at);',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_daily_logs_user_date_unique ON daily_logs (user_id, date) WHERE deleted_at IS NULL;',
      'CREATE INDEX IF NOT EXISTS idx_recurring_tasks_pull ON recurring_tasks (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_recurring_tasks_parent ON recurring_tasks (parent_recurring_id);',
      'CREATE INDEX IF NOT EXISTS idx_tasks_pull ON tasks (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_tasks_user_bucket_date ON tasks (user_id, bucket, date);',
      'CREATE INDEX IF NOT EXISTS idx_tasks_parent ON tasks (parent_task_id);',
      'CREATE INDEX IF NOT EXISTS idx_tasks_project_id ON tasks (project_id);',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_tasks_recurring_date_unique ON tasks (recurring_task_id, date) WHERE deleted_at IS NULL AND recurring_task_id IS NOT NULL;',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_tasks_carried_from_date_unique ON tasks (carried_from_task_id, date) WHERE deleted_at IS NULL AND carried_from_task_id IS NOT NULL;',
      'CREATE INDEX IF NOT EXISTS idx_challenges_pull ON challenges (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_challenge_logs_pull ON challenge_logs (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_challenge_logs_challenge_date ON challenge_logs (challenge_id, date);',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_challenge_logs_unique ON challenge_logs (challenge_id, date) WHERE deleted_at IS NULL;',
      'CREATE INDEX IF NOT EXISTS idx_weekly_reviews_pull ON weekly_reviews (user_id, server_updated_at);',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_weekly_reviews_user_week_unique ON weekly_reviews (user_id, week_start_date) WHERE deleted_at IS NULL;',
      'CREATE INDEX IF NOT EXISTS idx_pomodoro_sessions_pull ON pomodoro_sessions (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_pomodoro_sessions_user_date ON pomodoro_sessions (user_id, date);',
      'CREATE INDEX IF NOT EXISTS idx_pomodoro_sessions_user_date_project ON pomodoro_sessions (user_id, date, project_id);',
      'CREATE INDEX IF NOT EXISTS idx_pomodoro_sessions_project_id ON pomodoro_sessions (project_id);',
      'CREATE INDEX IF NOT EXISTS idx_time_waste_entries_pull ON time_waste_entries (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_time_waste_entries_user_date ON time_waste_entries (user_id, date);',
      'CREATE INDEX IF NOT EXISTS idx_calendar_events_pull ON calendar_events (user_id, server_updated_at);',
      'CREATE INDEX IF NOT EXISTS idx_calendar_events_user_dates ON calendar_events (user_id, start_date, end_date);',

      // Partial indexes for fast unsynced row scans & countUnsyncedRows
      'CREATE INDEX IF NOT EXISTS idx_settings_unsynced ON settings (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_projects_unsynced ON projects (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_inbox_items_unsynced ON inbox_items (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_daily_logs_unsynced ON daily_logs (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_recurring_tasks_unsynced ON recurring_tasks (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_tasks_unsynced ON tasks (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_challenges_unsynced ON challenges (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_challenge_logs_unsynced ON challenge_logs (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_weekly_reviews_unsynced ON weekly_reviews (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_pomodoro_sessions_unsynced ON pomodoro_sessions (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_time_waste_entries_unsynced ON time_waste_entries (user_id) WHERE is_synced = 0;',
      'CREATE INDEX IF NOT EXISTS idx_calendar_events_unsynced ON calendar_events (user_id) WHERE is_synced = 0;',

      // Enforce 1-level subtasks on tasks (INSERT + UPDATE)
      '''
      CREATE TRIGGER IF NOT EXISTS trg_tasks_single_level_insert
      BEFORE INSERT ON tasks
      WHEN NEW.parent_task_id IS NOT NULL
      BEGIN
        SELECT RAISE(ABORT, 'Subtasks are limited to 1 level only.')
        WHERE NEW.parent_task_id = NEW.id
           OR EXISTS (
             SELECT 1 FROM tasks
             WHERE id = NEW.parent_task_id
               AND parent_task_id IS NOT NULL
               AND deleted_at IS NULL
           );
      END;
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS trg_tasks_single_level_update
      BEFORE UPDATE ON tasks
      WHEN NEW.parent_task_id IS NOT NULL
      BEGIN
        SELECT RAISE(ABORT, 'Subtasks are limited to 1 level only.')
        WHERE NEW.parent_task_id = NEW.id
           OR EXISTS (
             SELECT 1 FROM tasks
             WHERE id = NEW.parent_task_id
               AND parent_task_id IS NOT NULL
               AND deleted_at IS NULL
           )
           OR EXISTS (
             SELECT 1 FROM tasks
             WHERE parent_task_id = NEW.id
               AND deleted_at IS NULL
           );
      END;
      ''',

      // Enforce 1-level subtasks on recurring_tasks (INSERT + UPDATE)
      '''
      CREATE TRIGGER IF NOT EXISTS trg_recurring_tasks_single_level_insert
      BEFORE INSERT ON recurring_tasks
      WHEN NEW.parent_recurring_id IS NOT NULL
      BEGIN
        SELECT RAISE(ABORT, 'Recurring subtasks are limited to 1 level only.')
        WHERE NEW.parent_recurring_id = NEW.id
           OR EXISTS (
             SELECT 1 FROM recurring_tasks
             WHERE id = NEW.parent_recurring_id
               AND parent_recurring_id IS NOT NULL
               AND deleted_at IS NULL
           );
      END;
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS trg_recurring_tasks_single_level_update
      BEFORE UPDATE ON recurring_tasks
      WHEN NEW.parent_recurring_id IS NOT NULL
      BEGIN
        SELECT RAISE(ABORT, 'Recurring subtasks are limited to 1 level only.')
        WHERE NEW.parent_recurring_id = NEW.id
           OR EXISTS (
             SELECT 1 FROM recurring_tasks
             WHERE id = NEW.parent_recurring_id
               AND parent_recurring_id IS NOT NULL
               AND deleted_at IS NULL
           )
           OR EXISTS (
             SELECT 1 FROM recurring_tasks
             WHERE parent_recurring_id = NEW.id
               AND deleted_at IS NULL
           );
      END;
      ''',
    ];

    for (final sql in statements) {
      await customStatement(sql);
    }
  }

  Future<bool> _columnExists(String tableName, String columnName) async {
    final rows = await customSelect('PRAGMA table_info("$tableName");').get();
    return rows.any((row) => row.data['name'] == columnName);
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'muhasabat_al_nafs');
  }
}
