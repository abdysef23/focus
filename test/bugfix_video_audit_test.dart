import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:muhasabat_al_nafs/core/l10n/locale_provider.dart';
import 'package:muhasabat_al_nafs/core/utils/logical_date.dart';
import 'package:muhasabat_al_nafs/data/local/database.dart';
import 'package:muhasabat_al_nafs/data/local/database_provider.dart';
import 'package:muhasabat_al_nafs/data/repositories/today_repository.dart';
import 'package:muhasabat_al_nafs/data/sync/sync_service.dart';
import 'package:muhasabat_al_nafs/features/timer/focus_timer_screen.dart';
import 'package:muhasabat_al_nafs/features/timer/timer_controller.dart';
import 'package:muhasabat_al_nafs/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('User-reported bugfix audit', () {
    test(
        'moveTaskBucketWithUndo removes task from open Today and deduplicates any pre-existing uncompleted carried clone on targetDate',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = TodayRepository(db);

      const today = '2026-12-12';
      const tomorrow = '2026-12-13';
      await repo.ensureDailyLog(today);
      await repo.ensureDailyLog(tomorrow);

      final taskId = await repo.addTask(date: today, title: 'Review Anatomy');
      // Simulate a previously created carry-over clone on tomorrow.
      final cloned = await repo.carryOverSingleTask(
        taskId: taskId,
        toDate: tomorrow,
      );
      expect(cloned, isTrue);

      // Moving the original task from open Today to Tomorrow must remove it
      // from Today AND soft-delete the redundant uncompleted clone so Tomorrow has 1.
      final snap = await repo.moveTaskBucketWithUndo(
        taskId: taskId,
        targetBucket: 'scheduled',
        targetDate: tomorrow,
      );
      expect(snap, isNotNull);

      final todayTasks = await repo.watchDayTasks(today).first;
      final tomorrowTasks = await repo.watchDayTasks(tomorrow).first;
      expect(todayTasks, isEmpty);
      expect(tomorrowTasks.length, 1);
      expect(tomorrowTasks.single.task.id, taskId);
    });

    test(
        'TimerController.startOrSwitchTask blocks switching to another task while active and preserves elapsed progress',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      var now = DateTime.utc(2026, 12, 12, 10, 0, 0);
      final ctrl = container.read(timerControllerProvider.notifier);
      ctrl.overrideClockForTesting(() => now);

      final started = await ctrl.startOrSwitchTask(
        taskId: 'task-a',
        taskTitle: 'Task A',
        projectId: null,
        customPomodoroMin: 25,
      );
      expect(started, isTrue);

      // Advance 10 minutes into Task A.
      now = now.add(const Duration(minutes: 10));
      ctrl.syncClockOnResume();
      expect(container.read(timerControllerProvider).elapsedSeconds, 600);

      // Attempting to switch to Task B while active must be rejected.
      final switched = await ctrl.startOrSwitchTask(
        taskId: 'task-b',
        taskTitle: 'Task B',
        projectId: null,
        customPomodoroMin: 25,
      );
      expect(switched, isFalse);

      final state = container.read(timerControllerProvider);
      expect(state.taskId, 'task-a');
      expect(state.elapsedSeconds, 600);
      expect(state.plannedMinutes, 25);

      // Same task returns true so UI can reopen the active timer screen.
      final reopenSame = await ctrl.startOrSwitchTask(
        taskId: 'task-a',
        taskTitle: 'Task A',
        projectId: null,
      );
      expect(reopenSame, isTrue);

      await ctrl.discardActiveSession();
    });

    test(
        'SyncController.clearLocalData wipes local Drift rows and sync cursors',
        () async {
      SharedPreferences.setMockInitialValues({
        'sync_rpc_cursor_${kDefaultLocalUserId}_tasks': '{"ts":"2026-12-12T00:00:00Z"}',
        'sync_last_at_$kDefaultLocalUserId': '2026-12-12T00:00:00Z',
        'sync_quarantine_$kDefaultLocalUserId': '[]',
        'app_locale_code': 'ar',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final repo = TodayRepository(db);
      await repo.addTask(date: '2026-12-12', title: 'Old Test Task');

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      await container.read(syncControllerProvider.notifier).clearLocalData();

      expect(await db.select(db.tasks).get(), isEmpty);
      expect(
        prefs.getString('sync_rpc_cursor_${kDefaultLocalUserId}_tasks'),
        isNull,
      );
      expect(prefs.getString('sync_last_at_$kDefaultLocalUserId'), isNull);
      expect(prefs.getString('sync_quarantine_$kDefaultLocalUserId'), isNull);
      // App preferences like locale are preserved.
      expect(prefs.getString('app_locale_code'), 'ar');
    });

    testWidgets(
        'UI: Carry-to-tomorrow on Today removes task immediately, and active timer disables task switching in FocusTimerScreen & TodayScreen',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'app_locale_code': 'en',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());

      final todayDate = LogicalDate.computeLogicalDate(DateTime.now(), 4);
      final tomorrowDate = LogicalDate.addDays(todayDate, 1);
      final repo = TodayRepository(db);
      final task1 = await repo.addTask(date: todayDate, title: 'Focus Alpha');
      await repo.addTask(date: todayDate, title: 'Focus Beta');

      late ProviderContainer container;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              container = ProviderScope.containerOf(context);
              return const MuhasabatApp();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1) Open popup menu on 'Focus Beta' and tap 'Carry to tomorrow' -> must disappear from Today & appear once on Tomorrow.
      await tester.drag(
        find.byType(CustomScrollView),
        const Offset(0, -240),
      );
      await tester.pumpAndSettle();
      final betaMenu = find.byType(PopupMenuButton<String>).last;
      await tester.ensureVisible(betaMenu);
      await tester.tap(betaMenu);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Carry to tomorrow'));
      await tester.pumpAndSettle();

      expect(find.text('Focus Beta'), findsNothing);
      final tomorrowTasks = await repo.watchDayTasks(tomorrowDate).first;
      expect(tomorrowTasks.map((t) => t.task.title).toList(), ['Focus Beta']);

      // 2) Start Focus on 'Focus Alpha', open FocusTimerScreen, and verify Task Selector Pill is disabled with lock icon.
      await container.read(timerControllerProvider.notifier).start(
            taskId: task1,
            taskTitle: 'Focus Alpha',
            plannedMinutes: 25,
          );
      await tester.pump();

      await tester.tap(find.text('Focus'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(FocusTimerScreen), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);

      // Tapping the disabled pill must NOT open the task picker sheet.
      await tester.tap(find.text('Focus Alpha'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Inbox'), findsNothing);

      // Minimize timer, discard session, then test Custom Duration sheet disposal!
      await tester.tap(find.byTooltip('Minimize timer'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await container
          .read(timerControllerProvider.notifier)
          .discardActiveSession();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Focus'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Custom duration'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });
  });
}
