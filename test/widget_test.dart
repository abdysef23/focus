import 'dart:math' as math;

import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:muhasabat_al_nafs/core/l10n/locale_provider.dart';
import 'package:muhasabat_al_nafs/core/utils/deterministic_uuid.dart';
import 'package:muhasabat_al_nafs/core/utils/logical_date.dart';
import 'package:muhasabat_al_nafs/core/utils/notes_helper.dart';
import 'package:muhasabat_al_nafs/core/utils/notes_merge_helper.dart';
import 'package:muhasabat_al_nafs/core/utils/utc_time.dart';
import 'package:muhasabat_al_nafs/data/local/database.dart';
import 'package:muhasabat_al_nafs/data/local/database_provider.dart';
import 'package:muhasabat_al_nafs/data/repositories/analytics_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/challenges_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/today_repository.dart';
import 'package:muhasabat_al_nafs/data/sync/sync_service.dart';
import 'package:muhasabat_al_nafs/main.dart';

class _InMemoryRemoteGateway implements RemoteSyncGateway {
  final Map<String, Map<String, Map<String, dynamic>>> tables = {};
  final List<int> pushBatchSizes = [];
  final List<int> pullPageSizes = [];
  int _serverTick = 0;

  DateTime _nextServerClock() {
    _serverTick++;
    return DateTime.utc(2026, 12, 11, 12, 0, 0)
        .add(Duration(milliseconds: _serverTick * 10));
  }

  int serverSchemaVersion = 2;

  @override
  Future<int?> fetchServerSchemaVersion() async => serverSchemaVersion;

  @override
  Future<List<Map<String, dynamic>>> pullDelta({
    required String table,
    required String columns,
    required String userId,
    required String? cursorIso,
    String? cursorId,
    required int limit,
  }) async {
    final store = tables[table] ?? const <String, Map<String, dynamic>>{};
    final cursor = cursorIso == null ? null : DateTime.parse(cursorIso).toUtc();

    final matching = store.values.where((row) {
      if (row['user_id'] != userId) return false;
      if (cursor == null) return true;
      final srv = DateTime.parse(row['server_updated_at'] as String).toUtc();
      if (srv.isAfter(cursor)) return true;
      if (srv.isAtSameMomentAs(cursor) && cursorId != null) {
        return (row['id'] as String).compareTo(cursorId) > 0;
      }
      return false;
    }).toList()
      ..sort((a, b) {
        final tsCmp = (a['server_updated_at'] as String)
            .compareTo(b['server_updated_at'] as String);
        if (tsCmp != 0) return tsCmp;
        return (a['id'] as String).compareTo(b['id'] as String);
      });

    final page = matching.take(limit).toList();
    if (page.isNotEmpty) {
      pullPageSizes.add(page.length);
    }
    return page.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  @override
  Future<void> upsertBatch({
    required String table,
    required List<Map<String, dynamic>> rows,
  }) async {
    pushBatchSizes.add(rows.length);
    final store = tables.putIfAbsent(table, () => {});
    for (final row in rows) {
      assert(!row.containsKey('is_synced'));
      final copy = Map<String, dynamic>.from(row);
      copy['server_updated_at'] = _nextServerClock().toIso8601String();
      store[copy['id'] as String] = copy;
    }
  }

  @override
  Future<void> deleteOldTombstones({
    required String table,
    required String userId,
    required String cutoffIso,
  }) async {
    final store = tables[table];
    if (store == null) return;
    final cutoff = DateTime.parse(cutoffIso).toUtc();
    store.removeWhere((_, row) {
      final deleted = row['deleted_at'] as String?;
      if (deleted == null || row['user_id'] != userId) return false;
      return DateTime.parse(deleted).toUtc().isBefore(cutoff);
    });
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Phase 1-4 UI: Onboarding, Localization, 8 Themes, Today, Challenges, Analytics',
      () {
    testWidgets(
        'Onboarding completes in 3 steps and navigates to Today screen',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());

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

      // Step 1 -> Continue offline
      expect(find.text('أهلاً بك في محاسبة النفس'), findsOneWidget);
      await tester.tap(find.text('المتابعة محلياً بدون حساب حالياً'));
      await tester.pumpAndSettle();

      // Step 2 -> Next
      expect(find.text('ضبط إيقاع يومك وأسبوعك'), findsOneWidget);
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();

      // Step 3 -> Finish
      expect(find.text('ابدأ بأول عادة وتحدٍّ (اختياري)'), findsOneWidget);
      await tester.tap(find.text('ابدأ الآن'));
      await tester.pumpAndSettle();

      expect(prefs.getBool('onboarding_completed'), isTrue);
      expect(find.text('مهام اليوم'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });

    testWidgets(
        'Defaults to Arabic RTL + Theme #1, toggles to English LTR immediately, and switches themes in Settings',
        (tester) async {
      SharedPreferences.setMockInitialValues({'onboarding_completed': true});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());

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

      expect(find.text('محاسبة النفس'), findsOneWidget);
      expect(find.text('مهام اليوم'), findsOneWidget);
      final rtlDir = Directionality.of(tester.element(find.text('مهام اليوم')));
      expect(rtlDir, TextDirection.rtl);

      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();

      expect(find.text("Today's Tasks"), findsOneWidget);
      final ltrDir =
          Directionality.of(tester.element(find.text("Today's Tasks")));
      expect(ltrDir, TextDirection.ltr);
      expect(prefs.getString('app_locale_code'), 'en');

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      final theme8 = find.text('8. Emerald & Gold');
      await tester.drag(find.byType(ListView).first, const Offset(0, -250));
      await tester.pumpAndSettle();
      await tester.tap(theme8);
      await tester.pumpAndSettle();

      expect(prefs.getInt('design_lab_direction_index'), 7);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });

    testWidgets('Can add a task on Today screen and navigate Challenges & Analytics',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'app_locale_code': 'en',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());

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

      await tester.tap(find.text('New Task'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Read Surah Al-Kahf',
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Read Surah Al-Kahf'), findsOneWidget);
      expect(find.text('Remaining'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);

      await tester.tap(find.text('Challenges'));
      await tester.pumpAndSettle();
      expect(find.text('No challenges yet'), findsOneWidget);

      await tester.tap(find.text('Analytics'));
      await tester.pumpAndSettle();
      expect(find.text('Cumulative Completion'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });
  });

  group('Stage 2-4 Domain, Sync & Acceptance Tests', () {
    late AppDatabase db;
    late TodayRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = TodayRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('Stores all timestamps strictly in UTC', () async {
      final localTime = DateTime(2026, 12, 11, 14, 30);
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: DeterministicUuid.v4(),
              userId: kDefaultLocalUserId,
              title: 'Test UTC task',
              date: '2026-12-11',
              completedAt: Value(localTime),
              createdAt: localTime,
              updatedAt: localTime,
            ),
          );

      final row = await db.select(db.tasks).getSingle();
      expect(row.createdAt.isUtc, isTrue);
      expect(row.updatedAt.isUtc, isTrue);
      expect(row.completedAt?.isUtc, isTrue);
      expect(row.createdAt, localTime.toUtc());
    });

    test('Rejects 2nd-level subtasks in both repository and DB trigger',
        () async {
      final parentId = await repo.addTask(
        date: '2026-12-11',
        title: 'Parent task',
      );
      final childId = await repo.addTask(
        date: '2026-12-11',
        title: 'Subtask 1',
        parentTaskId: parentId,
      );

      await expectLater(
        repo.addTask(
          date: '2026-12-11',
          title: 'Nested grandchild',
          parentTaskId: childId,
        ),
        throwsStateError,
      );

      final now = UtcTime.now();
      await expectLater(
        db.into(db.tasks).insert(
              TasksCompanion.insert(
                id: 'grandchild-direct',
                userId: kDefaultLocalUserId,
                title: 'Direct DB grandchild',
                date: '2026-12-11',
                parentTaskId: Value(childId),
                createdAt: now,
                updatedAt: now,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test(
        'Carryover copies ONLY incomplete subtasks, preserves previous day, and prevents duplicates',
        () async {
      final parentId = await repo.addTask(
        date: '2026-12-10',
        title: 'Study Chapter 4',
      );
      final sub1 = await repo.addTask(
        date: '2026-12-10',
        title: 'Read notes',
        parentTaskId: parentId,
      );
      final sub2 = await repo.addTask(
        date: '2026-12-10',
        title: 'Solve exercises',
        parentTaskId: parentId,
      );

      await repo.toggleTaskCompletion(taskId: sub1, isCompleted: true);

      final carriedCount = await repo.carryOverUnfinishedTasks(
        fromDate: '2026-12-10',
        toDate: '2026-12-11',
      );
      expect(carriedCount, 1);

      final day10Tasks = await repo.watchDayTasks('2026-12-10').first;
      expect(day10Tasks.single.completedLeafCount, 1);
      expect(day10Tasks.single.totalLeafCount, 2);

      final day11Tasks = await repo.watchDayTasks('2026-12-11').first;
      expect(day11Tasks.single.subtasks.length, 1);
      expect(day11Tasks.single.subtasks.single.carriedFromTaskId, sub2);

      final duplicateCount = await repo.carryOverUnfinishedTasks(
        fromDate: '2026-12-10',
        toDate: '2026-12-11',
      );
      expect(duplicateCount, 0);
    });

    test('Absence > 3 days prompts without auto-creating 10 days', () async {
      await repo.ensureDailyLog('2026-12-01');
      final init = await repo.checkAndInitializeDay('2026-12-12');
      expect(init.needsAbsencePrompt, isTrue);
      expect(init.missedDatesNeedingChoice.length, 10);

      final logsBefore = await db.select(db.dailyLogs).get();
      expect(logsBefore.length, 2);

      await repo.resolveAbsence(
        missedDates: init.missedDatesNeedingChoice,
        markAsOffDays: true,
      );
      final logsAfter = await db.select(db.dailyLogs).get();
      expect(logsAfter.where((l) => l.dayType == 'off').length, 10);
    });

    test(
        'Recurring template created today does not generate tasks for earlier dates',
        () async {
      await repo.createRecurringTemplate(
        title: 'Daily Adhkar',
        daysOfWeek: [1, 2, 3, 4, 5, 6, 7],
      );
      final yesterday = LogicalDate.computeLogicalDate(
        DateTime.now().subtract(const Duration(days: 1)),
        4,
      );
      await repo.generateRecurringTasksForDate(yesterday);
      expect(await repo.watchDayTasks(yesterday).first, isEmpty);
    });

    test('Changing day_cutoff_hour preserves existing dates', () async {
      await repo.addTask(date: '2026-12-10', title: 'Old task');
      await repo.updateSettings(dayCutoffHour: 6);
      final tasks = await db.select(db.tasks).get();
      expect(tasks.single.date, '2026-12-10');
    });

    test('Hashtag normalization preserves "ال" and removes tashkeel', () {
      const sample = 'تشتت في #تَليجرَام و #الْمذاكرة و #أحمد و #قراءة_سريعة';
      expect(
        NotesHelper.extractAndNormalizeTags(sample),
        ['تليجرام', 'المذاكره', 'احمد', 'قراءه_سريعه'],
      );
    });

    test(
        'Acceptance #1 & #2: Two offline devices sync single daily_log, single recurring task, and line-level merged notes without duplicates',
        () async {
      final remote = _InMemoryRemoteGateway();
      final dbA = AppDatabase(NativeDatabase.memory());
      final dbB = AppDatabase(NativeDatabase.memory());
      addTearDown(dbA.close);
      addTearDown(dbB.close);

      SharedPreferences.setMockInitialValues({});
      final prefsA = await SharedPreferences.getInstance();
      final prefsB = await SharedPreferences.getInstance();

      const uid = 'user-sync-1';
      final repoA = TodayRepository(dbA, userId: uid);
      final repoB = TodayRepository(dbB, userId: uid);

      final syncA = SyncEngine(db: dbA, prefs: prefsA, remote: remote);
      final syncB = SyncEngine(db: dbB, prefs: prefsB, remote: remote);

      // Shared recurring template synced earlier.
      final templateId = DeterministicUuid.v4();
      final now = UtcTime.now();
      for (final targetDb in [dbA, dbB]) {
        await targetDb.into(targetDb.recurringTasks).insert(
              RecurringTasksCompanion.insert(
                id: templateId,
                userId: uid,
                title: 'Morning Wird',
                daysOfWeek: const Value([1, 2, 3, 4, 5, 6, 7]),
                createdAt: now.subtract(const Duration(days: 2)),
                updatedAt: now.subtract(const Duration(days: 2)),
              ),
            );
      }

      // Both devices open 2026-12-11 offline and edit notes independently.
      await repoA.ensureDailyLog('2026-12-11');
      await repoA.generateRecurringTasksForDate('2026-12-11');
      await repoA.updateNotes(
        date: '2026-12-11',
        notesText: '1. بدأنا المذاكرة\n2. ملاحظة من الجهاز الأول #تليجرام',
      );

      await repoB.ensureDailyLog('2026-12-11');
      await repoB.generateRecurringTasksForDate('2026-12-11');
      await repoB.updateNotes(
        date: '2026-12-11',
        notesText: '1. بدأنا المذاكرة\n2. ملاحظة من الجهاز الثاني',
      );

      await syncA.synchronize(uid);
      await syncB.synchronize(uid);
      await syncA.synchronize(uid);

      final tasksA = await repoA.watchDayTasks('2026-12-11').first;
      final tasksB = await repoB.watchDayTasks('2026-12-11').first;
      expect(tasksA.length, 1);
      expect(tasksB.length, 1);

      final logA = await repoA.watchDailyLog('2026-12-11').first;
      final logB = await repoB.watchDailyLog('2026-12-11').first;
      expect(logA!.notesText, logB!.notesText);
      expect(
        RegExp('بدأنا المذاكرة').allMatches(logA.notesText).length,
        1,
      );
      expect(logA.notesText, contains('ملاحظة من الجهاز الأول'));
      expect(logA.notesText, contains('ملاحظة من الجهاز الثاني'));
      expect(logA.notesText, contains(NotesMergeHelper.conflictSeparator));
    });

    test(
        'Acceptance #8 & #9: Syncing 5000 rows uses bounded batches and server_updated_at cursor resists wrong device clock',
        () async {
      final remote = _InMemoryRemoteGateway();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      const uid = 'user-bulk';
      final engine = SyncEngine(db: db, prefs: prefs, remote: remote);

      // Simulate wrong device clock (year 2020) when inserting 5000 local tasks.
      final wrongClock = DateTime.utc(2020, 1, 1);
      await db.batch((b) {
        b.insertAll(db.tasks, [
          for (var i = 0; i < 5000; i++)
            TasksCompanion.insert(
              id: 'bulk-task-$i',
              userId: uid,
              title: 'Task $i',
              date: '2026-12-11',
              createdAt: wrongClock,
              updatedAt: wrongClock,
            ),
        ]);
      });

      await engine.synchronize(uid);

      // Push chunks must never exceed SyncEngine.pushBatchSize (150).
      expect(
        remote.pushBatchSizes.every((s) => s <= SyncEngine.pushBatchSize),
        isTrue,
      );
      expect(
        remote.pushBatchSizes.fold<int>(0, (a, b) => a + b),
        5000,
      );

      // Pull from a second device with a fresh DB must paginate in 500-row pages
      // and store server_updated_at (2026), NOT wrongClock (2020).
      final db2 = AppDatabase(NativeDatabase.memory());
      addTearDown(db2.close);
      SharedPreferences.setMockInitialValues({});
      final prefs2 = await SharedPreferences.getInstance();
      final engine2 = SyncEngine(db: db2, prefs: prefs2, remote: remote);

      await engine2.synchronize(uid);
      final pulledCount =
          (await db2.select(db2.tasks).get()).length;
      expect(pulledCount, 5000);
      expect(
        remote.pullPageSizes.every((s) => s <= SyncEngine.pullPageSize),
        isTrue,
      );
      final cursor = prefs2.getString('sync_cursor_${uid}_tasks');
      expect(cursor, isNotNull);
      expect(DateTime.parse(cursor!).year, 2026);
    });

    test(
        'Stage 4: Cumulative analytics, Off-Day exclusion, Peak Hour & Challenge streak work accurately',
        () async {
      final analyticsRepo = AnalyticsRepository(
        db,
        userId: kDefaultLocalUserId,
      );
      final challengesRepo = ChallengesRepository(
        db,
        userId: kDefaultLocalUserId,
      );

      // Day 1: 5/10 completed.
      for (var i = 0; i < 10; i++) {
        final id = await repo.addTask(date: '2026-12-09', title: 'D1-$i');
        if (i < 5) {
          await repo.toggleTaskCompletion(taskId: id, isCompleted: true);
        }
      }
      // Day 2: 10/10 completed.
      for (var i = 0; i < 10; i++) {
        final id = await repo.addTask(date: '2026-12-10', title: 'D2-$i');
        await repo.toggleTaskCompletion(taskId: id, isCompleted: true);
      }
      // Day 3 (Off Day): 0/5 completed — must be EXCLUDED from cumulative %.
      for (var i = 0; i < 5; i++) {
        await repo.addTask(date: '2026-12-11', title: 'D3-$i');
      }
      await repo.setDayType(date: '2026-12-11', dayType: 'off');

      // Log time waste to verify Peak Distraction Hour.
      await db.into(db.timeWasteEntries).insert(
            TimeWasteEntriesCompanion.insert(
              id: 'w-1',
              userId: kDefaultLocalUserId,
              date: '2026-12-10',
              reason: 'Telegram',
              minutes: 25,
              occurredAt: DateTime(2026, 12, 10, 22, 15).toUtc(),
              createdAt: UtcTime.now(),
              updatedAt: UtcTime.now(),
            ),
          );

      final summary = await analyticsRepo.loadPeriodAnalytics(
        startDate: '2026-12-09',
        endDate: '2026-12-11',
        todayDate: '2026-12-11',
      );
      expect(summary.completedTasks, 15);
      expect(summary.totalTasks, 20);
      expect(summary.cumulativePercent, 75);
      expect(summary.offDaysCount, 1);
      expect(summary.peakDistractionHour?.hour, 22);
      expect(summary.peakDistractionHour?.totalMinutes, 25);

      // Challenge streak: Day 1 (score 8 >= 7), Day 2 (score 9 >= 7), Day 3 (Off day) => streak = 2.
      final cId = await challengesRepo.createChallenge(
        title: 'Focus 4h',
        startDate: '2026-12-09',
        endDate: '2026-12-20',
        streakThreshold: 7,
      );
      await challengesRepo.logChallengeDay(
        challengeId: cId,
        date: '2026-12-09',
        score: 8,
      );
      await challengesRepo.logChallengeDay(
        challengeId: cId,
        date: '2026-12-10',
        score: 9,
      );

      final detail = await challengesRepo
          .watchChallengeDetail(challengeId: cId, todayDate: '2026-12-11')
          .first;
      expect(detail?.currentStreak, 2);
      expect(math.max(0, detail?.averageScore?.round() ?? 0), 9);
    });
  });
}
