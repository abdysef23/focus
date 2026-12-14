import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:muhasabat_al_nafs/core/l10n/locale_provider.dart';
import 'package:muhasabat_al_nafs/core/utils/logical_date.dart';
import 'package:muhasabat_al_nafs/core/utils/utc_time.dart';
import 'package:muhasabat_al_nafs/data/local/database.dart';
import 'package:muhasabat_al_nafs/data/local/database_provider.dart';
import 'package:muhasabat_al_nafs/data/repositories/inbox_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/pomodoro_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/projects_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/today_repository.dart';
import 'package:muhasabat_al_nafs/data/sync/sync_service.dart';
import 'package:muhasabat_al_nafs/features/timer/timer_controller.dart';

import 'helpers/in_memory_rpc_gateway.dart';

class _OffsetAckGateway extends InMemoryRpcSyncGateway {
  _OffsetAckGateway({super.authenticatedUserId});

  @override
  Future<Map<String, dynamic>> syncPushBatch({
    required int clientSchemaVersion,
    required Map<String, List<Map<String, dynamic>>> payload,
  }) async {
    final res = await super.syncPushBatch(
      clientSchemaVersion: clientSchemaVersion,
      payload: payload,
    );
    final applied = (res['applied'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map((row) {
      final raw = row['updated_at'] as String;
      return {
        ...row,
        'updated_at': raw.endsWith('Z')
            ? '${raw.substring(0, raw.length - 1)}+00:00'
            : raw,
      };
    }).toList();
    return {
      ...res,
      'applied': applied,
    };
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Master Audit Regression Suite (H1-H7, M1-M4, Parent/Subtask Sync)',
      () {
    test(
        'H1: Poison row isolation flattens 2-level task, quarantines bad row, and advances cursor',
        () async {
      const uid = 'u-h1';
      final remote = InMemoryRpcSyncGateway(authenticatedUserId: uid);
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();
      final engine = SyncEngine(db: db, prefs: prefs, remote: remote);

      const t0 = '2026-12-11T09:00:00.000Z';
      remote.tables['tasks'] = {
        'h1-parent': {
          'id': 'h1-parent',
          'user_id': uid,
          'title': 'Parent',
          'bucket': 'inbox',
          'is_completed': false,
          'parent_task_id': null,
          'sort_order': 0,
          'created_at': t0,
          'updated_at': t0,
          'server_updated_at': '2026-12-11T10:00:00.000Z',
        },
        'h1-sub1': {
          'id': 'h1-sub1',
          'user_id': uid,
          'title': 'Sub 1',
          'bucket': 'inbox',
          'is_completed': false,
          'parent_task_id': 'h1-parent',
          'sort_order': 1,
          'created_at': t0,
          'updated_at': t0,
          'server_updated_at': '2026-12-11T10:01:00.000Z',
        },
        'h1-sub2': {
          'id': 'h1-sub2',
          'user_id': uid,
          'title': 'Nested Level 2',
          'bucket': 'inbox',
          'is_completed': false,
          'parent_task_id': 'h1-sub1',
          'sort_order': 2,
          'created_at': t0,
          'updated_at': t0,
          'server_updated_at': '2026-12-11T10:02:00.000Z',
        },
        'h1-valid': {
          'id': 'h1-valid',
          'user_id': uid,
          'title': 'Valid Task',
          'bucket': 'inbox',
          'is_completed': false,
          'parent_task_id': null,
          'sort_order': 3,
          'created_at': t0,
          'updated_at': t0,
          'server_updated_at': '2026-12-11T10:03:00.000Z',
        },
      };
      remote.tables['daily_logs'] = {
        'poison-log': {
          'id': 'poison-log',
          'user_id': uid,
          'date': null,
          'day_type': 'normal',
          'created_at': t0,
          'updated_at': t0,
          'server_updated_at': '2026-12-11T10:04:00.000Z',
        },
        'valid-log': {
          'id': 'valid-log',
          'user_id': uid,
          'date': '2026-12-11',
          'day_type': 'normal',
          'created_at': t0,
          'updated_at': t0,
          'server_updated_at': '2026-12-11T10:05:00.000Z',
        },
      };

      await engine.synchronize(uid);

      final validTask = await (db.select(db.tasks)
            ..where((t) => t.id.equals('h1-valid')))
          .getSingleOrNull();
      final flattenedSub2 = await (db.select(db.tasks)
            ..where((t) => t.id.equals('h1-sub2')))
          .getSingleOrNull();
      final validLog = await (db.select(db.dailyLogs)
            ..where((t) => t.id.equals('valid-log')))
          .getSingleOrNull();

      expect(validTask, isNotNull);
      expect(flattenedSub2, isNotNull);
      expect(flattenedSub2!.parentTaskId, isNull);
      expect(validLog, isNotNull);

      final quarantineRaw = prefs.getString('sync_quarantine_$uid');
      expect(quarantineRaw, isNotNull);
      final quarantine = jsonDecode(quarantineRaw!) as List<dynamic>;
      expect(
        quarantine.any(
          (q) =>
              q is Map && q['table'] == 'daily_logs' && q['id'] == 'poison-log',
        ),
        isTrue,
      );
      expect(prefs.getString('sync_rpc_cursor_${uid}_daily_logs'), isNotNull);
      expect(prefs.getString('sync_rpc_cursor_${uid}_tasks'), isNotNull);
    });

    test(
        'H2: Frozen today + timer on inbox task and manual yesterday session save without FrozenDayException',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();
      final todayRepo = TodayRepository(db);
      final inboxRepo = InboxRepository(db, todayRepository: todayRepo);
      final pomRepo = PomodoroRepository(db, todayRepository: todayRepo);

      final todayDate = await todayRepo.computeLogicalToday();
      await todayRepo.ensureDailyLog(todayDate);
      await todayRepo.closeDayWithCarryover(
        todayDate: todayDate,
        tomorrowDate: LogicalDate.addDays(todayDate, 1),
        productivityScore: 8,
        antiWasteScore: 8,
        carryOverToTomorrow: false,
      );

      final inboxId = await inboxRepo.addInboxItem(title: 'Inbox Focus Task');

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final ctrl = container.read(timerControllerProvider.notifier);
      await ctrl.start(
        taskId: inboxId,
        taskTitle: 'Inbox Focus Task',
        plannedMinutes: 25,
      );
      await ctrl.finishAndSave(wasInterrupted: false);

      final yesterdayLocal = DateTime.now().subtract(const Duration(days: 1));
      await pomRepo.addManualSession(
        durationMinutes: 30,
        startedAtLocal: yesterdayLocal,
        taskId: inboxId,
      );

      final sessions = await db.select(db.pomodoroSessions).get();
      expect(sessions.length, 2);
      final promotedCheck = await todayRepo.getTaskById(inboxId);
      expect(promotedCheck!.bucket, 'inbox');
    });

    test(
        'H3: Inbox parent with 2 subtasks schedules parent and both subtasks together',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final todayRepo = TodayRepository(db);
      final inboxRepo = InboxRepository(db, todayRepository: todayRepo);

      final parentId = await inboxRepo.addInboxItem(title: 'Inbox Parent');
      final sub1 = await todayRepo.addTaskInBucket(
        bucket: 'inbox',
        title: 'Inbox Sub 1',
        parentTaskId: parentId,
      );
      final sub2 = await todayRepo.addTaskInBucket(
        bucket: 'inbox',
        title: 'Inbox Sub 2',
        parentTaskId: parentId,
      );

      await inboxRepo.scheduleToDate(
        inboxItemId: parentId,
        targetDate: '2026-12-15',
      );

      for (final id in [parentId, sub1, sub2]) {
        final row = await todayRepo.getTaskById(id);
        expect(row, isNotNull);
        expect(row!.bucket, 'scheduled');
        expect(row.date, '2026-12-15');
        expect(row.plannedWeekStart, isNull);
      }
    });

    test(
        'H4: Carry-over from frozen day -> undoTaskMove -> carry-over again revives and returns 1',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final todayRepo = TodayRepository(db);

      const fromDate = '2026-12-10';
      const toDate = '2026-12-11';
      await todayRepo.ensureDailyLog(fromDate);
      final origId =
          await todayRepo.addTask(date: fromDate, title: 'Frozen Task');
      await todayRepo.closeDayWithCarryover(
        todayDate: fromDate,
        tomorrowDate: toDate,
        productivityScore: 7,
        antiWasteScore: 7,
        carryOverToTomorrow: false,
      );

      final undoSnap = await todayRepo.moveTaskBucketWithUndo(
        taskId: origId,
        targetBucket: 'scheduled',
        targetDate: toDate,
      );
      expect(undoSnap, isNotNull);
      expect(undoSnap!.createdCloneId, isNotNull);

      await todayRepo.undoTaskMove(undoSnap);
      final deletedClone = await (db.select(db.tasks)
            ..where((t) => t.id.equals(undoSnap.createdCloneId!)))
          .getSingle();
      expect(deletedClone.deletedAt, isNotNull);

      final count = await todayRepo.carryOverUnfinishedTasks(
        fromDate: fromDate,
        toDate: toDate,
      );
      expect(count, 1);

      final activeTargetTasks = await (db.select(db.tasks)
            ..where((t) =>
                t.date.equals(toDate) &
                t.carriedFromTaskId.equals(origId) &
                t.deletedAt.isNull()))
          .get();
      expect(activeTargetTasks.length, 1);
    });

    test(
        'H6: Re-saving focus session with same sessionId sets isSynced=false and preserves createdAt',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final todayRepo = TodayRepository(db);
      final pomRepo = PomodoroRepository(db, todayRepository: todayRepo);

      final start = DateTime.utc(2026, 12, 11, 10, 0);
      final sid = await pomRepo.saveFocusSession(
        sessionId: 'fixed-session-id-h6',
        logicalDate: '2026-12-11',
        startedAtUtc: start,
        endedAtUtc: start.add(const Duration(minutes: 25)),
        mode: 'countdown',
        plannedDurationSec: 1500,
        actualDurationSec: 1500,
        completed: true,
        wasInterrupted: false,
        isManual: false,
      );

      final initial = await (db.select(db.pomodoroSessions)
            ..where((t) => t.id.equals(sid)))
          .getSingle();
      await (db.update(db.pomodoroSessions)..where((t) => t.id.equals(sid)))
          .write(const PomodoroSessionsCompanion(isSynced: Value(true)));

      await Future<void>.delayed(const Duration(milliseconds: 15));
      await pomRepo.saveFocusSession(
        sessionId: sid,
        logicalDate: '2026-12-11',
        startedAtUtc: start,
        endedAtUtc: start.add(const Duration(minutes: 25)),
        mode: 'countdown',
        plannedDurationSec: 1500,
        actualDurationSec: 1500,
        completed: true,
        wasInterrupted: false,
        isManual: false,
      );

      final after = await (db.select(db.pomodoroSessions)
            ..where((t) => t.id.equals(sid)))
          .getSingle();
      expect(after.isSynced, isFalse);
      expect(after.createdAt, initial.createdAt);
    });

    test(
        'H7: Concurrent start() calls are guarded by _isStarting and create only one active session',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final ctrl = container.read(timerControllerProvider.notifier);
      await Future.wait([
        ctrl.start(plannedMinutes: 25),
        ctrl.start(plannedMinutes: 45),
      ]);

      final state = container.read(timerControllerProvider);
      expect(state.status, TimerStatus.running);
      expect(state.plannedMinutes, 25);
      expect(state.sessionId, isNotNull);
    });

    test(
        'M1: Push ack with +00:00 timestamp format marks local row as isSynced=true via sentUpdatedByKey',
        () async {
      const uid = 'u-m1';
      final remote = _OffsetAckGateway(authenticatedUserId: uid);
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();
      final engine = SyncEngine(db: db, prefs: prefs, remote: remote);

      final ts = DateTime.utc(2026, 12, 11, 12, 0);
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'm1-task',
              userId: uid,
              title: 'Ack Offset Task',
              bucket: const Value('inbox'),
              createdAt: ts,
              updatedAt: ts,
              isSynced: const Value(false),
            ),
          );

      await engine.pushOnly(uid);

      final pushed = await (db.select(db.tasks)
            ..where((t) => t.id.equals('m1-task')))
          .getSingle();
      expect(pushed.isSynced, isTrue);
    });

    test(
        'M3: updateSettings clamps defaultTaskEstimateMin safely within CHECK bounds (0..180)',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final todayRepo = TodayRepository(db);

      await todayRepo.updateSettings(defaultTaskEstimateMin: 240);
      expect((await todayRepo.ensureSettings()).defaultTaskEstimateMin, 180);

      await todayRepo.updateSettings(defaultTaskEstimateMin: 0);
      expect((await todayRepo.ensureSettings()).defaultTaskEstimateMin, 0);

      await todayRepo.updateSettings(defaultTaskEstimateMin: -10);
      expect((await todayRepo.ensureSettings()).defaultTaskEstimateMin, 0);
    });

    test(
        'M4: watchCurrentStreak exceeds 90 days accurately for 100 consecutive days',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final todayRepo = TodayRepository(db);

      const endDate = '2026-12-11';
      final now = UtcTime.now();
      await db.batch((batch) {
        for (var i = 0; i < 100; i++) {
          final d = LogicalDate.addDays(endDate, -i);
          batch.insert(
            db.dailyLogs,
            DailyLogsCompanion.insert(
              id: 'streak-$d',
              userId: kDefaultLocalUserId,
              date: d,
              dayType: const Value('work'),
              productivityScore: const Value(7),
              antiWasteScore: const Value(7),
              createdAt: now,
              updatedAt: now,
            ),
          );
        }
      });

      final streak = await todayRepo.watchCurrentStreak(endDate).first;
      expect(streak, 100);
    });

    test(
        'Parent/Subtask Sync: Deleting last incomplete subtask auto-completes parent & updateTask propagates projectId',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final todayRepo = TodayRepository(db);
      final projRepo = ProjectsRepository(db);

      const d = '2026-12-11';
      await todayRepo.ensureDailyLog(d);
      final projId = await projRepo.createProject(name: 'Pathology');
      final parentId = await todayRepo.addTask(date: d, title: 'Parent');
      final subDone = await todayRepo.addTask(
        date: d,
        title: 'Sub Done',
        parentTaskId: parentId,
      );
      final subOpen = await todayRepo.addTask(
        date: d,
        title: 'Sub Open',
        parentTaskId: parentId,
      );

      await todayRepo.toggleTaskCompletion(taskId: subDone, isCompleted: true);
      expect((await todayRepo.getTaskById(parentId))!.isCompleted, isFalse);

      await todayRepo.softDeleteTask(subOpen);
      expect((await todayRepo.getTaskById(parentId))!.isCompleted, isTrue);

      await todayRepo.updateTask(taskId: parentId, projectId: projId);
      final refreshedSubDone = await todayRepo.getTaskById(subDone);
      expect(refreshedSubDone!.projectId, projId);
    });
  });
}
