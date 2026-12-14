import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:muhasabat_al_nafs/core/l10n/locale_provider.dart';
import 'package:muhasabat_al_nafs/data/local/database.dart';
import 'package:muhasabat_al_nafs/data/local/database_provider.dart';
import 'package:muhasabat_al_nafs/data/repositories/today_repository.dart';
import 'package:muhasabat_al_nafs/features/today/today_providers.dart';
import 'package:muhasabat_al_nafs/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Phase 5D-2: Evening Closure 4-Step Wizard & Friday Weekly Review',
      () {
    test(
        'closeDayWithCarryover freezes daily_stats snapshot BEFORE carry-over so historical % stays unchanged',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = TodayRepository(db, userId: kDefaultLocalUserId);
      const today = '2026-12-11';
      const tomorrow = '2026-12-12';

      final doneId = await repo.addTask(date: today, title: 'Finished Task');
      await repo.toggleTaskCompletion(taskId: doneId, isCompleted: true);
      final procId = await repo.addTask(date: today, title: 'Chronic Task');
      await (db.update(db.tasks)..where((t) => t.id.equals(procId))).write(
        const TasksCompanion(deferCount: Value(3)),
      );

      await repo.closeDayWithCarryover(
        todayDate: today,
        tomorrowDate: tomorrow,
        productivityScore: 8,
        antiWasteScore: 9,
        highlight: 'Finished physiology',
        carryOverToTomorrow: true,
      );

      final frozenLog = await (db.select(db.dailyLogs)
            ..where((t) => t.date.equals(today)))
          .getSingle();
      expect(frozenLog.closedAt, isNotNull);

      final stat = await (db.select(db.dailyStats)
            ..where((t) => t.date.equals(today)))
          .getSingle();
      expect(stat.totalTasks, 2);
      expect(stat.completedTasks, 1);
      expect((stat.completedTasks * 100 / stat.totalTasks).round(), 50);

      final tomorrowTasks = await (db.select(db.tasks)
            ..where((t) => t.date.equals(tomorrow)))
          .get();
      expect(tomorrowTasks.length, 1);
      expect(tomorrowTasks.first.title, 'Chronic Task');
      expect(tomorrowTasks.first.deferCount, 4);
      expect(tomorrowTasks.first.carriedFromTaskId, procId);

      // Re-reading frozen today tasks shows original unfinished task preserved.
      final todayTasks = await (db.select(db.tasks)
            ..where((t) => t.date.equals(today)))
          .get();
      expect(todayTasks.length, 2);
    });

    test(
        'splitTaskIntoSubtasks breaks chronic task into subtasks and WeeklyReview persists cleanly',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = TodayRepository(db, userId: kDefaultLocalUserId);
      const today = '2026-12-11';

      final parentId = await repo.addTask(date: today, title: 'Huge Report');
      await repo.splitTaskIntoSubtasks(
        parentTaskId: parentId,
        subtaskTitles: ['Outline sections', 'Draft abstract'],
      );

      final children = await (db.select(db.tasks)
            ..where((t) => t.parentTaskId.equals(parentId)))
          .get();
      expect(children.map((c) => c.title).toList(), [
        'Outline sections',
        'Draft abstract',
      ]);

      await repo.saveWeeklyReview(
        weekStartDate: '2026-12-05',
        nextWeekAdjustment: 'Block mornings for hard topics',
      );
      final savedReview = await repo.watchWeeklyReview('2026-12-05').first;
      expect(savedReview, isNotNull);
      expect(
        savedReview!.nextWeekAdjustment,
        'Block mornings for hard topics',
      );
    });

    testWidgets(
        'Friday Weekly Review banner renders and 4-step Evening Closure Wizard handles deferCount >= 3 + locks stats',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'app_locale_code': 'en',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      final repo = TodayRepository(db, userId: kDefaultLocalUserId);

      // 2026-12-11 is a Friday (isoWeekday = 5 == default weeklyReviewDay).
      const friday = '2026-12-11';
      final doneId = await repo.addTask(date: friday, title: 'Morning Adhkar');
      await repo.toggleTaskCompletion(taskId: doneId, isCompleted: true);
      final procId = await repo.addTask(date: friday, title: 'Heavy Lab Prep');
      await (db.update(db.tasks)..where((t) => t.id.equals(procId))).write(
        const TasksCompanion(deferCount: Value(3)),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            sharedPreferencesProvider.overrideWithValue(prefs),
            logicalTodayProvider.overrideWith((_) async => friday),
          ],
          child: const MuhasabatApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Weekly Review action chip appears automatically on Friday.
      final weeklyBtn = find.text('Weekly Review');
      await tester.scrollUntilVisible(
        weeklyBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(weeklyBtn, findsWidgets);

      // Scroll to Close Day and launch 4-step Evening Closure Wizard.
      final closeBtn = find.text('Close Day');
      await tester.scrollUntilVisible(
        closeBtn,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(closeBtn);
      await tester.pumpAndSettle();
      await tester.tap(closeBtn);
      await tester.pumpAndSettle();

      // Step 1 shows Procrastination Badge + Split / Someday / Delete options.
      expect(find.text('Step 1 of 4'), findsOneWidget);
      expect(find.text('Deferred 3x'), findsOneWidget);
      expect(find.text('Split'), findsOneWidget);
      expect(find.text('Someday'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 4'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 3 of 4'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 4 of 4'), findsOneWidget);
      expect(
        find.textContaining("Today's record: 1/2 completed."),
        findsOneWidget,
      );

      await tester.tap(find.text('Save & Close Day'));
      await tester.pumpAndSettle();

      final fridayLog = await (db.select(db.dailyLogs)
            ..where((t) => t.date.equals(friday)))
          .getSingle();
      expect(fridayLog.closedAt, isNotNull);

      final stat = await (db.select(db.dailyStats)
            ..where((t) => t.date.equals(friday)))
          .getSingle();
      expect(stat.totalTasks, 2);
      expect(stat.completedTasks, 1);
      expect((stat.completedTasks * 100 / stat.totalTasks).round(), 50);

      final saturdayTasks = await (db.select(db.tasks)
            ..where((t) => t.date.equals('2026-12-12')))
          .get();
      expect(saturdayTasks.map((t) => t.title), contains('Heavy Lab Prep'));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });
  });
}
