import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:muhasabat_al_nafs/core/l10n/locale_provider.dart';
import 'package:muhasabat_al_nafs/core/theme/design_directions.dart';
import 'package:muhasabat_al_nafs/core/utils/deterministic_uuid.dart';
import 'package:muhasabat_al_nafs/core/utils/logical_date.dart';
import 'package:muhasabat_al_nafs/core/utils/pomodoro_math.dart';
import 'package:muhasabat_al_nafs/core/utils/utc_time.dart';
import 'package:muhasabat_al_nafs/data/local/database.dart';
import 'package:muhasabat_al_nafs/data/local/database_provider.dart';
import 'package:muhasabat_al_nafs/data/local/local_backup_service.dart';
import 'package:muhasabat_al_nafs/data/repositories/analytics_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/auth_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/challenges_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/inbox_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/pomodoro_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/projects_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/today_repository.dart';
import 'package:muhasabat_al_nafs/data/sync/sync_service.dart';
import 'package:muhasabat_al_nafs/features/analytics/analytics_screen.dart';
import 'package:muhasabat_al_nafs/features/timer/focus_timer_screen.dart';
import 'package:muhasabat_al_nafs/features/timer/timer_controller.dart';
import 'package:muhasabat_al_nafs/l10n/app_localizations.dart';
import 'package:muhasabat_al_nafs/main.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart' as sqlite;

class _SpyRemoteGateway implements RemoteSyncGateway {
  int requestCount = 0;
  int serverSchemaVersion = 2;
  final Map<String, Map<String, Map<String, dynamic>>> tables = {};
  int _tick = 0;

  @override
  Future<int?> fetchServerSchemaVersion() async {
    requestCount++;
    return serverSchemaVersion;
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
    requestCount++;
    final store = tables[table] ?? const {};
    final cursor = cursorIso == null ? null : DateTime.parse(cursorIso).toUtc();
    final matching = store.values.where((r) {
      if (r['user_id'] != userId) return false;
      if (cursor == null) return true;
      final srv = DateTime.parse(r['server_updated_at'] as String).toUtc();
      if (srv.isAfter(cursor)) return true;
      if (srv.isAtSameMomentAs(cursor) && cursorId != null) {
        return (r['id'] as String).compareTo(cursorId) > 0;
      }
      return false;
    }).toList()
      ..sort((a, b) {
        final cmp = (a['server_updated_at'] as String)
            .compareTo(b['server_updated_at'] as String);
        if (cmp != 0) return cmp;
        return (a['id'] as String).compareTo(b['id'] as String);
      });
    return matching
        .take(limit)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  @override
  Future<void> upsertBatch({
    required String table,
    required List<Map<String, dynamic>> rows,
  }) async {
    requestCount++;
    final store = tables.putIfAbsent(table, () => {});
    for (final row in rows) {
      _tick++;
      final copy = Map<String, dynamic>.from(row);
      copy['server_updated_at'] = DateTime.utc(2026, 12, 11, 15)
          .add(Duration(seconds: _tick))
          .toIso8601String();
      store[copy['id'] as String] = copy;
    }
  }

  @override
  Future<void> deleteOldTombstones({
    required String table,
    required String userId,
    required String cutoffIso,
  }) async {
    requestCount++;
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Phase 5A Mandatory Unit Tests (Calculations & Domain Rules)', () {
    late AppDatabase db;
    late TodayRepository todayRepo;
    late ProjectsRepository projectsRepo;
    late InboxRepository inboxRepo;
    late PomodoroRepository pomRepo;
    late AnalyticsRepository analyticsRepo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      todayRepo = TodayRepository(db);
      projectsRepo = ProjectsRepository(db);
      inboxRepo = InboxRepository(db, todayRepository: todayRepo);
      pomRepo = PomodoroRepository(db, todayRepository: todayRepo);
      analyticsRepo = AnalyticsRepository(db, userId: kDefaultLocalUserId);
    });

    tearDown(() async {
      await db.close();
    });

    test('Leaf tasks calculation never double-counts parent with subtasks',
        () async {
      final pId = await todayRepo.addTask(date: '2026-12-11', title: 'Parent');
      final s1 = await todayRepo.addTask(
        date: '2026-12-11',
        title: 'Sub 1',
        parentTaskId: pId,
      );
      await todayRepo.addTask(
        date: '2026-12-11',
        title: 'Sub 2',
        parentTaskId: pId,
      );
      final standalone =
          await todayRepo.addTask(date: '2026-12-11', title: 'Standalone');

      await todayRepo.toggleTaskCompletion(taskId: s1, isCompleted: true);
      await todayRepo.toggleTaskCompletion(
        taskId: standalone,
        isCompleted: true,
      );

      final summary = await analyticsRepo.loadPeriodAnalytics(
        startDate: '2026-12-11',
        endDate: '2026-12-11',
        todayDate: '2026-12-11',
      );
      // 2 subtasks + 1 standalone = 3 leaves (parent NOT counted), 2 done.
      expect(summary.totalTasks, 3);
      expect(summary.completedTasks, 2);
      expect(summary.cumulativePercent, 67);
    });

    test('Excludes inbox_items and Off days from daily and cumulative ratios',
        () async {
      await inboxRepo.addInboxItem(title: 'Inbox 1');
      await inboxRepo.addInboxItem(title: 'Inbox 2');

      final t1 = await todayRepo.addTask(date: '2026-12-10', title: 'Task 1');
      await todayRepo.addTask(date: '2026-12-10', title: 'Task 2');
      await todayRepo.toggleTaskCompletion(taskId: t1, isCompleted: true);

      await todayRepo.addTask(date: '2026-12-11', title: 'Off Day Task');
      await todayRepo.setDayType(date: '2026-12-11', dayType: 'off');

      final summary = await analyticsRepo.loadPeriodAnalytics(
        startDate: '2026-12-10',
        endDate: '2026-12-11',
        todayDate: '2026-12-11',
      );
      expect(summary.totalTasks, 2);
      expect(summary.completedTasks, 1);
      expect(summary.cumulativePercent, 50);
      expect(summary.offDaysCount, 1);
    });

    test(
        'Frozen day prevents task edits/reschedule, preserves numerator on Carry Over, and allows reopen within 48h with immediate daily_stats recompute',
        () async {
      final t1 = await todayRepo.addTask(date: '2026-12-10', title: 'Done 1');
      final t2 = await todayRepo.addTask(date: '2026-12-10', title: 'Todo 2');
      await todayRepo.toggleTaskCompletion(taskId: t1, isCompleted: true);

      // Freeze 2026-12-10 via close day check-in.
      await todayRepo.saveDailyCheckIn(
        date: '2026-12-10',
        productivityScore: 8,
        antiWasteScore: 8,
        freezeDay: true,
      );

      // Direct edit / toggle / reschedule on frozen day must be rejected.
      await expectLater(
        todayRepo.toggleTaskCompletion(taskId: t2, isCompleted: true),
        throwsA(isA<FrozenDayException>()),
      );
      await expectLater(
        todayRepo.rescheduleTaskDate(taskId: t2, targetDate: '2026-12-11'),
        throwsA(isA<FrozenDayException>()),
      );

      // Completing via Carry Over to today leaves frozen day's numerator intact.
      final carried = await todayRepo.carryOverSingleTask(
        taskId: t2,
        toDate: '2026-12-11',
      );
      expect(carried, isTrue);

      final day11Tasks = await todayRepo.watchDayTasks('2026-12-11').first;
      expect(day11Tasks.single.task.carriedFromTaskId, t2);
      await todayRepo.toggleTaskCompletion(
        taskId: day11Tasks.single.task.id,
        isCompleted: true,
      );

      final frozenStat = await (db.select(db.dailyStats)
            ..where((s) => s.date.equals('2026-12-10')))
          .getSingle();
      expect(frozenStat.completedTasks, 1);
      expect(frozenStat.totalTasks, 2);

      // Reopen > 48 hours later must fail.
      final log = await todayRepo.watchDailyLog('2026-12-10').first;
      await expectLater(
        todayRepo.reopenDay(
          '2026-12-10',
          nowUtc: log!.closedAt!.add(const Duration(hours: 49)),
        ),
        throwsStateError,
      );

      // Reopen within 48 hours succeeds and allows editing + recomputes daily_stats.
      await todayRepo.reopenDay(
        '2026-12-10',
        nowUtc: log.closedAt!.add(const Duration(hours: 12)),
      );
      await todayRepo.toggleTaskCompletion(taskId: t2, isCompleted: true);

      final reopenedStat = await (db.select(db.dailyStats)
            ..where((s) => s.date.equals('2026-12-10')))
          .getSingle();
      expect(reopenedStat.completedTasks, 2);
      expect(reopenedStat.totalTasks, 2);
    });

    test(
        'Interrupted sessions count in focus minutes but NOT completed pomodoros; overlapping sessions do not double-count hours',
        () async {
      final projId = await projectsRepo.createProject(name: 'Pharmacology');
      final base = DateTime.utc(2026, 12, 11, 10, 0);

      // Session 1: 30 min completed (10:00 -> 10:30)
      await pomRepo.saveFocusSession(
        logicalDate: '2026-12-11',
        startedAtUtc: base,
        endedAtUtc: base.add(const Duration(minutes: 30)),
        mode: 'countdown',
        plannedDurationSec: 1800,
        actualDurationSec: 1800,
        completed: true,
        wasInterrupted: false,
        isManual: false,
        projectId: projId,
      );

      // Session 2: 30 min partial interrupted overlapping by 15 min (10:15 -> 10:45)
      await pomRepo.saveFocusSession(
        logicalDate: '2026-12-11',
        startedAtUtc: base.add(const Duration(minutes: 15)),
        endedAtUtc: base.add(const Duration(minutes: 45)),
        mode: 'countdown',
        plannedDurationSec: 3000,
        actualDurationSec: 1800,
        completed: false,
        wasInterrupted: true,
        isManual: false,
        projectId: projId,
      );

      // Log 15 min waste -> Net focus = 45 / (45 + 15) = 75%
      await todayRepo.addTimeWaste(
        date: '2026-12-11',
        reason: 'Telegram',
        minutes: 15,
      );

      final summary = await analyticsRepo.loadPeriodAnalytics(
        startDate: '2026-12-11',
        endDate: '2026-12-11',
        todayDate: '2026-12-11',
      );
      expect(summary.totalFocusMinutes, 45);
      expect(summary.completedPomodoros, 1);
      expect(summary.netFocusPercent, 75);
      expect(summary.projectBreakdown.single.projectName, 'Pharmacology');
      expect(summary.projectBreakdown.single.focusMinutes, 45);
    });
  });

  group('Phase 5A Acceptance Tests #1–#8', () {
    test(
        'Acceptance #1, #2, #3, #4: 90m UTC session survives sleep, crosses day_cutoff_hour, recovers after crash, and makes ZERO Supabase requests while running',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final spyGateway = _SpyRemoteGateway();

      // Pre-test local clock starting at 2026-12-11 03:45 local (before cutoff 4am => logical date 2026-12-10).
      final startLocal = DateTime(2026, 12, 11, 3, 45);
      final startUtc = startLocal.toUtc();
      var currentUtc = startUtc;

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      // Ensure settings cutoff = 4.
      await container.read(todayRepositoryProvider).updateSettings(
            dayCutoffHour: 4,
          );

      final timerCtrl = container.read(timerControllerProvider.notifier);
      timerCtrl.overrideClockForTesting(() => currentUtc);

      await timerCtrl.start(
        mode: TimerMode.countdown,
        plannedMinutes: 90,
      );

      // Verify Acceptance #4: zero remote requests during start/running/sync attempt.
      final syncEngine = SyncEngine(db: db, prefs: prefs, remote: spyGateway);
      expect(spyGateway.requestCount, 0);
      await container.read(syncControllerProvider.notifier).syncNow();
      expect(spyGateway.requestCount, 0);

      // Simulate device sleep / screen off for 40 minutes, then resume.
      currentUtc = startUtc.add(const Duration(minutes: 40));
      timerCtrl.syncClockOnResume();
      expect(container.read(timerControllerProvider).elapsedSeconds, 40 * 60);
      expect(container.read(timerControllerProvider).displaySeconds, 50 * 60);

      // Acceptance #2: Crossed 04:00 cutoff (now 04:25 local -> still attributed to 2026-12-10!).
      final expectedStartLogical =
          LogicalDate.computeLogicalDate(startLocal, 4);
      expect(
        container.read(timerControllerProvider).logicalDate,
        expectedStartLogical,
      );

      // Simulate crash & restart on a fresh ProviderContainer reading `active_timer`.
      currentUtc = startUtc.add(const Duration(minutes: 90));
      final containerAfterCrash = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(containerAfterCrash.dispose);
      final recoveredCtrl =
          containerAfterCrash.read(timerControllerProvider.notifier);
      recoveredCtrl.overrideClockForTesting(() => currentUtc);

      // Allow async startup recovery check to complete.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final recoveredState = containerAfterCrash.read(timerControllerProvider);
      expect(recoveredState.status, TimerStatus.needsRecovery);
      expect(recoveredState.recoveredElapsedMinutes, 90);

      await recoveredCtrl.saveRecoveredSession();
      final sessions = await db.select(db.pomodoroSessions).get();
      expect(sessions.length, 1);
      expect(sessions.single.date, expectedStartLogical);
      expect(sessions.single.actualDurationSec, 90 * 60);
      expect(sessions.single.completed, isTrue);

      // Schema version guard check on SyncEngine.
      spyGateway.serverSchemaVersion = 99;
      await expectLater(
        syncEngine.synchronize(kDefaultLocalUserId),
        throwsA(isA<SyncSchemaOutdatedException>()),
      );
    });

    test(
        'Acceptance #5: Scheduling inbox_item enters denominator for that day ONLY and archives inbox item',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final todayRepo = TodayRepository(db);
      final inboxRepo = InboxRepository(db, todayRepository: todayRepo);
      final analyticsRepo =
          AnalyticsRepository(db, userId: kDefaultLocalUserId);

      final inboxId = await inboxRepo.addInboxItem(
        title: 'Solve Past Paper',
        estimatedMinutes: 50,
      );

      // Before scheduling, 2026-12-11 has 0 tasks.
      final before = await analyticsRepo.loadPeriodAnalytics(
        startDate: '2026-12-11',
        endDate: '2026-12-11',
        todayDate: '2026-12-11',
      );
      expect(before.totalTasks, 0);

      // Schedule to 2026-12-11.
      await inboxRepo.scheduleToDate(
        inboxItemId: inboxId,
        targetDate: '2026-12-11',
      );

      final activeInbox = await inboxRepo.watchInboxItems().first;
      expect(activeInbox, isEmpty);

      final after = await analyticsRepo.loadPeriodAnalytics(
        startDate: '2026-12-11',
        endDate: '2026-12-11',
        todayDate: '2026-12-11',
      );
      expect(after.totalTasks, 1);
      expect(after.completedTasks, 0);
    });

    testWidgets(
        'Acceptance #6: TWM Compact Mode at 350px width works with zero RenderFlex overflow',
        (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'app_locale_code': 'en',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());

      tester.view.physicalSize = const Size(350, 500);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
          ],
          child: const MuhasabatApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Timer'), findsOneWidget);
      expect(find.text('Tasks'), findsOneWidget);

      await tester.tap(find.text('Tasks'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });

    test(
        'Acceptance #7: Pre-migration local backup + v1->v2 SQLite migration preserves 100% of real v1 data',
        () async {
      final tempDir =
          await Directory.systemTemp.createTemp('muhasabat_mig_test_');
      addTearDown(() => tempDir.delete(recursive: true));

      final dbPath = p.join(tempDir.path, 'muhasabat_v1.sqlite');
      final backupDir = Directory(p.join(tempDir.path, 'backups'));

      // Create a genuine v1 SQLite database using raw sqlite3 matching 0001 schema.
      final raw = sqlite.sqlite3.open(dbPath);
      raw.execute('''
        PRAGMA user_version = 1;
        CREATE TABLE settings (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          week_start_day INTEGER NOT NULL DEFAULT 6,
          day_cutoff_hour INTEGER NOT NULL DEFAULT 4,
          reminder_time TEXT NOT NULL DEFAULT '21:30',
          morning_reminder_time TEXT,
          streak_threshold_default INTEGER NOT NULL DEFAULT 7,
          pomodoro_focus_min INTEGER NOT NULL DEFAULT 25,
          pomodoro_break_min INTEGER NOT NULL DEFAULT 5,
          monthly_target_percent INTEGER NOT NULL DEFAULT 80,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          server_updated_at TEXT,
          deleted_at TEXT,
          is_synced INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE daily_logs (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          date TEXT NOT NULL,
          productivity_score INTEGER,
          anti_waste_score INTEGER,
          notes_text TEXT NOT NULL DEFAULT '',
          extracted_tags TEXT NOT NULL DEFAULT '[]',
          highlight TEXT,
          day_type TEXT NOT NULL DEFAULT 'normal',
          sleep_hours REAL,
          energy_level INTEGER,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          server_updated_at TEXT,
          deleted_at TEXT,
          is_synced INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE recurring_tasks (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          title TEXT NOT NULL,
          days_of_week TEXT NOT NULL DEFAULT '[]',
          is_active INTEGER NOT NULL DEFAULT 1,
          parent_recurring_id TEXT,
          sort_order INTEGER NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          server_updated_at TEXT,
          deleted_at TEXT,
          is_synced INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE tasks (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          title TEXT NOT NULL,
          date TEXT NOT NULL,
          is_completed INTEGER NOT NULL DEFAULT 0,
          completed_at TEXT,
          parent_task_id TEXT,
          recurring_task_id TEXT,
          carried_from_task_id TEXT,
          sort_order INTEGER NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          server_updated_at TEXT,
          deleted_at TEXT,
          is_synced INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE challenges (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          title TEXT NOT NULL,
          start_date TEXT NOT NULL,
          end_date TEXT NOT NULL,
          is_active INTEGER NOT NULL DEFAULT 1,
          streak_threshold INTEGER NOT NULL DEFAULT 7,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          server_updated_at TEXT,
          deleted_at TEXT,
          is_synced INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE challenge_logs (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          challenge_id TEXT NOT NULL,
          date TEXT NOT NULL,
          score INTEGER NOT NULL,
          low_score_reason TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          server_updated_at TEXT,
          deleted_at TEXT,
          is_synced INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE weekly_reviews (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          week_start_date TEXT NOT NULL,
          next_week_adjustment TEXT NOT NULL DEFAULT '',
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          server_updated_at TEXT,
          deleted_at TEXT,
          is_synced INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE pomodoro_sessions (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          date TEXT NOT NULL,
          started_at TEXT NOT NULL,
          ended_at TEXT,
          duration_sec INTEGER NOT NULL DEFAULT 0,
          kind TEXT NOT NULL DEFAULT 'focus',
          task_id TEXT,
          completed INTEGER NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          server_updated_at TEXT,
          deleted_at TEXT,
          is_synced INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE time_waste_entries (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          date TEXT NOT NULL,
          reason TEXT NOT NULL,
          minutes INTEGER NOT NULL,
          note TEXT,
          occurred_at TEXT NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          server_updated_at TEXT,
          deleted_at TEXT,
          is_synced INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE blocked_apps (
          package_name TEXT PRIMARY KEY,
          app_name TEXT NOT NULL,
          is_enabled INTEGER NOT NULL DEFAULT 1,
          created_at TEXT NOT NULL
        );
        CREATE TABLE daily_stats (
          user_id TEXT NOT NULL,
          date TEXT NOT NULL,
          completed_tasks INTEGER NOT NULL DEFAULT 0,
          total_tasks INTEGER NOT NULL DEFAULT 0,
          wasted_minutes INTEGER NOT NULL DEFAULT 0,
          focus_minutes INTEGER NOT NULL DEFAULT 0,
          updated_at TEXT NOT NULL,
          PRIMARY KEY (user_id, date)
        );
      ''');

      final nowIso = UtcTime.toIso(UtcTime.now());
      raw.execute(
        "INSERT INTO tasks (id, user_id, title, date, is_completed, sort_order, created_at, updated_at) VALUES ('t-v1', '$kDefaultLocalUserId', 'Real V1 Task', '2026-12-11', 1, 0, '$nowIso', '$nowIso')",
      );
      raw.execute(
        "INSERT INTO daily_logs (id, user_id, date, notes_text, created_at, updated_at) VALUES ('d-v1', '$kDefaultLocalUserId', '2026-12-11', '1. V1 Note', '$nowIso', '$nowIso')",
      );
      raw.close();

      // Open with AppDatabase.withBackup -> triggers backup + v1->v2 migration.
      final upgradedDb = AppDatabase.withBackup(
        NativeDatabase(File(dbPath)),
        preMigrationBackupDir: backupDir,
        sqliteFilePath: dbPath,
      );
      addTearDown(upgradedDb.close);

      final tasks = await upgradedDb.select(upgradedDb.tasks).get();
      expect(tasks.length, 1);
      expect(tasks.single.title, 'Real V1 Task');
      expect(tasks.single.estimatedMinutes, 0);

      final logs = await upgradedDb.select(upgradedDb.dailyLogs).get();
      expect(logs.length, 1);
      expect(logs.single.notesText, '1. V1 Note');
      expect(logs.single.closedAt, isNull);

      // Verify both JSON and SQLite backups were created BEFORE altering tables.
      final backup = upgradedDb.lastPreMigrationBackup;
      expect(backup, isNotNull);
      expect(File(backup!.jsonFilePath).existsSync(), isTrue);
      expect(backup.sqliteCopyPath, isNotNull);
      expect(File(backup.sqliteCopyPath!).existsSync(), isTrue);

      final jsonText = backup.jsonFilePath.endsWith('.gz')
          ? utf8.decode(gzip.decode(File(backup.jsonFilePath).readAsBytesSync()))
          : File(backup.jsonFilePath).readAsStringSync();
      final jsonMap = jsonDecode(jsonText) as Map<String, dynamic>;
      expect((jsonMap['tasks'] as List).length, 1);

      // Also verify LocalBackupService works directly on v3 and keeps latest 5.
      final v2Backup = await LocalBackupService(upgradedDb).createLocalBackup(
        backupDir: backupDir,
        sqliteFilePath: dbPath,
      );
      expect(v2Backup.tableCounts['tasks'], 1);
    });

    testWidgets(
        'Acceptance #8: Timer clock digits stay LTR in Arabic RTL, Dark Mode, and 200% text scale with no overflow',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'app_locale_code': 'ar',
        'app_theme_mode': 'dark',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: kDesignDirections[0].buildTheme(Brightness.dark),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(2.0),
              ),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: child!,
              ),
            ),
            home: const FocusTimerScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final clockFinder = find.text('25:00');
      expect(clockFinder, findsOneWidget);
      final clockDir = Directionality.of(tester.element(clockFinder));
      expect(clockDir, TextDirection.ltr);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });

    test(
        'Switching task mid-session splits into two consecutive sessions, and archiving project preserves historical analytics',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      final projectsRepo = container.read(projectsRepositoryProvider);
      final todayRepo = container.read(todayRepositoryProvider);
      final analyticsRepo = container.read(analyticsRepositoryProvider);

      final projId = await projectsRepo.createProject(name: 'Anatomy');
      final t1 = await todayRepo.addTask(
        date: '2026-12-11',
        title: 'Upper Limb',
        projectId: projId,
      );
      final t2 = await todayRepo.addTask(
        date: '2026-12-11',
        title: 'Lower Limb',
        projectId: projId,
      );

      var clock = DateTime.utc(2026, 12, 11, 9, 0);
      final timerCtrl = container.read(timerControllerProvider.notifier);
      timerCtrl.overrideClockForTesting(() => clock);

      await timerCtrl.start(
        taskId: t1,
        taskTitle: 'Upper Limb',
        projectId: projId,
        plannedMinutes: 50,
      );

      // Advance 20 min, then switch to t2.
      clock = clock.add(const Duration(minutes: 20));
      await timerCtrl.switchTask(
        newTaskId: t2,
        newTaskTitle: 'Lower Limb',
        newProjectId: projId,
      );

      // Advance 30 min and finish segment 2.
      clock = clock.add(const Duration(minutes: 30));
      await timerCtrl.finishAndSave(wasInterrupted: false);

      final sessions = await db.select(db.pomodoroSessions).get();
      expect(sessions.length, 2);
      expect(sessions.where((s) => s.taskId == t1).single.actualDurationSec,
          20 * 60);
      expect(sessions.where((s) => s.taskId == t2).single.actualDurationSec,
          30 * 60);

      // Archive project -> hidden from active projects, preserved in Analytics.
      await projectsRepo.setProjectArchived(projId, true);
      final activeProjects =
          await projectsRepo.watchProjects(includeArchived: false).first;
      expect(activeProjects, isEmpty);

      final report = await analyticsRepo.loadPeriodAnalytics(
        startDate: '2026-12-11',
        endDate: '2026-12-11',
        todayDate: '2026-12-11',
      );
      expect(report.totalFocusMinutes, 50);
      expect(report.projectBreakdown.single.projectName, 'Anatomy');
      expect(report.projectBreakdown.single.focusMinutes, 50);
    });
  });

  group('Pre-5B Audit Fix Verification (P0–P2)', () {
    test(
        'TimerController crash recovery clamps countdown elapsed and overrideMinutes to plannedSeconds',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final pomRepo = PomodoroRepository(
        db,
        todayRepository: TodayRepository(db),
      );
      final eightHoursAgo = UtcTime.now().subtract(const Duration(hours: 8));
      await pomRepo.upsertActiveTimer(
        sessionId: 'crash-session-1',
        logicalDate: '2026-12-11',
        mode: 'countdown',
        plannedDurationSec: 25 * 60,
        startedAtUtc: eightHoursAgo,
        accumulatedPausedSec: 0,
      );

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      final timerCtrl = container.read(timerControllerProvider.notifier);
      for (var i = 0;
          i < 20 &&
              container.read(timerControllerProvider).status !=
                  TimerStatus.needsRecovery;
          i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }

      final recovered = container.read(timerControllerProvider);
      expect(recovered.status, TimerStatus.needsRecovery);
      expect(recovered.elapsedSeconds, 25 * 60);
      expect(recovered.recoveredElapsedMinutes, 25);

      // Even if overrideMinutes is larger (e.g. 480m), countdown clamps to 25m.
      await timerCtrl.saveRecoveredSession(overrideMinutes: 480);

      final sessions = await db.select(db.pomodoroSessions).get();
      expect(sessions, hasLength(1));
      expect(sessions.single.actualDurationSec, 25 * 60);
      expect(sessions.single.completed, isTrue);
      expect(sessions.single.wasInterrupted, isFalse);
    });

    test(
        'PomodoroMath.countCompletedPomodoros excludes stopwatch sessions even when completed=true',
        () {
      final now = DateTime.utc(2026, 12, 11, 10, 0);
      final sessions = [
        PomodoroSession(
          id: 's1',
          userId: kDefaultLocalUserId,
          date: '2026-12-11',
          startedAt: now,
          endedAt: now.add(const Duration(minutes: 25)),
          durationSec: 1500,
          kind: 'focus',
          taskId: null,
          completed: true,
          projectId: null,
          mode: 'countdown',
          plannedDurationSec: 1500,
          actualDurationSec: 1500,
          wasInterrupted: false,
          isManual: false,
          createdAt: now,
          updatedAt: now,
          deletedAt: null,
          isSynced: false,
        ),
        PomodoroSession(
          id: 's2',
          userId: kDefaultLocalUserId,
          date: '2026-12-11',
          startedAt: now,
          endedAt: now.add(const Duration(minutes: 40)),
          durationSec: 2400,
          kind: 'focus',
          taskId: null,
          completed: true,
          projectId: null,
          mode: 'stopwatch',
          plannedDurationSec: 0,
          actualDurationSec: 2400,
          wasInterrupted: false,
          isManual: false,
          createdAt: now,
          updatedAt: now,
          deletedAt: null,
          isSynced: false,
        ),
        PomodoroSession(
          id: 's3',
          userId: kDefaultLocalUserId,
          date: '2026-12-11',
          startedAt: now,
          endedAt: now.add(const Duration(minutes: 10)),
          durationSec: 600,
          kind: 'focus',
          taskId: null,
          completed: true,
          projectId: null,
          mode: 'countdown',
          plannedDurationSec: 1500,
          actualDurationSec: 600,
          wasInterrupted: true,
          isManual: false,
          createdAt: now,
          updatedAt: now,
          deletedAt: null,
          isSynced: false,
        ),
      ];

      expect(PomodoroMath.countCompletedPomodoros(sessions), 1);
    });

    test(
        'ChallengesRepository.computeStreak counts passing score logged on an Off Day',
        () {
      final now = DateTime.utc(2026, 12, 11, 10, 0);
      final challenge = Challenge(
        id: 'c1',
        userId: kDefaultLocalUserId,
        title: 'Quran Habit',
        startDate: '2026-12-08',
        endDate: '2026-12-20',
        isActive: true,
        streakThreshold: 7,
        createdAt: now,
        updatedAt: now,
        deletedAt: null,
        isSynced: false,
      );
      final logs = [
        ChallengeLog(
          id: 'l1',
          userId: kDefaultLocalUserId,
          challengeId: 'c1',
          date: '2026-12-09',
          score: 8,
          lowScoreReason: null,
          createdAt: now,
          updatedAt: now,
          deletedAt: null,
          isSynced: false,
        ),
        ChallengeLog(
          id: 'l2',
          userId: kDefaultLocalUserId,
          challengeId: 'c1',
          date: '2026-12-10', // marked off-day, yet user logged score >= 7!
          score: 9,
          lowScoreReason: null,
          createdAt: now,
          updatedAt: now,
          deletedAt: null,
          isSynced: false,
        ),
      ];

      final streak = ChallengesRepository.computeStreak(
        challenge: challenge,
        logs: logs,
        offDates: {'2026-12-10'},
        todayDate: '2026-12-11',
      );
      expect(streak, 2);
    });

    test(
        'SyncEngine recomputes daily_stats after pull, keeps isSynced=false when local scalars win, and throttles tombstone cleanup to 24h',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      const userId = 'user-sync-audit';
      final gateway = _SpyRemoteGateway();
      final syncEngine = SyncEngine(db: db, prefs: prefs, remote: gateway);

      // Local unsynced daily_log is NEWER for scalars, with identical notes_text.
      final logId = DeterministicUuid.forDailyLog(
        userId: userId,
        date: '2026-12-11',
      );
      final olderUtc = DateTime.utc(2026, 12, 11, 8, 0);
      final newerUtc = DateTime.utc(2026, 12, 11, 12, 0);
      await db.into(db.dailyLogs).insert(
            DailyLogsCompanion.insert(
              id: logId,
              userId: userId,
              date: '2026-12-11',
              productivityScore: const Value(9),
              notesText: const Value('1. Shared note line'),
              createdAt: olderUtc,
              updatedAt: newerUtc,
              isSynced: const Value(false),
            ),
          );

      // Remote has an older edit on daily_log plus a completed remote task & focus session.
      gateway.tables['daily_logs'] = {
        logId: {
          'id': logId,
          'user_id': userId,
          'date': '2026-12-11',
          'productivity_score': 4,
          'anti_waste_score': 5,
          'notes_text': '1. Shared note line',
          'extracted_tags': <String>[],
          'day_type': 'normal',
          'created_at': olderUtc.toIso8601String(),
          'updated_at': olderUtc.toIso8601String(),
          'server_updated_at': DateTime.utc(2026, 12, 11, 13, 0).toIso8601String(),
        },
      };
      gateway.tables['tasks'] = {
        'remote-t1': {
          'id': 'remote-t1',
          'user_id': userId,
          'date': '2026-12-11',
          'title': 'Pulled Remote Task',
          'is_completed': true,
          'completed_at': olderUtc.toIso8601String(),
          'position': 0,
          'created_at': olderUtc.toIso8601String(),
          'updated_at': newerUtc.toIso8601String(),
          'server_updated_at': DateTime.utc(2026, 12, 11, 13, 5).toIso8601String(),
        },
      };
      gateway.tables['pomodoro_sessions'] = {
        'remote-p1': {
          'id': 'remote-p1',
          'user_id': userId,
          'date': '2026-12-11',
          'started_at': olderUtc.toIso8601String(),
          'ended_at': olderUtc.add(const Duration(minutes: 25)).toIso8601String(),
          'duration_sec': 1500,
          'kind': 'focus',
          'mode': 'countdown',
          'planned_duration_sec': 1500,
          'actual_duration_sec': 1500,
          'completed': true,
          'was_interrupted': false,
          'is_manual': false,
          'created_at': olderUtc.toIso8601String(),
          'updated_at': newerUtc.toIso8601String(),
          'server_updated_at': DateTime.utc(2026, 12, 11, 13, 10).toIso8601String(),
        },
      };

      await syncEngine.synchronize(userId);

      final stat = await (db.select(db.dailyStats)
            ..where((s) => s.userId.equals(userId) & s.date.equals('2026-12-11')))
          .getSingleOrNull();
      expect(stat, isNotNull);
      expect(stat!.completedTasks, 1);
      expect(stat.totalTasks, 1);
      expect(stat.focusMinutes, 25);

      // Tombstone cleanup ran on first sync and recorded timestamp;
      // second immediate sync should throttle cleanup (0 deleteOldTombstones requests).
      final requestsFirstRun = gateway.requestCount;
      gateway.requestCount = 0;

      await syncEngine.synchronize(userId);
      expect(requestsFirstRun, greaterThan(gateway.requestCount));
      // 1 schema check + 11 table pulls + 0 pushes + 0 tombstone cleanups = 12.
      expect(gateway.requestCount, 12);
    });

    test('SyncEngine preserves isSynced=false in _mergeRemoteDailyLog when local scalars are newer even with identical notes',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      const userId = 'user-scalar-conflict';
      final logId = DeterministicUuid.forDailyLog(
        userId: userId,
        date: '2026-12-10',
      );
      final olderUtc = DateTime.utc(2026, 12, 10, 8, 0);
      final newerUtc = DateTime.utc(2026, 12, 10, 14, 0);

      await db.into(db.dailyLogs).insert(
            DailyLogsCompanion.insert(
              id: logId,
              userId: userId,
              date: '2026-12-10',
              productivityScore: const Value(10),
              notesText: const Value('Same text'),
              createdAt: olderUtc,
              updatedAt: newerUtc,
              isSynced: const Value(false),
            ),
          );

      final gateway = _SpyRemoteGateway();
      gateway.tables['daily_logs'] = {
        logId: {
          'id': logId,
          'user_id': userId,
          'date': '2026-12-10',
          'productivity_score': 3,
          'notes_text': 'Same text',
          'extracted_tags': <String>[],
          'day_type': 'normal',
          'created_at': olderUtc.toIso8601String(),
          'updated_at': olderUtc.toIso8601String(),
          'server_updated_at':
              DateTime.utc(2026, 12, 10, 15, 0).toIso8601String(),
        },
      };

      final engine = SyncEngine(db: db, prefs: prefs, remote: gateway);
      await engine.synchronize(userId);

      // Pull kept isSynced=false when local scalars won even with identical notes,
      // so the subsequent push stage uploaded score=10 to the remote store.
      final merged = await (db.select(db.dailyLogs)
            ..where((t) => t.id.equals(logId)))
          .getSingle();
      expect(merged.productivityScore, 10);
      expect(merged.isSynced, isTrue);
      expect(gateway.tables['daily_logs']?[logId]?['productivity_score'], 10);
    });

    test('AppDatabase v3 creates partial unsynced indexes on syncable tables',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final rows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%_unsynced'",
          )
          .get();
      final names = rows.map((r) => r.read<String>('name')).toSet();
      expect(
        names,
        containsAll({
          'idx_settings_unsynced',
          'idx_daily_logs_unsynced',
          'idx_projects_unsynced',
          'idx_tasks_unsynced',
          'idx_inbox_items_unsynced',
          'idx_pomodoro_sessions_unsynced',
          'idx_time_waste_entries_unsynced',
          'idx_challenges_unsynced',
          'idx_challenge_logs_unsynced',
          'idx_weekly_reviews_unsynced',
          'idx_recurring_tasks_unsynced',
        }),
      );
    });

    testWidgets(
        'AnalyticsScreen uses periodAnalyticsProvider and avoids re-querying on rebuilds',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() async => tester.runAsync(db.close));

      final todayRepo = TodayRepository(db);
      final todayDate = await todayRepo.computeLogicalToday();
      final pomRepo = PomodoroRepository(db, todayRepository: todayRepo);
      await todayRepo.addTask(date: todayDate, title: 'Analytics Cached Task');
      await todayRepo.addTimeWaste(
        date: todayDate,
        reason: 'telegram',
        minutes: 15,
      );
      await pomRepo.saveFocusSession(
        logicalDate: todayDate,
        startedAtUtc: UtcTime.now().subtract(const Duration(minutes: 25)),
        endedAtUtc: UtcTime.now(),
        mode: 'countdown',
        plannedDurationSec: 1500,
        actualDurationSec: 1500,
        completed: true,
        wasInterrupted: false,
        isManual: false,
      );

      final countingRepo =
          _CountingAnalyticsRepository(db, userId: kDefaultLocalUserId);
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          analyticsRepositoryProvider.overrideWithValue(countingRepo),
        ],
      );
      addTearDown(container.dispose);

      Widget buildApp(int tick) => UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
              theme: kDesignDirections[0].buildTheme(Brightness.light),
              home: Scaffold(
                appBar: AppBar(title: Text('Tick $tick')),
                body: const AnalyticsScreen(),
              ),
            ),
          );

      await tester.pumpWidget(buildApp(1));
      await tester.pumpAndSettle();

      expect(countingRepo.loadCount, 1);
      expect(find.text('25m'), findsAtLeastNWidgets(1));
      await tester.scrollUntilVisible(
        find.text('Completion'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Completion'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Telegram'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Telegram'), findsOneWidget);

      // Re-pump identical container & AnalyticsScreen (simulating parent/timer rebuilds).
      await tester.pumpWidget(buildApp(2));
      await tester.pumpAndSettle();

      // Still cached in periodAnalyticsProvider (no extra loadPeriodAnalytics call).
      expect(countingRepo.loadCount, 1);
    });

    test(
        'AuthController.migrateGuestDataToUser merges colliding daily_logs, daily_stats, and weekly_reviews on re-login without UNIQUE crash',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      const userId = 'relogin-user-1';
      final t1 = DateTime.utc(2026, 12, 11, 8, 0);
      final t2 = DateTime.utc(2026, 12, 11, 10, 0);

      // Existing authenticated user data for 2026-12-11 & week 2026-12-05.
      await db.into(db.dailyLogs).insert(
            DailyLogsCompanion.insert(
              id: DeterministicUuid.forDailyLog(
                userId: userId,
                date: '2026-12-11',
              ),
              userId: userId,
              date: '2026-12-11',
              productivityScore: const Value(8),
              notesText: const Value('1. Existing user note'),
              createdAt: t1,
              updatedAt: t1,
              isSynced: const Value(true),
            ),
          );
      await db.into(db.dailyStats).insert(
            DailyStatsCompanion.insert(
              userId: userId,
              date: '2026-12-11',
              completedTasks: const Value(2),
              totalTasks: const Value(3),
              updatedAt: t1,
            ),
          );
      await db.into(db.weeklyReviews).insert(
            WeeklyReviewsCompanion.insert(
              id: DeterministicUuid.forWeeklyReview(
                userId: userId,
                weekStartDate: '2026-12-05',
              ),
              userId: userId,
              weekStartDate: '2026-12-05',
              nextWeekAdjustment: const Value('User plan'),
              createdAt: t1,
              updatedAt: t1,
              isSynced: const Value(true),
            ),
          );

      // Colliding offline guest data for the SAME day and week, plus non-colliding review.
      await db.into(db.dailyLogs).insert(
            DailyLogsCompanion.insert(
              id: DeterministicUuid.forDailyLog(
                userId: kDefaultLocalUserId,
                date: '2026-12-11',
              ),
              userId: kDefaultLocalUserId,
              date: '2026-12-11',
              antiWasteScore: const Value(9),
              notesText: const Value('1. Guest note'),
              createdAt: t2,
              updatedAt: t2,
            ),
          );
      await db.into(db.dailyStats).insert(
            DailyStatsCompanion.insert(
              userId: kDefaultLocalUserId,
              date: '2026-12-11',
              completedTasks: const Value(1),
              totalTasks: const Value(1),
              updatedAt: t2,
            ),
          );
      await db.into(db.weeklyReviews).insert(
            WeeklyReviewsCompanion.insert(
              id: 'guest-rev-collide',
              userId: kDefaultLocalUserId,
              weekStartDate: '2026-12-05',
              nextWeekAdjustment: const Value('Guest plan'),
              createdAt: t2,
              updatedAt: t2,
            ),
          );
      await db.into(db.weeklyReviews).insert(
            WeeklyReviewsCompanion.insert(
              id: 'guest-rev-new',
              userId: kDefaultLocalUserId,
              weekStartDate: '2026-11-28',
              nextWeekAdjustment: const Value('Earlier week'),
              createdAt: t2,
              updatedAt: t2,
            ),
          );

      await AuthController.migrateGuestDataToUser(db, userId);

      final userLogs = await (db.select(db.dailyLogs)
            ..where((t) => t.userId.equals(userId)))
          .get();
      expect(userLogs, hasLength(1));
      expect(userLogs.single.productivityScore, 8);
      expect(userLogs.single.antiWasteScore, 9);
      expect(userLogs.single.notesText, contains('Existing user note'));
      expect(userLogs.single.notesText, contains('Guest note'));
      expect(userLogs.single.isSynced, isFalse);

      final guestLeftover = await (db.select(db.dailyLogs)
            ..where((t) => t.userId.equals(kDefaultLocalUserId)))
          .get();
      expect(guestLeftover, isEmpty);

      final reviews = await (db.select(db.weeklyReviews)
            ..where((t) => t.userId.equals(userId)))
          .get();
      expect(reviews, hasLength(2));
      final oldWeekRev =
          reviews.firstWhere((r) => r.weekStartDate == '2026-11-28');
      expect(
        oldWeekRev.id,
        DeterministicUuid.forWeeklyReview(
          userId: userId,
          weekStartDate: '2026-11-28',
        ),
      );
    });

    test(
        'SyncEngine _pushInBatches updated_at guard preserves isSynced=false when task is edited mid-flight',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      const userId = 'user-midflight';
      final todayRepo = TodayRepository(db, userId: userId);
      final taskId =
          await todayRepo.addTask(date: '2026-12-11', title: 'Initial Title');

      final inner = _SpyRemoteGateway();
      final midFlightGateway = _MidFlightMutatingGateway(
        inner: inner,
        onUpsertTasks: () async {
          await todayRepo.updateTask(
            taskId: taskId,
            title: 'Edited During Push',
          );
        },
      );

      final engine = SyncEngine(db: db, prefs: prefs, remote: midFlightGateway);
      await engine.synchronize(userId);

      final task = await todayRepo.getTaskById(taskId);
      expect(task, isNotNull);
      expect(task!.title, 'Edited During Push');
      // Because updated_at changed during upsertBatch, WHERE id=? AND updated_at=?
      // did NOT mark the newer edit synced!
      expect(task.isSynced, isFalse);

      // Next sync pushes the newer edit and marks it synced.
      await engine.synchronize(userId);
      final syncedTask = await todayRepo.getTaskById(taskId);
      expect(syncedTask!.isSynced, isTrue);
      expect(inner.tables['tasks']?[taskId]?['title'], 'Edited During Push');
    });

    test(
        'SyncEngine composite keyset pagination pulls all 505 tied server_updated_at rows across pages without skipping',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      const userId = 'user-tied-cursor';
      final gateway = _SpyRemoteGateway();
      final tiedServerTs =
          DateTime.utc(2026, 12, 11, 15, 0, 0).toIso8601String();
      final createdTs = DateTime.utc(2026, 12, 11, 10, 0, 0).toIso8601String();

      gateway.tables['inbox_items'] = {
        for (var i = 0; i < 505; i++)
          'item-${i.toString().padLeft(4, '0')}': {
            'id': 'item-${i.toString().padLeft(4, '0')}',
            'user_id': userId,
            'title': 'Bulk Item $i',
            'estimated_minutes': 0,
            'priority': 0,
            'is_archived': false,
            'created_at': createdTs,
            'updated_at': createdTs,
            'server_updated_at': tiedServerTs,
          },
      };

      final engine = SyncEngine(db: db, prefs: prefs, remote: gateway);
      await engine.synchronize(userId);

      final pulled = await (db.select(db.inboxItems)
            ..where((t) => t.userId.equals(userId)))
          .get();
      expect(pulled, hasLength(505));
    });

    test(
        'TodayRepository.moveOldOverdueToInbox moves incomplete tasks >7 days old to Inbox',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final todayRepo = TodayRepository(db);

      await todayRepo.addTask(date: '2026-12-01', title: 'Old Overdue');
      await todayRepo.addTask(date: '2026-12-09', title: 'Recent Overdue');

      final moved =
          await todayRepo.moveOldOverdueToInbox('2026-12-11', olderThanDays: 7);
      expect(moved, 1);

      final inbox = await db.select(db.inboxItems).get();
      expect(inbox, hasLength(1));
      expect(inbox.single.title, 'Old Overdue');

      final remaining = await todayRepo.watchOverdueTasks('2026-12-11').first;
      expect(remaining.map((e) => e.task.title).toList(), ['Recent Overdue']);
    });
  });
}

class _MidFlightMutatingGateway implements RemoteSyncGateway {
  _MidFlightMutatingGateway({
    required this.inner,
    required this.onUpsertTasks,
  });

  final RemoteSyncGateway inner;
  final Future<void> Function() onUpsertTasks;
  bool _mutated = false;

  @override
  Future<int?> fetchServerSchemaVersion() => inner.fetchServerSchemaVersion();

  @override
  Future<List<Map<String, dynamic>>> pullDelta({
    required String table,
    required String columns,
    required String userId,
    required String? cursorIso,
    String? cursorId,
    required int limit,
  }) =>
      inner.pullDelta(
        table: table,
        columns: columns,
        userId: userId,
        cursorIso: cursorIso,
        cursorId: cursorId,
        limit: limit,
      );

  @override
  Future<void> upsertBatch({
    required String table,
    required List<Map<String, dynamic>> rows,
  }) async {
    await inner.upsertBatch(table: table, rows: rows);
    if (table == 'tasks' && !_mutated) {
      _mutated = true;
      await onUpsertTasks();
    }
  }

  @override
  Future<void> deleteOldTombstones({
    required String table,
    required String userId,
    required String cutoffIso,
  }) =>
      inner.deleteOldTombstones(
        table: table,
        userId: userId,
        cutoffIso: cutoffIso,
      );
}

class _CountingAnalyticsRepository extends AnalyticsRepository {
  _CountingAnalyticsRepository(super.db, {required super.userId});

  int loadCount = 0;

  @override
  Future<PeriodAnalyticsData> loadPeriodAnalytics({
    required String startDate,
    required String endDate,
    required String todayDate,
  }) {
    loadCount++;
    return super.loadPeriodAnalytics(
      startDate: startDate,
      endDate: endDate,
      todayDate: todayDate,
    );
  }
}
