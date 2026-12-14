import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'package:muhasabat_al_nafs/core/utils/utc_time.dart';
import 'package:muhasabat_al_nafs/data/local/database.dart';
import 'package:muhasabat_al_nafs/data/repositories/inbox_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/today_repository.dart';
import 'package:muhasabat_al_nafs/data/sync/sync_service.dart';

import 'generated_migrations/schema.dart';
import 'helpers/in_memory_rpc_gateway.dart';

typedef _TrackingRemoteGateway5D1Ai = InMemoryRpcSyncGateway;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('5D-1A-i — Schema v4 -> v5 Migration, Contracts & Bridge', () {
    test(
        'SchemaVerifier validates v4 -> v5 AND preserves 4 single-level triggers & new index',
        () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final conn = await verifier.startAt(4);
      final db = AppDatabase(conn);
      addTearDown(db.close);

      await verifier.migrateAndValidate(db, 5);
      expect(db.schemaVersion, 5);

      final triggerRows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'trigger' ORDER BY name",
          )
          .get();
      final triggers = triggerRows.map((r) => r.data['name'] as String).toSet();
      expect(
        triggers,
        containsAll(<String>[
          'trg_tasks_single_level_insert',
          'trg_tasks_single_level_update',
          'trg_recurring_tasks_single_level_insert',
          'trg_recurring_tasks_single_level_update',
        ]),
      );

      final indexRows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' AND tbl_name = 'tasks'",
          )
          .get();
      final indexes = indexRows.map((r) => r.data['name'] as String).toSet();
      expect(indexes, contains('idx_tasks_user_bucket_date'));
      expect(indexes, isNot(contains('idx_tasks_user_date')));

      // Prove the recreated tasks trigger ACTUALLY blocks 2nd-level subtasks.
      final now = UtcTime.now();
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'p-1',
              userId: kDefaultLocalUserId,
              title: 'Parent',
              date: const Value('2026-12-11'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'c-1',
              userId: kDefaultLocalUserId,
              title: 'Child',
              date: const Value('2026-12-11'),
              parentTaskId: const Value('p-1'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await expectLater(
        () => db.into(db.tasks).insert(
              TasksCompanion.insert(
                id: 'gc-1',
                userId: kDefaultLocalUserId,
                title: 'Grandchild',
                date: const Value('2026-12-11'),
                parentTaskId: const Value('c-1'),
                createdAt: now,
                updatedAt: now,
              ),
            ),
        throwsA(isA<sqlite.SqliteException>()),
      );
    });

    test(
        'v4 -> v5 inbox_items migration handles conflicts, deleted/archived rows, unmigrated guard & idempotency',
        () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final schema = await verifier.schemaAt(4);
      final nowIso = UtcTime.toIso(UtcTime.now());

      // Seed v4 tasks + inbox_items directly before opening AppDatabase (v5).
      schema.rawDatabase.execute('''
        INSERT INTO tasks (
          id, user_id, title, date, is_completed, sort_order,
          estimated_minutes, priority, created_at, updated_at, is_synced
        ) VALUES
          ('conflict-1', '$kDefaultLocalUserId', 'Existing Task', '2026-12-10', 0, 1, 25, 2, '$nowIso', '$nowIso', 1),
          ('sched-1', '$kDefaultLocalUserId', 'Scheduled Task', '2026-12-11', 0, 2, 15, 1, '$nowIso', '$nowIso', 1);
      ''');

      schema.rawDatabase.execute('''
        INSERT INTO inbox_items (
          id, user_id, title, project_id, estimated_minutes, priority, note,
          is_archived, created_at, updated_at, deleted_at, is_synced
        ) VALUES
          ('inbox-active-1', '$kDefaultLocalUserId', 'Active Inbox', NULL, 20, 1, 'Capture note', 0, '$nowIso', '$nowIso', NULL, 1),
          ('inbox-archived-1', '$kDefaultLocalUserId', 'Archived Inbox', NULL, 0, 1, NULL, 1, '$nowIso', '$nowIso', NULL, 1),
          ('inbox-deleted-1', '$kDefaultLocalUserId', 'Deleted Inbox', NULL, 0, 1, NULL, 0, '$nowIso', '$nowIso', '$nowIso', 1),
          ('conflict-1', '$kDefaultLocalUserId', 'Stale Inbox Duplicate', NULL, 0, 1, NULL, 0, '$nowIso', '$nowIso', NULL, 0);
      ''');

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 5);

      final allTasks = {
        for (final t in await db.select(db.tasks).get()) t.id: t,
      };
      expect(
        allTasks.keys,
        unorderedEquals(<String>['conflict-1', 'sched-1', 'inbox-active-1']),
      );

      // Existing task kept intact on ID conflict (ON CONFLICT DO NOTHING).
      expect(allTasks['conflict-1']!.title, 'Existing Task');
      expect(allTasks['conflict-1']!.bucket, 'scheduled');
      expect(allTasks['conflict-1']!.date, '2026-12-10');

      // Active inbox row migrated cleanly into tasks with bucket='inbox', date=null, isSynced=false.
      final migratedInbox = allTasks['inbox-active-1']!;
      expect(migratedInbox.title, 'Active Inbox');
      expect(migratedInbox.bucket, 'inbox');
      expect(migratedInbox.date, isNull);
      expect(migratedInbox.plannedWeekStart, isNull);
      expect(migratedInbox.estimatedMinutes, 20);
      expect(migratedInbox.note, 'Capture note');
      expect(migratedInbox.isSynced, isFalse);

      // Archived & deleted legacy inbox_items did NOT migrate into tasks.
      expect(allTasks.containsKey('inbox-archived-1'), isFalse);
      expect(allTasks.containsKey('inbox-deleted-1'), isFalse);

      // inbox_items marking: both inbox-active-1 and conflict-1 exist in tasks -> marked archived & synced.
      final legacyInbox = {
        for (final i in await db.select(db.inboxItems).get()) i.id: i,
      };
      expect(legacyInbox['inbox-active-1']!.isArchived, isTrue);
      expect(legacyInbox['inbox-active-1']!.isSynced, isTrue);
      expect(legacyInbox['conflict-1']!.isArchived, isTrue);
      expect(legacyInbox['conflict-1']!.isSynced, isTrue);

      // Verify unmigrated-row protection: insert unarchived inbox_items row WITHOUT tasks target.
      await db.customStatement('''
        INSERT INTO inbox_items (
          id, user_id, title, is_archived, created_at, updated_at, is_synced
        ) VALUES (
          'unmigrated-1', '$kDefaultLocalUserId', 'Unmigrated Row', 0, '$nowIso', '$nowIso', 0
        );
      ''');

      // Running ONLY the archiving UPDATE statement leaves unmigrated-1 unarchived!
      await db.customStatement('''
        UPDATE inbox_items
        SET is_archived = 1,
            is_synced = 1
        WHERE is_archived = 0
          AND deleted_at IS NULL
          AND EXISTS (SELECT 1 FROM tasks WHERE tasks.id = inbox_items.id);
      ''');
      final unmigratedCheck = await (db.select(db.inboxItems)
            ..where((i) => i.id.equals('unmigrated-1')))
          .getSingle();
      expect(unmigratedCheck.isArchived, isFalse);
      expect(unmigratedCheck.isSynced, isFalse);

      // Running the full paired SQL statement migrates unmigrated-1 cleanly, and re-running is idempotent.
      Future<void> runPairedMigrationSql() async {
        await db.transaction(() async {
          await db.customStatement('''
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
          await db.customStatement('''
            UPDATE inbox_items
            SET is_archived = 1,
                is_synced = 1
            WHERE is_archived = 0
              AND deleted_at IS NULL
              AND EXISTS (SELECT 1 FROM tasks WHERE tasks.id = inbox_items.id);
          ''');
        });
      }

      await runPairedMigrationSql();
      await runPairedMigrationSql(); // second run must be idempotent

      final finalTasks = await db.select(db.tasks).get();
      expect(finalTasks.map((t) => t.id).toList(), hasLength(4));
      final finalUnmigrated = await (db.select(db.inboxItems)
            ..where((i) => i.id.equals('unmigrated-1')))
          .getSingle();
      expect(finalUnmigrated.isArchived, isTrue);
      expect(finalUnmigrated.isSynced, isTrue);
    });

    test('Strict CHECK matrix enforces valid bucket & settings constraints',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final now = UtcTime.now();

      // 1) Valid rows for all 4 buckets must succeed.
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'ok-sched',
              userId: kDefaultLocalUserId,
              title: 'Sched',
              bucket: const Value('scheduled'),
              date: const Value('2026-12-11'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'ok-week',
              userId: kDefaultLocalUserId,
              title: 'Week',
              bucket: const Value('this_week'),
              plannedWeekStart: const Value('2026-12-07'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'ok-inbox',
              userId: kDefaultLocalUserId,
              title: 'Inbox',
              bucket: const Value('inbox'),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'ok-someday',
              userId: kDefaultLocalUserId,
              title: 'Someday',
              bucket: const Value('someday'),
              createdAt: now,
              updatedAt: now,
            ),
          );

      // 2) Invalid bucket matrix combinations must fail CHECK constraint.
      final invalidTaskInserts = <TasksCompanion>[
        TasksCompanion.insert(
          id: 'bad-sched-null-date',
          userId: kDefaultLocalUserId,
          title: 'Bad',
          bucket: const Value('scheduled'),
          createdAt: now,
          updatedAt: now,
        ),
        TasksCompanion.insert(
          id: 'bad-sched-with-week',
          userId: kDefaultLocalUserId,
          title: 'Bad',
          bucket: const Value('scheduled'),
          date: const Value('2026-12-11'),
          plannedWeekStart: const Value('2026-12-07'),
          createdAt: now,
          updatedAt: now,
        ),
        TasksCompanion.insert(
          id: 'bad-week-with-date',
          userId: kDefaultLocalUserId,
          title: 'Bad',
          bucket: const Value('this_week'),
          date: const Value('2026-12-11'),
          createdAt: now,
          updatedAt: now,
        ),
        TasksCompanion.insert(
          id: 'bad-week-null-week',
          userId: kDefaultLocalUserId,
          title: 'Bad',
          bucket: const Value('this_week'),
          createdAt: now,
          updatedAt: now,
        ),
        TasksCompanion.insert(
          id: 'bad-inbox-with-date',
          userId: kDefaultLocalUserId,
          title: 'Bad',
          bucket: const Value('inbox'),
          date: const Value('2026-12-11'),
          createdAt: now,
          updatedAt: now,
        ),
        TasksCompanion.insert(
          id: 'bad-inbox-with-week',
          userId: kDefaultLocalUserId,
          title: 'Bad',
          bucket: const Value('inbox'),
          plannedWeekStart: const Value('2026-12-07'),
          createdAt: now,
          updatedAt: now,
        ),
        TasksCompanion.insert(
          id: 'bad-someday-with-date',
          userId: kDefaultLocalUserId,
          title: 'Bad',
          bucket: const Value('someday'),
          date: const Value('2026-12-11'),
          createdAt: now,
          updatedAt: now,
        ),
        TasksCompanion.insert(
          id: 'bad-someday-with-week',
          userId: kDefaultLocalUserId,
          title: 'Bad',
          bucket: const Value('someday'),
          plannedWeekStart: const Value('2026-12-07'),
          createdAt: now,
          updatedAt: now,
        ),
        TasksCompanion.insert(
          id: 'bad-unknown-bucket',
          userId: kDefaultLocalUserId,
          title: 'Bad',
          bucket: const Value('backlog'),
          createdAt: now,
          updatedAt: now,
        ),
        TasksCompanion.insert(
          id: 'bad-negative-defer',
          userId: kDefaultLocalUserId,
          title: 'Bad',
          bucket: const Value('inbox'),
          deferCount: const Value(-1),
          createdAt: now,
          updatedAt: now,
        ),
      ];

      for (final bad in invalidTaskInserts) {
        await expectLater(
          () => db.into(db.tasks).insert(bad),
          throwsA(isA<sqlite.SqliteException>()),
        );
      }

      // 3) Settings capacity range CHECK constraints.
      final invalidSettings = <SettingsCompanion>[
        SettingsCompanion.insert(
          id: 'set-bad-budget-low',
          userId: kDefaultLocalUserId,
          dailyFocusBudgetMin: const Value(29),
          createdAt: now,
          updatedAt: now,
        ),
        SettingsCompanion.insert(
          id: 'set-bad-budget-high',
          userId: kDefaultLocalUserId,
          dailyFocusBudgetMin: const Value(961),
          createdAt: now,
          updatedAt: now,
        ),
        SettingsCompanion.insert(
          id: 'set-bad-hours-low',
          userId: kDefaultLocalUserId,
          effectiveDayHours: const Value(0),
          createdAt: now,
          updatedAt: now,
        ),
        SettingsCompanion.insert(
          id: 'set-bad-hours-high',
          userId: kDefaultLocalUserId,
          effectiveDayHours: const Value(25),
          createdAt: now,
          updatedAt: now,
        ),
        SettingsCompanion.insert(
          id: 'set-bad-est-low',
          userId: kDefaultLocalUserId,
          defaultTaskEstimateMin: const Value(-1),
          createdAt: now,
          updatedAt: now,
        ),
        SettingsCompanion.insert(
          id: 'set-bad-est-high',
          userId: kDefaultLocalUserId,
          defaultTaskEstimateMin: const Value(181),
          createdAt: now,
          updatedAt: now,
        ),
        SettingsCompanion.insert(
          id: 'set-bad-review-low',
          userId: kDefaultLocalUserId,
          weeklyReviewDay: const Value(0),
          createdAt: now,
          updatedAt: now,
        ),
        SettingsCompanion.insert(
          id: 'set-bad-review-high',
          userId: kDefaultLocalUserId,
          weeklyReviewDay: const Value(8),
          createdAt: now,
          updatedAt: now,
        ),
      ];

      for (final bad in invalidSettings) {
        await expectLater(
          () => db.into(db.settings).insert(bad),
          throwsA(isA<sqlite.SqliteException>()),
        );
      }
    });

    test(
        'Bridged InboxRepository operates on tasks(bucket=inbox) and guards scheduleToDate',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final todayRepo = TodayRepository(db);
      final inboxRepo = InboxRepository(db, todayRepository: todayRepo);

      final itemId = await inboxRepo.addInboxItem(
        title: 'Quick Thought',
        estimatedMinutes: 30,
        priority: 3,
      );
      final inserted = await (db.select(db.tasks)
            ..where((t) => t.id.equals(itemId)))
          .getSingle();
      expect(inserted.bucket, 'inbox');
      expect(inserted.date, isNull);
      expect(await db.select(db.inboxItems).get(), isEmpty);

      final streamed = await inboxRepo.watchInboxItems().first;
      expect(streamed.map((t) => t.id), [itemId]);

      await inboxRepo.scheduleToDate(
        inboxItemId: itemId,
        targetDate: '2026-12-11',
      );
      final scheduled = await (db.select(db.tasks)
            ..where((t) => t.id.equals(itemId)))
          .getSingle();
      expect(scheduled.bucket, 'scheduled');
      expect(scheduled.date, '2026-12-11');
      expect(scheduled.plannedWeekStart, isNull);
      expect(scheduled.isSynced, isFalse);
      expect(await inboxRepo.watchInboxItems().first, isEmpty);

      // Re-scheduling an already scheduled item must throw StateError.
      await expectLater(
        () => inboxRepo.scheduleToDate(
          inboxItemId: itemId,
          targetDate: '2026-12-12',
        ),
        throwsStateError,
      );

      // Completed inbox task cannot be scheduled.
      final item2Id = await inboxRepo.addInboxItem(title: 'Archive First');
      await todayRepo.toggleTaskCompletion(taskId: item2Id, isCompleted: true);
      await expectLater(
        () => inboxRepo.scheduleToDate(
          inboxItemId: item2Id,
          targetDate: '2026-12-11',
        ),
        throwsStateError,
      );

      // Soft delete works on bridged inbox items.
      final item3Id = await inboxRepo.addInboxItem(title: 'Discard Me');
      await inboxRepo.softDeleteInboxItem(item3Id);
      expect(await inboxRepo.watchInboxItems().first, isEmpty);
    });

    test(
        'SyncEngine syncs v5 tasks & settings fields and stops pushing legacy inbox_items',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();
      final remote = _TrackingRemoteGateway5D1Ai();
      final engine = SyncEngine(db: db, prefs: prefs, remote: remote);
      const userId = 'u-sync-5d';
      final now = UtcTime.now();

      // Insert an unsynced legacy inbox_items row: SyncEngine must completely ignore it.
      await db.into(db.inboxItems).insert(
            InboxItemsCompanion.insert(
              id: 'legacy-ignored',
              userId: userId,
              title: 'Legacy Ignored',
              createdAt: now,
              updatedAt: now,
              isSynced: const Value(false),
            ),
          );

      expect(await engine.countUnsyncedRows(userId), 0);

      // Add unsynced v5 settings & v5 tasks (this_week + inbox).
      await db.into(db.settings).insert(
            SettingsCompanion.insert(
              id: 'set-1',
              userId: userId,
              dailyFocusBudgetMin: const Value(360),
              effectiveDayHours: const Value(12),
              defaultTaskEstimateMin: const Value(25),
              weeklyReviewDay: const Value(6),
              createdAt: now,
              updatedAt: now,
              isSynced: const Value(false),
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 't-week',
              userId: userId,
              title: 'Weekly Task',
              bucket: const Value('this_week'),
              plannedWeekStart: const Value('2026-12-07'),
              isTopPriority: const Value(true),
              deferCount: const Value(2),
              createdAt: now,
              updatedAt: now,
              isSynced: const Value(false),
            ),
          );
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 't-inbox',
              userId: userId,
              title: 'Inbox Synced Task',
              bucket: const Value('inbox'),
              createdAt: now,
              updatedAt: now,
              isSynced: const Value(false),
            ),
          );

      expect(await engine.countUnsyncedRows(userId), 3);

      await engine.pushOnly(userId);
      expect(remote.pushedTables, isNot(contains('inbox_items')));
      expect(remote.tables['inbox_items'], isNull);

      final pushedWeek = remote.tables['tasks']!['t-week']!;
      expect(pushedWeek['bucket'], 'this_week');
      expect(pushedWeek['date'], isNull);
      expect(pushedWeek['planned_week_start'], '2026-12-07');
      expect(pushedWeek['is_top_priority'], isTrue);
      expect(pushedWeek['defer_count'], 2);

      final pushedInbox = remote.tables['tasks']!['t-inbox']!;
      expect(pushedInbox['bucket'], 'inbox');
      expect(pushedInbox['date'], isNull);

      final pushedSet = remote.tables['settings']!['set-1']!;
      expect(pushedSet['daily_focus_budget_min'], 360);
      expect(pushedSet['effective_day_hours'], 12);
      expect(pushedSet['default_task_estimate_min'], 25);
      expect(pushedSet['weekly_review_day'], 6);

      // Remote updates tasks & settings; pull into a second fresh DB cleanly.
      final db2 = AppDatabase(NativeDatabase.memory());
      addTearDown(db2.close);
      final prefs2 = await SharedPreferences.getInstance();
      await prefs2.clear();
      final engine2 = SyncEngine(db: db2, prefs: prefs2, remote: remote);

      await engine2.synchronize(userId);

      final pulledWeek = await (db2.select(db2.tasks)
            ..where((t) => t.id.equals('t-week')))
          .getSingle();
      expect(pulledWeek.bucket, 'this_week');
      expect(pulledWeek.date, isNull);
      expect(pulledWeek.plannedWeekStart, '2026-12-07');
      expect(pulledWeek.isTopPriority, isTrue);
      expect(pulledWeek.deferCount, 2);

      final pulledInbox = await (db2.select(db2.tasks)
            ..where((t) => t.id.equals('t-inbox')))
          .getSingle();
      expect(pulledInbox.bucket, 'inbox');
      expect(pulledInbox.date, isNull);

      final pulledSet = await (db2.select(db2.settings)
            ..where((s) => s.id.equals('set-1')))
          .getSingle();
      expect(pulledSet.dailyFocusBudgetMin, 360);
      expect(pulledSet.effectiveDayHours, 12);
      expect(pulledSet.defaultTaskEstimateMin, 25);
      expect(pulledSet.weeklyReviewDay, 6);
    });
  });
}
