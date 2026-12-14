import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:muhasabat_al_nafs/core/utils/deterministic_uuid.dart';
import 'package:muhasabat_al_nafs/core/utils/notes_merge_helper.dart';
import 'package:muhasabat_al_nafs/core/utils/utc_time.dart';
import 'package:muhasabat_al_nafs/data/local/database.dart';
import 'package:muhasabat_al_nafs/data/repositories/pomodoro_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/today_repository.dart';
import 'package:muhasabat_al_nafs/data/sync/sync_service.dart';

import 'helpers/in_memory_rpc_gateway.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('5D-1C — Batched RPC Sync, CAS, Append-Only & Schema Guard', () {
    test(
        'Two devices with skewed clocks converge cleanly via applied[] and rejected[]',
        () async {
      final remote = InMemoryRpcSyncGateway(authenticatedUserId: 'u-skew');
      final dbA = AppDatabase(NativeDatabase.memory());
      final dbB = AppDatabase(NativeDatabase.memory());
      addTearDown(dbA.close);
      addTearDown(dbB.close);

      final prefsA = await SharedPreferences.getInstance();
      final prefsB = await SharedPreferences.getInstance();
      await prefsA.clear();
      await prefsB.clear();

      final engineA = SyncEngine(db: dbA, prefs: prefsA, remote: remote);
      final engineB = SyncEngine(db: dbB, prefs: prefsB, remote: remote);

      // Device A has newer edit timestamp (14:00) and pushes first -> applied[].
      final tA = DateTime.utc(2026, 12, 11, 14, 0);
      await dbA.into(dbA.tasks).insert(
            TasksCompanion.insert(
              id: 'task-skew-1',
              userId: 'u-skew',
              title: 'Authoritative A',
              date: const Value('2026-12-11'),
              createdAt: tA.subtract(const Duration(hours: 2)),
              updatedAt: tA,
            ),
          );
      await engineA.pushOnly('u-skew');

      // Device B has older edit (10:00) and calls pushOnly without pulling first
      // -> rejected[] returns server_row -> Device B converges to 'Authoritative A'.
      final tB = DateTime.utc(2026, 12, 11, 10, 0);
      await dbB.into(dbB.tasks).insert(
            TasksCompanion.insert(
              id: 'task-skew-1',
              userId: 'u-skew',
              title: 'Stale B',
              date: const Value('2026-12-11'),
              createdAt: tB.subtract(const Duration(hours: 1)),
              updatedAt: tB,
            ),
          );
      await engineB.pushOnly('u-skew');

      final bTask = await (dbB.select(dbB.tasks)
            ..where((t) => t.id.equals('task-skew-1')))
          .getSingle();
      expect(bTask.title, 'Authoritative A');
      expect(bTask.isSynced, isTrue);
    });

    test(
        'Mid-flight local edit during Push is never overwritten by rejected[] server_row',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();
      const uid = 'u-midflight-reject';

      // Server already holds a newer edit (12:00).
      final serverTs = DateTime.utc(2026, 12, 11, 12, 0);
      late InMemoryRpcSyncGateway remote;
      var injectedMidFlightEdit = false;

      remote = InMemoryRpcSyncGateway(
        authenticatedUserId: uid,
        onBeforePush: (_) async {
          if (!injectedMidFlightEdit) {
            injectedMidFlightEdit = true;
            // While push RPC is in-flight, user saves a newer local edit (15:00)!
            await (db.update(db.tasks)..where((t) => t.id.equals('t-race')))
                .write(
              TasksCompanion(
                title: const Value('Brand New Local Edit'),
                updatedAt: Value(DateTime.utc(2026, 12, 11, 15, 0)),
                isSynced: const Value(false),
              ),
            );
          }
        },
      );
      remote.tables['tasks'] = {
        't-race': {
          'id': 't-race',
          'user_id': uid,
          'title': 'Server Version',
          'date': '2026-12-11',
          'bucket': 'scheduled',
          'planned_week_start': null,
          'is_completed': false,
          'sort_order': 0,
          'estimated_minutes': 0,
          'priority': 0,
          'is_top_priority': false,
          'defer_count': 0,
          'created_at': DateTime.utc(2026, 12, 11, 8, 0).toIso8601String(),
          'updated_at': serverTs.toIso8601String(),
          'server_updated_at': serverTs.toIso8601String(),
        },
      };

      // Local starts with stale 10:00 edit so server rejects the pushed batch.
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 't-race',
              userId: uid,
              title: 'Stale Local Before Push',
              date: const Value('2026-12-11'),
              createdAt: DateTime.utc(2026, 12, 11, 8, 0),
              updatedAt: DateTime.utc(2026, 12, 11, 10, 0),
            ),
          );

      final engine = SyncEngine(db: db, prefs: prefs, remote: remote);
      await engine.pushOnly(uid);

      // Rejected server_row MUST NOT clobber 'Brand New Local Edit', and row remains dirty.
      final afterFirstPush = await (db.select(db.tasks)
            ..where((t) => t.id.equals('t-race')))
          .getSingle();
      expect(afterFirstPush.title, 'Brand New Local Edit');
      expect(afterFirstPush.isSynced, isFalse);

      // Second push uploads the 15:00 local edit cleanly.
      await engine.pushOnly(uid);
      final afterSecondPush = await (db.select(db.tasks)
            ..where((t) => t.id.equals('t-race')))
          .getSingle();
      expect(afterSecondPush.isSynced, isTrue);
      expect(remote.tables['tasks']!['t-race']!['title'], 'Brand New Local Edit');
    });

    test(
        '2-minute overlap window on syncPullDelta catches late-committed rows older than cursor',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();
      final remote = InMemoryRpcSyncGateway(authenticatedUserId: 'u-overlap');
      const uid = 'u-overlap';
      final engine = SyncEngine(db: db, prefs: prefs, remote: remote);

      // First pull advances cursor to 12:05:00Z.
      remote.tables['projects'] = {
        'proj-1': {
          'id': 'proj-1',
          'user_id': uid,
          'name': 'Proj 1',
          'created_at': '2026-12-11T10:00:00Z',
          'updated_at': '2026-12-11T12:05:00Z',
          'server_updated_at': '2026-12-11T12:05:00Z',
        },
      };
      await engine.synchronize(uid);

      // Simulate a parallel transaction committing slightly earlier (12:03:45Z — within 2m overlap).
      remote.tables['projects']!['proj-late'] = {
        'id': 'proj-late',
        'user_id': uid,
        'name': 'Late Parallel Commit',
        'created_at': '2026-12-11T10:00:00Z',
        'updated_at': '2026-12-11T12:03:45Z',
        'server_updated_at': '2026-12-11T12:03:45Z',
      };

      await engine.synchronize(uid);
      final pulled = await (db.select(db.projects)
            ..where((p) => p.id.equals('proj-late')))
          .getSingleOrNull();
      expect(pulled, isNotNull);
      expect(pulled!.name, 'Late Parallel Commit');
    });

    test(
        'daily_logs Compare-and-Swap merges conflicting notes_text and converges automatically',
        () async {
      final remote = InMemoryRpcSyncGateway(authenticatedUserId: 'u-cas');
      final dbA = AppDatabase(NativeDatabase.memory());
      final dbB = AppDatabase(NativeDatabase.memory());
      addTearDown(dbA.close);
      addTearDown(dbB.close);
      final prefsA = await SharedPreferences.getInstance();
      final prefsB = await SharedPreferences.getInstance();
      await prefsA.clear();
      await prefsB.clear();

      final logId = DeterministicUuid.forDailyLog(
        userId: 'u-cas',
        date: '2026-12-11',
      );
      final baseTime = DateTime.utc(2026, 12, 11, 9, 0);

      for (final db in [dbA, dbB]) {
        await db.into(db.dailyLogs).insert(
              DailyLogsCompanion.insert(
                id: logId,
                userId: 'u-cas',
                date: '2026-12-11',
                notesText: const Value('Base line'),
                createdAt: baseTime,
                updatedAt: baseTime,
                isSynced: const Value(false),
              ),
            );
      }

      final engA = SyncEngine(db: dbA, prefs: prefsA, remote: remote);
      final engB = SyncEngine(db: dbB, prefs: prefsB, remote: remote);

      // Device B pushes first -> server stores B's note + server_updated_at T2.
      await TodayRepository(dbB, userId: 'u-cas').updateNotes(
        date: '2026-12-11',
        notesText: 'Base line\nNote from B',
      );
      await engB.pushOnly('u-cas');

      // Without pulling first, Device A edits & calls pushOnly -> hits CAS conflict[],
      // merges both notes automatically, and retries push cleanly!
      await TodayRepository(dbA, userId: 'u-cas').updateNotes(
        date: '2026-12-11',
        notesText: 'Base line\nNote from A',
      );
      await engA.pushOnly('u-cas');

      final logA = await (dbA.select(dbA.dailyLogs)
            ..where((l) => l.id.equals(logId)))
          .getSingle();
      expect(logA.isSynced, isTrue);
      expect(logA.notesText, contains('Note from A'));
      expect(logA.notesText, contains('Note from B'));
      expect(logA.notesText, contains(NotesMergeHelper.conflictSeparator));
      expect(remote.tables['daily_logs']![logId]!['notes_text'], logA.notesText);
    });

    test(
        'pomodoro_sessions rejects duration tampering and deleted resurrection (append-only)',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();
      const uid = 'u-pom-append';
      final remote = InMemoryRpcSyncGateway(authenticatedUserId: uid);
      final engine = SyncEngine(db: db, prefs: prefs, remote: remote);
      final todayRepo = TodayRepository(db, userId: uid);
      final pomRepo =
          PomodoroRepository(db, todayRepository: todayRepo, userId: uid);

      final t0 = DateTime.utc(2026, 12, 11, 10, 0);
      final sid = await pomRepo.saveFocusSession(
        logicalDate: '2026-12-11',
        startedAtUtc: t0,
        endedAtUtc: t0.add(const Duration(minutes: 25)),
        mode: 'countdown',
        plannedDurationSec: 1500,
        actualDurationSec: 1500,
        completed: true,
        wasInterrupted: false,
        isManual: false,
      );
      await engine.pushOnly(uid);

      // Tamper duration locally & mark dirty -> pushOnly rejects tamper & restores 1500s!
      await (db.update(db.pomodoroSessions)..where((s) => s.id.equals(sid)))
          .write(
        PomodoroSessionsCompanion(
          durationSec: const Value(9999),
          actualDurationSec: const Value(9999),
          updatedAt: Value(t0.add(const Duration(minutes: 40))),
          isSynced: const Value(false),
        ),
      );
      await engine.pushOnly(uid);
      final afterTamper = await (db.select(db.pomodoroSessions)
            ..where((s) => s.id.equals(sid)))
          .getSingle();
      expect(afterTamper.actualDurationSec, 1500);
      expect(afterTamper.isSynced, isTrue);

      // Soft-delete succeeds (allowed operation).
      await (db.update(db.pomodoroSessions)..where((s) => s.id.equals(sid)))
          .write(
        PomodoroSessionsCompanion(
          deletedAt: Value(t0.add(const Duration(minutes: 50))),
          updatedAt: Value(t0.add(const Duration(minutes: 50))),
          isSynced: const Value(false),
        ),
      );
      await engine.pushOnly(uid);
      expect(remote.tables['pomodoro_sessions']![sid]!['deleted_at'], isNotNull);

      // Attempt resurrection (deleted_at = null) -> rejected & stays deleted locally!
      await (db.update(db.pomodoroSessions)..where((s) => s.id.equals(sid)))
          .write(
        PomodoroSessionsCompanion(
          deletedAt: const Value(null),
          updatedAt: Value(t0.add(const Duration(minutes: 60))),
          isSynced: const Value(false),
        ),
      );
      await engine.pushOnly(uid);
      final afterResurrect = await (db.select(db.pomodoroSessions)
            ..where((s) => s.id.equals(sid)))
          .getSingle();
      expect(afterResurrect.deletedAt, isNotNull);
      expect(afterResurrect.isSynced, isTrue);
    });

    test(
        'Strict schema check rejects both v3 & v5 AND 45-day offline device never resurrects tombstones',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();
      const uid = 'u-guard';
      final remote = InMemoryRpcSyncGateway(authenticatedUserId: uid);
      final engine = SyncEngine(db: db, prefs: prefs, remote: remote);

      // Reject v4 (too old) AND v6 (too new).
      remote.serverSchemaVersion = 4;
      await expectLater(
        engine.synchronize(uid),
        throwsA(isA<SyncSchemaOutdatedException>()),
      );
      remote.serverSchemaVersion = 6;
      await expectLater(
        engine.pushOnly(uid),
        throwsA(isA<SyncSchemaOutdatedException>()),
      );
      remote.serverSchemaVersion = 5;

      // Device B has an active copy of task-old from 45 days ago.
      final oldTime = UtcTime.now().subtract(const Duration(days: 45));
      await db.into(db.tasks).insert(
            TasksCompanion.insert(
              id: 'task-old',
              userId: uid,
              title: 'Deleted Elsewhere',
              date: const Value('2026-10-25'),
              createdAt: oldTime,
              updatedAt: oldTime,
              isSynced: const Value(true),
            ),
          );

      // Server permanently holds tombstone from 40 days ago (never purged!).
      final deletedAt = UtcTime.now().subtract(const Duration(days: 40));
      remote.tables['tasks'] = {
        'task-old': {
          'id': 'task-old',
          'user_id': uid,
          'title': 'Deleted Elsewhere',
          'date': '2026-10-25',
          'bucket': 'scheduled',
          'planned_week_start': null,
          'is_completed': false,
          'sort_order': 0,
          'estimated_minutes': 0,
          'priority': 0,
          'is_top_priority': false,
          'defer_count': 0,
          'created_at': UtcTime.toIso(oldTime),
          'updated_at': UtcTime.toIso(deletedAt),
          'server_updated_at': UtcTime.toIso(deletedAt),
          'deleted_at': UtcTime.toIso(deletedAt),
        },
      };

      // Device B wakes up after 45 days offline -> pulls tombstone, purges synced
      // >30d tombstone locally, and never resurrects deleted row on device or server!
      await engine.synchronize(uid);
      final liveTasks = await (db.select(db.tasks)
            ..where((t) => t.id.equals('task-old') & t.deletedAt.isNull()))
          .get();
      expect(liveTasks, isEmpty);
      expect(remote.tables['tasks']!['task-old']!['deleted_at'], isNotNull);
    });
  });
}
