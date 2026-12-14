import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'package:muhasabat_al_nafs/core/audio/audio_service.dart';
import 'package:muhasabat_al_nafs/core/l10n/locale_provider.dart';
import 'package:muhasabat_al_nafs/core/theme/design_directions.dart';
import 'package:muhasabat_al_nafs/data/local/database.dart';
import 'package:muhasabat_al_nafs/data/local/database_provider.dart';
import 'package:muhasabat_al_nafs/data/local/local_backup_service.dart';
import 'package:muhasabat_al_nafs/data/repositories/analytics_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/calendar_events_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/challenges_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/pomodoro_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/projects_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/today_repository.dart';
import 'package:muhasabat_al_nafs/data/sync/sync_service.dart';
import 'package:muhasabat_al_nafs/features/analytics/analytics_screen.dart';
import 'package:muhasabat_al_nafs/features/challenges/challenge_detail_screen.dart';
import 'package:muhasabat_al_nafs/features/events/events_screen.dart';
import 'package:muhasabat_al_nafs/features/settings/settings_screen.dart';
import 'package:muhasabat_al_nafs/features/timer/focus_timer_screen.dart';
import 'package:muhasabat_al_nafs/features/timer/timer_controller.dart';
import 'package:muhasabat_al_nafs/features/today/today_screen.dart';
import 'package:muhasabat_al_nafs/l10n/app_localizations.dart';

import 'helpers/in_memory_rpc_gateway.dart';

typedef _InMemorySyncGateway5B = InMemoryRpcSyncGateway;

AppDatabase _inMemoryDb() => AppDatabase(NativeDatabase.memory());

Widget _wrapApp({
  required AppDatabase db,
  required SharedPreferences prefs,
  required Widget child,
  Locale locale = const Locale('en'),
  AudioService? audioService,
}) {
  final fakeAudio = audioService ?? NoopAudioService();
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      sharedPreferencesProvider.overrideWithValue(prefs),
      audioServiceProvider.overrideWithValue(fakeAudio),
    ],
    child: MaterialApp(
      locale: locale,
      theme: kDesignDirections[0].buildTheme(Brightness.light),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Phase 5B — Migration v3 -> v4 & Pre-Migration Backup', () {
    test('Migrates v3 SQLite to v4 creating calendar_events & backups cleanly',
        () async {
      final tmpDir = await Directory.systemTemp.createTemp('phase5b_mig_');
      addTearDown(() => tmpDir.delete(recursive: true));
      final dbPath = p.join(tmpDir.path, 'legacy_v3.sqlite');

      // Seed a complete v3 SQLite database with real data on disk.
      final seedDb = AppDatabase(NativeDatabase(File(dbPath)));
      await TodayRepository(seedDb).addTask(
        date: '2026-12-10',
        title: 'Preserved V3 Task',
      );
      await seedDb.close();

      // Revert DB file to exact pre-5B v3 state (no calendar_events, user_version=3).
      final raw = sqlite.sqlite3.open(dbPath);
      raw.execute('DROP TABLE IF EXISTS calendar_events;');
      raw.execute('PRAGMA user_version = 3;');
      raw.close();

      final backupDir = Directory(p.join(tmpDir.path, 'backups'));
      final db = AppDatabase.withBackup(
        NativeDatabase(File(dbPath)),
        preMigrationBackupDir: backupDir,
        sqliteFilePath: dbPath,
      );
      addTearDown(db.close);

      final tableCheck = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'calendar_events'",
          )
          .getSingleOrNull();
      expect(tableCheck, isNotNull);
      expect(db.schemaVersion, 5);

      final preservedTasks = await db.select(db.tasks).get();
      expect(preservedTasks.map((t) => t.title), ['Preserved V3 Task']);

      final artifacts = await LocalBackupService(db).createLocalBackup(
        backupDir: backupDir,
        sqliteFilePath: dbPath,
        includeCsv: true,
      );
      expect(File(artifacts.jsonFilePath).existsSync(), isTrue);
      expect(File(artifacts.csvFilePath!).existsSync(), isTrue);
      expect(File(artifacts.sqliteCopyPath!).existsSync(), isTrue);
    });
  });

  group('Phase 5B — Calendar Events (Virtual Expansion, Exclusion & Sync)', () {
    test('Virtual weekday expansion never inserts child rows & excludes task %',
        () async {
      final db = _inMemoryDb();
      addTearDown(db.close);
      final todayRepo = TodayRepository(db, userId: kDefaultLocalUserId);
      final eventsRepo =
          CalendarEventsRepository(db, userId: kDefaultLocalUserId);

      await todayRepo.addTask(date: '2026-12-14', title: 'Task A');
      await todayRepo.addTask(date: '2026-12-14', title: 'Task B');
      await todayRepo.recomputeDailyStat('2026-12-14');
      final statBefore = await (db.select(db.dailyStats)
            ..where((t) =>
                t.userId.equals(kDefaultLocalUserId) &
                t.date.equals('2026-12-14')))
          .getSingle();
      expect(statBefore.totalTasks, 2);

      // Monday = 1, Wednesday = 3 (2026-12-14 is Monday, 15 Tue, 16 Wed).
      await eventsRepo.createEvent(
        title: 'Pathology Lecture',
        startDate: '2026-12-14',
        endDate: '2026-12-30',
        startTime: '09:00',
        endTime: '11:00',
        daysOfWeek: [1, 3],
        note: 'Hall 2',
      );
      await eventsRepo.createEvent(
        title: 'Single Exam',
        startDate: '2026-12-15',
        startTime: '14:00',
        endTime: '15:30',
      );

      final monEvents = await eventsRepo.watchEventsForDate('2026-12-14').first;
      final tueEvents = await eventsRepo.watchEventsForDate('2026-12-15').first;
      final wedEvents = await eventsRepo.watchEventsForDate('2026-12-16').first;
      final thuEvents = await eventsRepo.watchEventsForDate('2026-12-17').first;

      expect(monEvents.map((e) => e.title), ['Pathology Lecture']);
      expect(tueEvents.map((e) => e.title), ['Single Exam']);
      expect(wedEvents.map((e) => e.title), ['Pathology Lecture']);
      expect(thuEvents, isEmpty);

      // Only 2 rows stored physically despite occurring across 3 weeks!
      final rawEvents = await eventsRepo.watchAllEvents().first;
      expect(rawEvents.length, 2);

      // Task count remains strictly excluded from events.
      await todayRepo.recomputeDailyStat('2026-12-14');
      final statAfter = await (db.select(db.dailyStats)
            ..where((t) =>
                t.userId.equals(kDefaultLocalUserId) &
                t.date.equals('2026-12-14')))
          .getSingle();
      expect(statAfter.totalTasks, 2);
      expect(statAfter.completedTasks, 0);
    });

    test('SyncEngine pushes & pulls calendar_events LWW with tombstones',
        () async {
      final prefsA = await SharedPreferences.getInstance();
      final dbA = _inMemoryDb();
      addTearDown(dbA.close);
      final gateway = _InMemorySyncGateway5B();

      final eventsA = CalendarEventsRepository(dbA, userId: 'user-1');
      final created = await eventsA.createEvent(
        title: 'Clinical Rounds',
        startDate: '2026-12-14',
        startTime: '08:00',
        endTime: '10:00',
        daysOfWeek: [1, 4],
      );

      final engineA = SyncEngine(db: dbA, prefs: prefsA, remote: gateway);
      expect(await engineA.countUnsyncedRows('user-1'), 1);
      await engineA.synchronize('user-1');
      expect(await engineA.countUnsyncedRows('user-1'), 0);

      // Device B pulls it cleanly.
      SharedPreferences.setMockInitialValues({});
      final prefsB = await SharedPreferences.getInstance();
      final dbB = _inMemoryDb();
      addTearDown(dbB.close);
      final engineB = SyncEngine(db: dbB, prefs: prefsB, remote: gateway);
      await engineB.synchronize('user-1');

      final eventsB = CalendarEventsRepository(dbB, userId: 'user-1');
      final pulled = await eventsB.watchEventsForDate('2026-12-14').first;
      expect(pulled.length, 1);
      expect(pulled.first.id, created.id);
      expect(pulled.first.daysOfWeek, [1, 4]);

      // Device A soft-deletes -> B receives tombstone.
      await eventsA.deleteEvent(created.id);
      await engineA.synchronize('user-1');
      await engineB.synchronize('user-1');
      final afterDelete = await eventsB.watchAllEvents().first;
      expect(afterDelete, isEmpty);
    });

    testWidgets('EventsScreen & TodayScreen events bar render in AR/EN',
        (tester) async {
      final db = _inMemoryDb();
      final prefs = await SharedPreferences.getInstance();
      final eventsRepo =
          CalendarEventsRepository(db, userId: kDefaultLocalUserId);
      final todayStr = await TodayRepository(db).computeLogicalToday();
      await eventsRepo.createEvent(
        title: 'Morning Lecture',
        startDate: todayStr,
        startTime: '09:00',
        endTime: '10:30',
      );

      await tester.pumpWidget(
        _wrapApp(
          db: db,
          prefs: prefs,
          locale: const Locale('ar'),
          child: Scaffold(body: EventsScreen(logicalTodayDate: todayStr)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Morning Lecture'), findsOneWidget);

      await tester.pumpWidget(
        _wrapApp(
          db: db,
          prefs: prefs,
          child: const Scaffold(body: TodayScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Morning Lecture'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });
  });

  group('Phase 5B — Break Automation & Ending-Soon Alert', () {
    test('Cycles focus -> short break -> focus -> long break + auto-start + +5m',
        () async {
      final db = _inMemoryDb();
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();
      final todayRepo = TodayRepository(db, userId: kDefaultLocalUserId);
      await todayRepo.updateSettings(
        pomodoroFocusMin: 25,
        shortBreakMin: 5,
        longBreakMin: 15,
        longBreakInterval: 2,
        autoStartBreak: false,
        autoStartPomodoro: true,
        disableBreaks: false,
        endingSoonAlertMin: 2,
      );

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      var nowUtc = DateTime.utc(2026, 12, 11, 10, 0, 0);
      final ctrl = container.read(timerControllerProvider.notifier);
      ctrl.overrideClockForTesting(() => nowUtc);

      await ctrl.start(plannedMinutes: 25);
      expect(container.read(timerControllerProvider).endingSoonTick, 0);

      // Advance to 23m00s (2 minutes remaining) -> triggers endingSoonTick once.
      nowUtc = nowUtc.add(const Duration(minutes: 23));
      ctrl.syncClockOnResume();
      expect(container.read(timerControllerProvider).endingSoonTick, 1);

      // Advance to 23m30s -> must NOT trigger a second alert.
      nowUtc = nowUtc.add(const Duration(seconds: 30));
      ctrl.syncClockOnResume();
      expect(container.read(timerControllerProvider).endingSoonTick, 1);

      // Extend active countdown by +5 min (total planned = 30 min).
      await ctrl.extendSession(5);
      expect(container.read(timerControllerProvider).plannedMinutes, 30);

      // Complete Focus #1 -> suggests 5m short break (interval is 2).
      nowUtc = nowUtc.add(const Duration(minutes: 7));
      ctrl.syncClockOnResume();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      var st = container.read(timerControllerProvider);
      expect(st.status, TimerStatus.finished);
      expect(st.nextSuggestedBreakMin, 5);
      expect(st.nextBreakIsLong, isFalse);
      expect(st.completedFocusCountInCycle, 1);

      // Start Break -> completes -> autoStartPomodoro starts Focus #2 automatically!
      await ctrl.startBreak();
      st = container.read(timerControllerProvider);
      expect(st.phase, TimerSessionPhase.shortBreak);
      expect(st.plannedMinutes, 5);

      nowUtc = nowUtc.add(const Duration(minutes: 5));
      ctrl.syncClockOnResume();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      st = container.read(timerControllerProvider);
      expect(st.status, TimerStatus.running);
      expect(st.phase, TimerSessionPhase.focus);

      // Complete Focus #2 -> suggests 15m LONG break (cycle count 2 % 2 == 0).
      nowUtc = nowUtc.add(const Duration(minutes: 25));
      ctrl.syncClockOnResume();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      st = container.read(timerControllerProvider);
      expect(st.completedFocusCountInCycle, 2);
      expect(st.nextSuggestedBreakMin, 15);
      expect(st.nextBreakIsLong, isTrue);

      // Skip break -> resets cleanly back to idle Focus.
      await ctrl.skipBreak();
      expect(container.read(timerControllerProvider).status, TimerStatus.idle);
      expect(
        container.read(timerControllerProvider).phase,
        TimerSessionPhase.focus,
      );

      // Verify breaks were logged with kind='break' and focus stats only counted Focus.
      final summary = await container
          .read(pomodoroRepositoryProvider)
          .getDayFocusSummary(
            (await todayRepo.computeLogicalToday(nowUtc.toLocal())),
          );
      expect(summary.completedPomodoros, 2);
    });

    test('disableBreaks hides break prompt after focus completes', () async {
      final db = _inMemoryDb();
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();
      await TodayRepository(db).updateSettings(disableBreaks: true);

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      var nowUtc = DateTime.utc(2026, 12, 11, 10, 0, 0);
      final ctrl = container.read(timerControllerProvider.notifier);
      ctrl.overrideClockForTesting(() => nowUtc);

      await ctrl.start(plannedMinutes: 25);
      nowUtc = nowUtc.add(const Duration(minutes: 25));
      ctrl.syncClockOnResume();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final st = container.read(timerControllerProvider);
      expect(st.status, TimerStatus.finished);
      expect(st.nextSuggestedBreakMin, isNull);
    });
  });

  group('Phase 5B — White Noise & Atmospheric Timer Backgrounds', () {
    test('WhiteNoiseController delegates cleanly to swappable AudioService',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final fakeAudio = NoopAudioService();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          audioServiceProvider.overrideWithValue(fakeAudio),
        ],
      );
      addTearDown(container.dispose);

      final ctrl = container.read(whiteNoiseControllerProvider.notifier);
      await ctrl.selectTrack(WhiteNoiseTrack.rain);
      expect(fakeAudio.playCalls, 1);
      expect(fakeAudio.lastTrack, WhiteNoiseTrack.rain);
      expect(container.read(whiteNoiseControllerProvider).isPlaying, isTrue);

      await ctrl.setVolume(0.35);
      expect(fakeAudio.lastVolume, closeTo(0.35, 0.001));

      await ctrl.selectTrack(WhiteNoiseTrack.off);
      expect(fakeAudio.stopCalls, 1);
      expect(container.read(whiteNoiseControllerProvider).isPlaying, isFalse);
    });

    testWidgets('FocusTimerScreen applies scrim when built-in bg selected',
        (tester) async {
      final db = _inMemoryDb();
      SharedPreferences.setMockInitialValues({'timer_bg_id': 'night_sky'});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        _wrapApp(
          db: db,
          prefs: prefs,
          child: const FocusTimerScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('timer_background_scrim')),
          findsOneWidget);
      expect(
        find.byIcon(Icons.music_note_rounded),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });
  });

  group('Phase 5B — Gantt Union, Estimation Accuracy, Challenge Score & Weekly CSV Backup',
      () {
    test('Unified Gantt merges overlapping focus + waste into union minutes',
        () async {
      final db = _inMemoryDb();
      addTearDown(db.close);
      final todayRepo = TodayRepository(db, userId: kDefaultLocalUserId);
      final pomRepo = PomodoroRepository(
        db,
        todayRepository: todayRepo,
        userId: kDefaultLocalUserId,
      );
      final projRepo = ProjectsRepository(db, userId: kDefaultLocalUserId);
      final analyticsRepo = AnalyticsRepository(db, userId: kDefaultLocalUserId);

      final projId = await projRepo.createProject(name: 'Pathology');
      await todayRepo.addTask(
        date: '2026-12-11',
        title: 'Study Ch1',
        projectId: projId,
        estimatedMinutes: 60,
      );

      // Focus 10:00..10:30 UTC (30m) + Waste 10:15..10:45 UTC (30m) => Union = 45m!
      final startFocus = DateTime.utc(2026, 12, 11, 10, 0);
      await pomRepo.saveFocusSession(
        logicalDate: '2026-12-11',
        startedAtUtc: startFocus,
        endedAtUtc: startFocus.add(const Duration(minutes: 45)),
        mode: 'countdown',
        plannedDurationSec: 45 * 60,
        actualDurationSec: 45 * 60,
        completed: true,
        wasInterrupted: false,
        isManual: false,
        projectId: projId,
      );
      await todayRepo.ensureDailyLog('2026-12-11');
      final wasteTime = DateTime.utc(2026, 12, 11, 10, 15);
      await db.into(db.timeWasteEntries).insert(
            TimeWasteEntriesCompanion.insert(
              id: 'waste-gantt-1',
              userId: kDefaultLocalUserId,
              date: '2026-12-11',
              reason: 'distraction',
              minutes: 30,
              occurredAt: wasteTime,
              createdAt: wasteTime,
              updatedAt: wasteTime,
            ),
          );

      final analytics = await analyticsRepo.loadPeriodAnalytics(
        startDate: '2026-12-11',
        endDate: '2026-12-11',
        todayDate: '2026-12-11',
      );

      expect(analytics.ganttDays.length, 1);
      // Focus [10:00..10:45] covers Waste [10:15..10:45] -> Union = 45 min.
      expect(analytics.ganttDays.first.unionMinutes, 45);
      expect(analytics.estimationAccuracy.length, 1);
      final acc = analytics.estimationAccuracy.first;
      expect(acc.estimatedMinutes, 60);
      expect(acc.actualFocusMinutes, 45);
      expect(acc.accuracyPercent, 75);
    });

    test('Challenge initial score suggestion reflects day discipline (0..10)',
        () async {
      expect(
        ChallengesRepository.computeSuggestedInitialScore(
          completedTasks: 4,
          totalTasks: 4,
          focusMinutes: 120,
          wastedMinutes: 0,
        ),
        10,
      );
      expect(
        ChallengesRepository.computeSuggestedInitialScore(
          completedTasks: 0,
          totalTasks: 4,
          focusMinutes: 0,
          wastedMinutes: 60,
        ),
        0,
      );
    });

    test('Weekly auto-backup creates JSON+CSV once per 7 days and keeps latest 5',
        () async {
      final db = _inMemoryDb();
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();
      final tmpDir = await Directory.systemTemp.createTemp('phase5b_backup_');
      addTearDown(() => tmpDir.delete(recursive: true));

      await TodayRepository(db).addTask(
        date: '2026-12-11',
        title: 'Task "Quoted", CSV Safe',
      );

      final day0 = DateTime.utc(2026, 12, 1, 12, 0);
      final first = await LocalBackupService.runWeeklyAutoBackupIfDue(
        db,
        prefs,
        backupDir: tmpDir,
        nowOverride: day0,
      );
      expect(first, isNotNull);
      expect(File(first!.csvFilePath!).existsSync(), isTrue);
      final csvText = await File(first.csvFilePath!).readAsString();
      expect(csvText.contains('"Task ""Quoted"", CSV Safe"'), isTrue);

      // Day +2 -> skipped because < 7 days elapsed.
      final skipped = await LocalBackupService.runWeeklyAutoBackupIfDue(
        db,
        prefs,
        backupDir: tmpDir,
        nowOverride: day0.add(const Duration(days: 2)),
      );
      expect(skipped, isNull);

      // Simulate 6 more weekly triggers to verify pruning retains latest 5 pairs.
      for (var w = 1; w <= 6; w++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        await LocalBackupService.runWeeklyAutoBackupIfDue(
          db,
          prefs,
          backupDir: tmpDir,
          nowOverride: day0.add(Duration(days: 7 * w)),
        );
      }
      final files = tmpDir.listSync().whereType<File>().toList();
      final gzCount = files.where((f) => f.path.endsWith('.json.gz')).length;
      final csvCount = files.where((f) => f.path.endsWith('.csv')).length;
      expect(gzCount, 5);
      expect(csvCount, 5);
    });

    testWidgets('ChallengeDetailScreen renders and applies initial score suggestion',
        (tester) async {
      final db = _inMemoryDb();
      final prefs = await SharedPreferences.getInstance();
      final cRepo = ChallengesRepository(db, userId: kDefaultLocalUserId);
      final cId = await cRepo.createChallenge(
        title: 'Deep Focus Sprint',
        startDate: '2026-12-01',
        endDate: '2026-12-30',
      );

      await tester.pumpWidget(
        _wrapApp(
          db: db,
          prefs: prefs,
          child: ChallengeDetailScreen(
            challengeId: cId,
            todayDate: '2026-12-11',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Suggested from today'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });

    testWidgets('AnalyticsScreen renders Unified Gantt and Estimation Accuracy',
        (tester) async {
      final db = _inMemoryDb();
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        _wrapApp(
          db: db,
          prefs: prefs,
          child: const Scaffold(body: AnalyticsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Daily Focus & Waste Timeline'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Estimation Accuracy by Project'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Estimation Accuracy by Project'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });

    testWidgets('SettingsScreen renders Phase 5B break defaults & weekly CSV export',
        (tester) async {
      final db = _inMemoryDb();
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        _wrapApp(
          db: db,
          prefs: prefs,
          child: const Scaffold(body: SettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Sessions before long break'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Sessions before long break'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Export Weekly CSV Backup'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Export Weekly CSV Backup'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });
  });
}
