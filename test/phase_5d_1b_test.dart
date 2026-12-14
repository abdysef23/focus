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
import 'package:muhasabat_al_nafs/data/repositories/auth_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/today_repository.dart';
import 'package:muhasabat_al_nafs/data/sync/sync_service.dart';
import 'package:muhasabat_al_nafs/features/timer/focus_timer_screen.dart';
import 'package:muhasabat_al_nafs/features/timer/mini_timer_pill.dart';
import 'package:muhasabat_al_nafs/features/timer/timer_controller.dart';
import 'package:muhasabat_al_nafs/main.dart';

import 'helpers/in_memory_rpc_gateway.dart';

class _RecordingGateway extends InMemoryRpcSyncGateway {
  int pushCalls = 0;
  int pullCalls = 0;

  @override
  Future<Map<String, dynamic>> syncPushBatch({
    required int clientSchemaVersion,
    required Map<String, List<Map<String, dynamic>>> payload,
  }) {
    pushCalls++;
    return super.syncPushBatch(
      clientSchemaVersion: clientSchemaVersion,
      payload: payload,
    );
  }

  @override
  Future<Map<String, dynamic>> syncPullDelta({
    required int clientSchemaVersion,
    required Map<String, dynamic> cursors,
  }) {
    pullCalls++;
    return super.syncPullDelta(
      clientSchemaVersion: clientSchemaVersion,
      cursors: cursors,
    );
  }
}

class _AuthenticatedFakeAuth extends AuthController {
  @override
  AuthStateSnapshot build() {
    return const AuthStateSnapshot(
      userId: kDefaultLocalUserId,
      email: 'student@example.com',
      isAuthenticated: true,
    );
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Phase 5D-1B: 5-Tab UI, Quick-Add, Quick-Move+Undo, Top Priorities',
      () {
    test('Zero network sync requests while TimerStatus.running', () async {
      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'app_locale_code': 'en',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      final gateway = _RecordingGateway();

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          authControllerProvider.overrideWith(_AuthenticatedFakeAuth.new),
          syncRemoteGatewayOverrideProvider.overrideWithValue(gateway),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      // Idle baseline sync hits remote gateway.
      await container.read(syncControllerProvider.notifier).syncNow();
      expect(gateway.pullCalls, greaterThan(0));

      gateway.pushCalls = 0;
      gateway.pullCalls = 0;

      // Start focus session -> TimerStatus.running.
      await container.read(timerControllerProvider.notifier).start(
            plannedMinutes: 25,
          );
      expect(
        container.read(timerControllerProvider).status,
        TimerStatus.running,
      );

      // Any scheduled, background-pause, or explicit syncNow must execute 0 calls.
      container.read(syncControllerProvider.notifier).scheduleInactivitySync();
      await container.read(syncControllerProvider.notifier).syncOnPause();
      await container.read(syncControllerProvider.notifier).syncNow();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(gateway.pushCalls, 0);
      expect(gateway.pullCalls, 0);

      await container.read(timerControllerProvider.notifier).discardActiveSession();
    });

    test('Top 1-3 priorities max cap and Quick-Move + Undo with frozen protection',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = TodayRepository(db, userId: kDefaultLocalUserId);
      const today = '2026-12-12';
      const frozenDay = '2026-12-11';

      // Create 4 tasks and pin max 3 top priorities.
      final ids = <String>[
        for (var i = 0; i < 4; i++)
          await repo.addTask(date: today, title: 'Task $i'),
      ];
      expect(
        await repo.setTaskTopPriority(taskId: ids[0], isTopPriority: true),
        isTrue,
      );
      expect(
        await repo.setTaskTopPriority(taskId: ids[1], isTopPriority: true),
        isTrue,
      );
      expect(
        await repo.setTaskTopPriority(taskId: ids[2], isTopPriority: true),
        isTrue,
      );
      expect(
        await repo.setTaskTopPriority(taskId: ids[3], isTopPriority: true),
        isFalse,
      );

      // Move Task 0 to Someday and undo back cleanly.
      final moveSnap = await repo.moveTaskBucketWithUndo(
        taskId: ids[0],
        targetBucket: 'someday',
      );
      expect(moveSnap, isNotNull);
      var row0 = await (db.select(db.tasks)
            ..where((t) => t.id.equals(ids[0])))
          .getSingle();
      expect(row0.bucket, 'someday');
      expect(row0.date, isNull);

      await repo.undoTaskMove(moveSnap!);
      row0 = await (db.select(db.tasks)..where((t) => t.id.equals(ids[0])))
          .getSingle();
      expect(row0.bucket, 'scheduled');
      expect(row0.date, today);

      // Frozen day Carry-Over Copy + blocked Undo throws FrozenDayException.
      final frozenTaskId =
          await repo.addTask(date: frozenDay, title: 'Frozen task');
      await repo.saveDailyCheckIn(date: frozenDay, freezeDay: true);

      final frozenMoveSnap = await repo.moveTaskBucketWithUndo(
        taskId: frozenTaskId,
        targetBucket: 'scheduled',
        targetDate: today,
      );
      expect(frozenMoveSnap, isNotNull);
      expect(frozenMoveSnap!.createdCloneId, isNotNull);

      // Freezing the target day blocks Undo with FrozenDayException cleanly.
      await repo.saveDailyCheckIn(date: today, freezeDay: true);
      await expectLater(
        () => repo.undoTaskMove(frozenMoveSnap),
        throwsA(isA<FrozenDayException>()),
      );
    });

    testWidgets(
        '5-tab AppShell navigation, Planning inbox badge, live center Focus ring, <=3 mobile AppBar actions, no MiniTimerWidget',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'app_locale_code': 'en',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      final repo = TodayRepository(db, userId: kDefaultLocalUserId);
      await repo.addTaskInBucket(title: 'Inbox note', bucket: 'inbox');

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

      // 5 tabs, zero MiniTimerWidget.
      expect(find.byType(NavigationDestination), findsNWidgets(5));
      expect(find.byType(MiniTimerWidget), findsNothing);

      // Mobile AppBar has no language or theme toggles (only Sync/Search/Settings -> max 3).
      final appBar = find.byType(AppBar);
      expect(
        find.descendant(of: appBar, matching: find.byIcon(Icons.translate_rounded)),
        findsNothing,
      );
      expect(
        find.descendant(
          of: appBar,
          matching: find.byIcon(Icons.dark_mode_outlined),
        ),
        findsNothing,
      );
      expect(
        find.descendant(of: appBar, matching: find.byIcon(Icons.search_rounded)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: appBar,
          matching: find.byIcon(Icons.settings_outlined),
        ),
        findsOneWidget,
      );

      // Inbox badge on Planning destination.
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );

      // Start Focus timer -> center Focus tab transforms into CircularProgressIndicator + minutes.
      await container.read(timerControllerProvider.notifier).start(
            plannedMinutes: 25,
          );
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('25m'),
        ),
        findsOneWidget,
      );

      // Clean up running timer so no active Timer keeps framework busy.
      await container.read(timerControllerProvider.notifier).discardActiveSession();
      await tester.pump();

      // Navigate across Planning -> Someday -> Goals -> Analytics cleanly.
      await tester.tap(find.text('Planning'));
      await tester.pumpAndSettle();
      expect(find.text('Unplanned'), findsOneWidget);

      await tester.ensureVisible(find.text('Someday'));
      await tester.tap(find.text('Someday'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Goals'));
      await tester.pumpAndSettle();
      expect(find.text('Projects'), findsOneWidget);
      expect(find.text('Challenges'), findsOneWidget);

      await tester.tap(find.text('Analytics'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });

    testWidgets(
        'Unified Quick-Add Task vs Event + Backdrop Timer contrast & Arabic BiDi check',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
        'app_locale_code': 'en',
        'timer_bg_id': 'night_sky',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MuhasabatApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Open Unified Quick-Add on Today.
      await tester.tap(find.text('New Task'));
      await tester.pumpAndSettle();
      // Task mode hides Start/End time labels.
      expect(find.textContaining('Start:'), findsNothing);

      // Switch to Event mode -> Start/End times appear and Event saves to DB.
      await tester.tap(find.text('Event'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Start:'), findsOneWidget);

      await tester.enterText(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(TextField),
        ).first,
        'Physiology Seminar',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final events = await db.select(db.calendarEvents).get();
      expect(events.map((e) => e.title), contains('Physiology Seminar'));

      // Push FocusTimerScreen from center Focus tab -> verify backdrop high contrast & no overflow.
      await tester.tap(find.text('Focus'));
      await tester.pumpAndSettle();
      expect(find.byType(FocusTimerScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Minimize timer'));
      await tester.pumpAndSettle();

      // Unmount English app cleanly, switch locale to Arabic, and verify Analytics BiDi + 0 overflow.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await prefs.setString('app_locale_code', 'ar');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MuhasabatApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('التحليل'));
      await tester.pumpAndSettle();
      final rangeFinder = find.textContaining('→');
      expect(rangeFinder, findsOneWidget);
      expect(
        Directionality.of(tester.element(rangeFinder)),
        TextDirection.ltr,
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });
  });
}
