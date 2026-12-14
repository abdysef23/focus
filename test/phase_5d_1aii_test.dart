import 'package:audio_session/audio_session.dart' as audio_session;
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:muhasabat_al_nafs/core/audio/audio_service.dart';
import 'package:muhasabat_al_nafs/core/l10n/locale_provider.dart';
import 'package:muhasabat_al_nafs/core/utils/utc_time.dart';
import 'package:muhasabat_al_nafs/core/utils/waste_reason_helper.dart';
import 'package:muhasabat_al_nafs/data/local/database.dart';
import 'package:muhasabat_al_nafs/data/local/database_provider.dart';
import 'package:muhasabat_al_nafs/data/repositories/analytics_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/pomodoro_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/today_repository.dart';
import 'package:muhasabat_al_nafs/features/timer/timer_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('5D-1A-ii — Bucket Edge Cases, Queries, Timer & Audio Fixes', () {
    test(
        'Completing or starting Pomodoro on unscheduled task auto-promotes to today',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final todayRepo = TodayRepository(db);
      final now = UtcTime.now();

      // 1) Inbox parent + subtask promoted cleanly on toggleTaskCompletion.
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'inbox-parent',
              userId: kDefaultLocalUserId,
              title: 'Inbox Parent',
              bucket: const Value('inbox'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'inbox-sub',
              userId: kDefaultLocalUserId,
              title: 'Inbox Sub',
              bucket: const Value('inbox'),
              parentTaskId: const Value('inbox-parent'),
              createdAt: now,
              updatedAt: now,
            ),
          );

      await todayRepo.toggleTaskCompletion(
        taskId: 'inbox-sub',
        isCompleted: true,
        logicalTodayDate: '2026-12-11',
      );

      final promotedParent = await todayRepo.getTaskById('inbox-parent');
      final promotedSub = await todayRepo.getTaskById('inbox-sub');
      expect(promotedParent!.bucket, 'scheduled');
      expect(promotedParent.date, '2026-12-11');
      expect(promotedSub!.bucket, 'scheduled');
      expect(promotedSub.date, '2026-12-11');
      expect(promotedSub.isCompleted, isTrue);

      final stat = await (db.select(db.dailyStats)
            ..where((s) => s.date.equals('2026-12-11')))
          .getSingle();
      expect(stat.completedTasks, 1);
      expect(stat.totalTasks, 1);

      // 2) Starting Pomodoro on a someday task promotes it to logicalToday.
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'someday-1',
              userId: kDefaultLocalUserId,
              title: 'Someday Task',
              bucket: const Value('someday'),
              createdAt: now,
              updatedAt: now,
            ),
          );

      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          audioServiceProvider.overrideWithValue(NoopAudioService()),
        ],
      );
      addTearDown(container.dispose);

      final timerCtrl = container.read(timerControllerProvider.notifier);
      timerCtrl.overrideClockForTesting(() => DateTime.utc(2026, 12, 11, 14, 0));
      await timerCtrl.ready;

      final expectedToday = await todayRepo.computeLogicalToday(
        DateTime.utc(2026, 12, 11, 14, 0).toLocal(),
      );
      await timerCtrl.start(taskId: 'someday-1', taskTitle: 'Someday Task');

      final promotedSomeday = await todayRepo.getTaskById('someday-1');
      expect(promotedSomeday!.bucket, 'scheduled');
      expect(promotedSomeday.date, expectedToday);
    });

    test(
        'Moving parent across all 4 buckets inherits subtasks & applies exact defer_count rules',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final todayRepo = TodayRepository(db);
      final now = UtcTime.now();

      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'tree-p',
              userId: kDefaultLocalUserId,
              title: 'Parent',
              bucket: const Value('inbox'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'tree-c',
              userId: kDefaultLocalUserId,
              title: 'Child',
              bucket: const Value('inbox'),
              parentTaskId: const Value('tree-p'),
              createdAt: now,
              updatedAt: now,
            ),
          );

      // inbox -> this_week: defer_count stays 0.
      await todayRepo.moveTaskBucket(
        taskId: 'tree-p',
        targetBucket: 'this_week',
        targetPlannedWeekStart: '2026-12-07',
      );
      var p = (await todayRepo.getTaskById('tree-p'))!;
      var c = (await todayRepo.getTaskById('tree-c'))!;
      expect(p.bucket, 'this_week');
      expect(p.plannedWeekStart, '2026-12-07');
      expect(p.deferCount, 0);
      expect(c.bucket, 'this_week');
      expect(c.plannedWeekStart, '2026-12-07');

      // this_week -> scheduled: scheduling does NOT increment defer_count.
      await todayRepo.moveTaskBucket(
        taskId: 'tree-p',
        targetBucket: 'scheduled',
        targetDate: '2026-12-10',
      );
      await (db.update(db.tasks)..where((t) => t.id.equals('tree-p')))
          .write(const TasksCompanion(isTopPriority: Value(true)));

      p = (await todayRepo.getTaskById('tree-p'))!;
      expect(p.deferCount, 0);
      expect(p.isTopPriority, isTrue);

      // scheduled -> earlier scheduled date: defer_count stays 0, isTopPriority cleared.
      await todayRepo.moveTaskBucket(
        taskId: 'tree-p',
        targetBucket: 'scheduled',
        targetDate: '2026-12-09',
      );
      p = (await todayRepo.getTaskById('tree-p'))!;
      expect(p.deferCount, 0);
      expect(p.isTopPriority, isFalse);

      // scheduled -> later scheduled date: defer_count -> 1.
      await todayRepo.moveTaskBucket(
        taskId: 'tree-p',
        targetBucket: 'scheduled',
        targetDate: '2026-12-11',
      );
      p = (await todayRepo.getTaskById('tree-p'))!;
      c = (await todayRepo.getTaskById('tree-c'))!;
      expect(p.deferCount, 1);
      expect(c.bucket, 'scheduled');
      expect(c.date, '2026-12-11');

      // scheduled -> this_week: defer_count -> 2.
      await todayRepo.moveTaskBucket(
        taskId: 'tree-p',
        targetBucket: 'this_week',
        targetPlannedWeekStart: '2026-12-07',
      );
      p = (await todayRepo.getTaskById('tree-p'))!;
      c = (await todayRepo.getTaskById('tree-c'))!;
      expect(p.bucket, 'this_week');
      expect(p.deferCount, 2);
      expect(c.bucket, 'this_week');
      expect(c.date, isNull);

      // Move to someday & check inheritance.
      await todayRepo.moveTaskBucket(
        taskId: 'tree-p',
        targetBucket: 'someday',
      );
      p = (await todayRepo.getTaskById('tree-p'))!;
      c = (await todayRepo.getTaskById('tree-c'))!;
      expect(p.bucket, 'someday');
      expect(p.date, isNull);
      expect(p.plannedWeekStart, isNull);
      expect(c.bucket, 'someday');
    });

    test(
        'Frozen day move creates Carry-Over Copy with defer_count + 1 and moveOldOverdueToInbox preserves frozen day & subtasks',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final todayRepo = TodayRepository(db);

      final frozenP = await todayRepo.addTask(
        date: '2026-12-01',
        title: 'Frozen Parent',
      );
      final doneSub = await todayRepo.addTask(
        date: '2026-12-01',
        title: 'Done Sub',
        parentTaskId: frozenP,
      );
      final todoSub = await todayRepo.addTask(
        date: '2026-12-01',
        title: 'Todo Sub',
        parentTaskId: frozenP,
      );
      await todayRepo.toggleTaskCompletion(taskId: doneSub, isCompleted: true);

      // Freeze 2026-12-01
      await todayRepo.saveDailyCheckIn(
        date: '2026-12-01',
        productivityScore: 7,
        antiWasteScore: 7,
        freezeDay: true,
      );

      // Moving frozen task to this_week creates Carry-Over Copy WITHOUT touching frozen day!
      await todayRepo.moveTaskBucket(
        taskId: frozenP,
        targetBucket: 'this_week',
        targetPlannedWeekStart: '2026-12-07',
      );

      final originalP = await todayRepo.getTaskById(frozenP);
      expect(originalP!.bucket, 'scheduled');
      expect(originalP.date, '2026-12-01');
      expect(originalP.deferCount, 0);
      expect((await todayRepo.getTaskById(todoSub))!.date, '2026-12-01');

      final weekCopies = await (db.select(db.tasks)
            ..where((t) =>
                t.bucket.equals('this_week') &
                t.plannedWeekStart.equals('2026-12-07')))
          .get();
      expect(weekCopies.map((t) => t.title).toSet(), {'Frozen Parent', 'Todo Sub'});
      final copiedParent =
          weekCopies.firstWhere((t) => t.parentTaskId == null);
      expect(copiedParent.carriedFromTaskId, frozenP);
      expect(copiedParent.deferCount, 1);

      // Now seed a separate uncarried frozen old parent+subtask & an open old task tree!
      final now = UtcTime.now();
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'frozen-uncarried-p',
              userId: kDefaultLocalUserId,
              title: 'Frozen Old Uncarried',
              date: const Value('2026-12-01'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'frozen-uncarried-sub',
              userId: kDefaultLocalUserId,
              title: 'Frozen Old Uncarried Sub',
              date: const Value('2026-12-01'),
              parentTaskId: const Value('frozen-uncarried-p'),
              createdAt: now,
              updatedAt: now,
            ),
          );

      final openOldP = await todayRepo.addTask(
        date: '2026-12-02',
        title: 'Open Old Parent',
      );
      final openOldSub = await todayRepo.addTask(
        date: '2026-12-02',
        title: 'Open Old Sub',
        parentTaskId: openOldP,
      );

      final moved =
          await todayRepo.moveOldOverdueToInbox('2026-12-11', olderThanDays: 7);
      expect(moved, 2); // frozen-uncarried-p copied to inbox, openOldP moved to inbox

      // Frozen day must still be intact.
      expect(
        (await todayRepo.getTaskById('frozen-uncarried-p'))!.date,
        '2026-12-01',
      );
      expect(
        (await todayRepo.getTaskById('frozen-uncarried-sub'))!.date,
        '2026-12-01',
      );
      final copiedFrozenToInbox = await (db.select(db.tasks)
            ..where((t) =>
                t.bucket.equals('inbox') &
                t.carriedFromTaskId.equals('frozen-uncarried-p')))
          .getSingle();
      expect(copiedFrozenToInbox.deferCount, 1);

      // Open day task tree moved to inbox WITHOUT losing subtasks!
      final movedOpenP = await todayRepo.getTaskById(openOldP);
      final movedOpenSub = await todayRepo.getTaskById(openOldSub);
      expect(movedOpenP!.bucket, 'inbox');
      expect(movedOpenSub!.bucket, 'inbox');
      expect(movedOpenSub.parentTaskId, openOldP);

      // Re-running moveOldOverdueToInbox is idempotent (no duplicate copy for frozen day).
      final movedAgain =
          await todayRepo.moveOldOverdueToInbox('2026-12-11', olderThanDays: 7);
      expect(movedAgain, 0);
    });

    test(
        'watchPreviousWeekLeftovers, unified watchOverdueCount/List, watchProjectTasks limit, WasteReasonHelper & SQL estimation',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final todayRepo = TodayRepository(db);
      final analyticsRepo =
          AnalyticsRepository(db, userId: kDefaultLocalUserId);
      final now = UtcTime.now();

      // 1) Previous week leftovers: week < 2026-12-07 returned, current week excluded.
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'w-old',
              userId: kDefaultLocalUserId,
              title: 'Last Week Leftover',
              bucket: const Value('this_week'),
              plannedWeekStart: const Value('2026-11-30'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'w-curr',
              userId: kDefaultLocalUserId,
              title: 'Current Week Task',
              bucket: const Value('this_week'),
              plannedWeekStart: const Value('2026-12-07'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      final leftovers =
          await todayRepo.watchPreviousWeekLeftovers('2026-12-07').first;
      expect(leftovers.map((w) => w.task.id), ['w-old']);

      // 2) Overdue list & count match strictly across buckets.
      final overdueA = await todayRepo.addTask(
        date: '2026-12-08',
        title: 'Overdue A',
      );
      final overdueB = await todayRepo.addTask(
        date: '2026-12-09',
        title: 'Overdue B',
      );
      expect(await todayRepo.watchOverdueCount('2026-12-11').first, 2);
      expect(
        (await todayRepo.watchOverdueTasks('2026-12-11').first)
            .map((e) => e.task.id),
        unorderedEquals([overdueA, overdueB]),
      );

      // Carry overdueA via frozen day move to this_week -> BOTH list & count drop to 1!
      await todayRepo.saveDailyCheckIn(
        date: '2026-12-08',
        freezeDay: true,
      );
      await todayRepo.moveTaskBucket(
        taskId: overdueA,
        targetBucket: 'this_week',
        targetPlannedWeekStart: '2026-12-07',
      );
      expect(await todayRepo.watchOverdueCount('2026-12-11').first, 1);
      expect(
        (await todayRepo.watchOverdueTasks('2026-12-11').first)
            .map((e) => e.task.id),
        [overdueB],
      );

      // 3) watchProjectTasks respects limit without dropping subtasks of returned parents.
      await db.into(db.projects).insert(
            ProjectsCompanion.insert(
              id: 'proj-1',
              userId: kDefaultLocalUserId,
              name: 'Proj 1',
              createdAt: now,
              updatedAt: now,
            ),
          );
      for (var i = 0; i < 3; i++) {
        final pid = await todayRepo.addTask(
          date: '2026-12-11',
          title: 'Proj Task $i',
          projectId: 'proj-1',
          estimatedMinutes: 30,
        );
        await todayRepo.addTask(
          date: '2026-12-11',
          title: 'Proj Sub $i',
          parentTaskId: pid,
          projectId: 'proj-1',
          estimatedMinutes: 20,
        );
      }
      final paged = await todayRepo.watchProjectTasks('proj-1', limit: 2).first;
      expect(paged, hasLength(2));
      expect(paged.every((item) => item.subtasks.length == 1), isTrue);

      // 4) WasteReasonHelper.normalizeKey collapses aliases in AnalyticsRepository
      // and estimation accuracy ignores non-scheduled tasks & parent double counts.
      await todayRepo.addTimeWaste(
        date: '2026-12-11',
        reason: 'Telegram',
        minutes: 10,
      );
      await todayRepo.addTimeWaste(
        date: '2026-12-11',
        reason: 'تيليجرام',
        minutes: 15,
      );
      expect(WasteReasonHelper.normalizeKey('تيليجرام'), 'telegram');

      // Add focus session for proj-1 so estimationAccuracy calculates for proj-1.
      await PomodoroRepository(db, todayRepository: todayRepo).saveFocusSession(
        logicalDate: '2026-12-11',
        startedAtUtc: DateTime.utc(2026, 12, 11, 9, 0),
        endedAtUtc: DateTime.utc(2026, 12, 11, 10, 0),
        mode: 'countdown',
        plannedDurationSec: 3600,
        actualDurationSec: 3600,
        completed: true,
        wasInterrupted: false,
        isManual: false,
        projectId: 'proj-1',
      );
      final period = await analyticsRepo.loadPeriodAnalytics(
        startDate: '2026-12-11',
        endDate: '2026-12-11',
        todayDate: '2026-12-11',
      );
      expect(period.topWasteReasons, hasLength(1));
      expect(period.topWasteReasons.single.reason, 'telegram');
      expect(period.topWasteReasons.single.totalMinutes, 25);
      // 3 leaf subtasks x 20m = 60m estimated (parents 3x30m excluded!).
      expect(period.estimationAccuracy.single.estimatedMinutes, 60);
    });

    test(
        'Timer saves/restores phase, passes correct kind in switchTask/recovery, caps stopwatch & handles paused endedAt',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final todayRepo = TodayRepository(db);
      final pomRepo = PomodoroRepository(db, todayRepository: todayRepo);
      final prefs = await SharedPreferences.getInstance();

      // A) Recover shortBreak phase cleanly and verify switchTask & recovery preserve 'break'.
      final t0 = DateTime.utc(2026, 12, 11, 10, 0, 0);
      await pomRepo.upsertActiveTimer(
        sessionId: 'break-crash-1',
        logicalDate: '2026-12-11',
        mode: 'countdown',
        phase: 'shortBreak',
        plannedDurationSec: 300,
        startedAtUtc: t0,
        pausedAtUtc: t0.add(const Duration(minutes: 2)),
        accumulatedPausedSec: 60,
      );

      final containerA = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          audioServiceProvider.overrideWithValue(NoopAudioService()),
        ],
      );
      addTearDown(containerA.dispose);
      final ctrlA = containerA.read(timerControllerProvider.notifier);
      ctrlA.overrideClockForTesting(() => t0.add(const Duration(minutes: 4)));
      await ctrlA.ready;

      final recBreak = containerA.read(timerControllerProvider);
      expect(recBreak.status, TimerStatus.needsRecovery);
      expect(recBreak.phase, TimerSessionPhase.shortBreak);
      // elapsed = (10:02 - 10:00) - 60s = 60s
      expect(recBreak.elapsedSeconds, 60);

      await ctrlA.saveRecoveredSession();
      final savedBreak = await (db.select(db.pomodoroSessions)
            ..where((s) => s.id.equals('break-crash-1')))
          .getSingle();
      expect(savedBreak.kind, 'break');
      expect(savedBreak.endedAt!.toUtc(), t0.add(const Duration(minutes: 2)));
      expect(savedBreak.actualDurationSec, 60);

      // Now run active shortBreak & switchTask -> saved segment MUST have kind='break'!
      await ctrlA.startBreak(isLong: false, minutes: 5);
      ctrlA.overrideClockForTesting(
        () => t0.add(const Duration(minutes: 4, seconds: 90)),
      );
      await ctrlA.switchTask(
        newTaskId: null,
        newTaskTitle: 'Break Next',
        newProjectId: null,
      );
      final allBreaks = await (db.select(db.pomodoroSessions)
            ..where((s) => s.kind.equals('break')))
          .get();
      expect(allBreaks, hasLength(2));
      expect(containerA.read(timerControllerProvider).phase,
          TimerSessionPhase.shortBreak);
      await ctrlA.discardActiveSession();

      // B) Stopwatch crash recovery caps duration at 4 hours (240m) and marks wasInterrupted=true.
      await db.delete(db.pomodoroSessions).go();
      final swStart = DateTime.utc(2026, 12, 11, 2, 0, 0);
      await pomRepo.upsertActiveTimer(
        sessionId: 'sw-crash-1',
        logicalDate: '2026-12-11',
        mode: 'stopwatch',
        phase: 'focus',
        plannedDurationSec: 0,
        startedAtUtc: swStart,
        accumulatedPausedSec: 0,
      );

      final containerB = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          audioServiceProvider.overrideWithValue(NoopAudioService()),
        ],
      );
      addTearDown(containerB.dispose);
      final ctrlB = containerB.read(timerControllerProvider.notifier);
      ctrlB.overrideClockForTesting(
          () => swStart.add(const Duration(hours: 10)));
      await ctrlB.ready;

      final recSw = containerB.read(timerControllerProvider);
      expect(recSw.status, TimerStatus.needsRecovery);
      expect(recSw.elapsedSeconds, TimerController.maxStopwatchRecoverySec);
      expect(recSw.recoveredElapsedMinutes, 240);

      await ctrlB.saveRecoveredSession();
      final savedSw = await (db.select(db.pomodoroSessions)
            ..where((s) => s.id.equals('sw-crash-1')))
          .getSingle();
      expect(savedSw.actualDurationSec, TimerController.maxStopwatchRecoverySec);
      expect(savedSw.wasInterrupted, isTrue);
    });

    test(
        'WhiteNoise stops when Timer pauses/finishes/discards & AppAudioService restores volume after ducking',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();
      final noopAudio = NoopAudioService();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          audioServiceProvider.overrideWithValue(noopAudio),
        ],
      );
      addTearDown(container.dispose);

      final noiseCtrl = container.read(whiteNoiseControllerProvider.notifier);
      await noiseCtrl.selectTrack(WhiteNoiseTrack.rain);
      expect(container.read(whiteNoiseControllerProvider).isPlaying, isTrue);

      final timerCtrl = container.read(timerControllerProvider.notifier);
      await timerCtrl.ready;
      await timerCtrl.start(plannedMinutes: 25);
      await timerCtrl.pause();
      await Future<void>.delayed(Duration.zero);

      expect(container.read(whiteNoiseControllerProvider).isPlaying, isFalse);
      expect(noopAudio.stopCalls, greaterThanOrEqualTo(1));

      await noiseCtrl.togglePlayback();
      expect(container.read(whiteNoiseControllerProvider).isPlaying, isTrue);
      await timerCtrl.discardActiveSession();
      await Future<void>.delayed(Duration.zero);
      expect(container.read(whiteNoiseControllerProvider).isPlaying, isFalse);

      // Verify AppAudioService saves user volume, ducks, and restores on duck end.
      final volumeHistory = <double>[];
      final audioService = AppAudioService(
        onApplyVolume: (v) async => volumeHistory.add(v),
      );
      await audioService.setVolume(0.85);
      await audioService.handleInterruptionEvent(
        audio_session.AudioInterruptionEvent(
          true,
          audio_session.AudioInterruptionType.duck,
        ),
      );
      await audioService.handleInterruptionEvent(
        audio_session.AudioInterruptionEvent(
          false,
          audio_session.AudioInterruptionType.duck,
        ),
      );
      expect(volumeHistory, [0.85, 0.2, 0.85]);
      await audioService.dispose();
    });
  });
}
