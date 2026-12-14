import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'package:muhasabat_al_nafs/core/l10n/locale_provider.dart';
import 'package:muhasabat_al_nafs/core/theme/design_directions.dart';
import 'package:muhasabat_al_nafs/core/utils/deterministic_uuid.dart';
import 'package:muhasabat_al_nafs/core/utils/utc_time.dart';
import 'package:muhasabat_al_nafs/data/local/database.dart';
import 'package:muhasabat_al_nafs/data/local/database_provider.dart';
import 'package:muhasabat_al_nafs/data/local/local_backup_service.dart';
import 'package:muhasabat_al_nafs/data/local/pre_migration_safety.dart';
import 'package:muhasabat_al_nafs/data/repositories/analytics_repository.dart';
import 'package:muhasabat_al_nafs/data/repositories/today_repository.dart';
import 'package:muhasabat_al_nafs/data/sync/sync_service.dart';
import 'package:muhasabat_al_nafs/features/analytics/analytics_screen.dart';
import 'package:muhasabat_al_nafs/features/timer/timer_controller.dart';
import 'package:muhasabat_al_nafs/l10n/app_localizations.dart';
import 'package:muhasabat_al_nafs/main.dart';

import 'generated_migrations/schema.dart';
import 'helpers/in_memory_rpc_gateway.dart';

typedef _TrackingRemoteGateway5D0 = InMemoryRpcSyncGateway;

class _CountingHeatmapAnalyticsRepo extends AnalyticsRepository {
  _CountingHeatmapAnalyticsRepo(super.db, {required super.userId});

  int loadPeriodCalls = 0;
  int loadHeatmapCalls = 0;

  @override
  Future<PeriodAnalyticsData> loadPeriodAnalytics({
    required String startDate,
    required String endDate,
    required String todayDate,
  }) {
    loadPeriodCalls++;
    return super.loadPeriodAnalytics(
      startDate: startDate,
      endDate: endDate,
      todayDate: todayDate,
    );
  }

  @override
  Future<Map<String, AnalyticsDayPoint>> loadYearlyHeatmap(String todayDate) {
    loadHeatmapCalls++;
    return super.loadYearlyHeatmap(todayDate);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('5D-0 — SchemaVerifier, Pre-Open Backup & Error Retry Gate', () {
    test('SchemaVerifier validates dumped Drift v5 schema cleanly', () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final conn = await verifier.startAt(5);
      final db = AppDatabase(conn);
      addTearDown(db.close);

      await verifier.migrateAndValidate(db, 5);
      expect(db.schemaVersion, 5);
    });

    test(
        'PreMigrationSafety backs up v3 SQLite BEFORE opening Drift & throws loudly on failure',
        () async {
      final tmpDir = await Directory.systemTemp.createTemp('phase5d0_pre_');
      addTearDown(() => tmpDir.delete(recursive: true));
      final dbPath = p.join(tmpDir.path, 'legacy_v3.sqlite');

      // Seed real v4 DB then rewind to v3 state on disk.
      final seedDb = AppDatabase(NativeDatabase(File(dbPath)));
      await TodayRepository(seedDb).addTask(
        date: '2026-12-11',
        title: 'Pre-Upgrade Critical Task',
      );
      await seedDb.close();

      final raw = sqlite.sqlite3.open(dbPath);
      raw.execute('DROP TABLE IF EXISTS calendar_events;');
      raw.execute('PRAGMA user_version = 3;');
      raw.close();

      expect(PreMigrationSafety.readSqliteUserVersion(dbPath), 3);

      // 1) Failing backupDir (file blocking path) MUST throw (no silent catch).
      final blockingFile = File(p.join(tmpDir.path, 'blocked_dir'));
      await blockingFile.writeAsString('not a directory');
      await expectLater(
        () => PreMigrationSafety.ensureBackupBeforeOpen(
          targetSchemaVersion: 4,
          sqliteFilePath: dbPath,
          backupDir: Directory(blockingFile.path),
        ),
        throwsA(isA<Object>()),
      );
      // Confirm DB was NEVER upgraded on failure!
      expect(PreMigrationSafety.readSqliteUserVersion(dbPath), 3);

      // 2) Valid backupDir creates .sqlite + .json.gz BEFORE Drift ever opens it.
      final backupDir = Directory(p.join(tmpDir.path, 'backups'));
      final artifacts = await PreMigrationSafety.ensureBackupBeforeOpen(
        targetSchemaVersion: 4,
        sqliteFilePath: dbPath,
        backupDir: backupDir,
      );
      expect(artifacts, isNotNull);
      expect(File(artifacts!.sqliteCopyPath!).existsSync(), isTrue);
      expect(File(artifacts.jsonFilePath).existsSync(), isTrue);
      final decoded = jsonDecode(
        utf8.decode(gzip.decode(File(artifacts.jsonFilePath).readAsBytesSync())),
      ) as Map<String, dynamic>;
      expect((decoded['tasks'] as List).length, 1);
      // Still v3 because PreMigrationSafety operates strictly BEFORE Drift opens.
      expect(PreMigrationSafety.readSqliteUserVersion(dbPath), 3);
    });

    testWidgets(
        'MuhasabatApp halts DB init when backup fails and recovers on Retry button',
        (tester) async {
      SharedPreferences.setMockInitialValues({'onboarding_completed': true});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      var dbCreated = false;
      var shouldFail = true;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            initialPreMigrationStateProvider.overrideWithValue(
              AsyncError<BackupArtifacts?>(
                const FileSystemException('Disk full'),
                StackTrace.current,
              ),
            ),
            preMigrationSafetyRunnerProvider.overrideWithValue(() async {
              if (shouldFail) {
                throw const FileSystemException('Disk full');
              }
              return null;
            }),
            appDatabaseProvider.overrideWith((ref) {
              dbCreated = true;
              ref.onDispose(db.close);
              return db;
            }),
          ],
          child: const MuhasabatApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Halts opening Drift and renders clear Arabic error screen with Retry.
      expect(dbCreated, isFalse);
      expect(find.textContaining('Disk full'), findsOneWidget);
      expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);

      // User taps Retry after issue clears -> DB initializes and enters app!
      shouldFail = false;
      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pumpAndSettle();

      expect(dbCreated, isTrue);
      expect(find.textContaining('Disk full'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });
  });

  group('5D-0 — Sync DailyLog deleted_at LWW & Server Tombstone Policy', () {
    test(
        '_mergeRemoteDailyLog protects newer local row from older remote deleted_at & never deletes server tombstones',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final gateway = _TrackingRemoteGateway5D0();

      const userId = 'user-5d0-sync';
      final logId = DeterministicUuid.forDailyLog(
        userId: userId,
        date: '2026-12-11',
      );
      final olderUtc = DateTime.utc(2026, 12, 11, 8, 0);
      final newerUtc = DateTime.utc(2026, 12, 11, 14, 0);

      // Local row has newer unsynced score & is NOT deleted.
      await db.into(db.dailyLogs).insert(
            DailyLogsCompanion.insert(
              id: logId,
              userId: userId,
              date: '2026-12-11',
              productivityScore: const Value(9),
              createdAt: olderUtc,
              updatedAt: newerUtc,
              deletedAt: const Value(null),
              isSynced: const Value(false),
            ),
          );

      // Remote has an older tombstone deletion for the same daily_log.
      gateway.tables['daily_logs'] = {
        logId: {
          'id': logId,
          'user_id': userId,
          'date': '2026-12-11',
          'productivity_score': 5,
          'anti_waste_score': 5,
          'notes_text': '',
          'extracted_tags': <String>[],
          'highlight': null,
          'day_type': 'normal',
          'sleep_hours': null,
          'energy_level': null,
          'closed_at': null,
          'created_at': UtcTime.toIso(olderUtc),
          'updated_at': UtcTime.toIso(olderUtc),
          'server_updated_at': UtcTime.toIso(newerUtc),
          'deleted_at': UtcTime.toIso(olderUtc),
        },
      };

      // Also plant a >40d local synced tombstone to exercise tombstone cleanup.
      final oldTombUtc = UtcTime.now().subtract(const Duration(days: 45));
      await db.into(db.projects).insert(
            ProjectsCompanion.insert(
              id: 'proj-old-tomb',
              userId: userId,
              name: 'Old Deleted',
              createdAt: oldTombUtc,
              updatedAt: oldTombUtc,
              deletedAt: Value(oldTombUtc),
              isSynced: const Value(true),
            ),
          );

      final engine = SyncEngine(db: db, prefs: prefs, remote: gateway);
      await engine.synchronize(userId);

      // 1) Local live row must NOT have been hidden by older remote deleted_at.
      final logAfter = await (db.select(db.dailyLogs)
            ..where((t) => t.id.equals(logId)))
          .getSingle();
      expect(logAfter.deletedAt, isNull);
      expect(logAfter.productivityScore, 9);

      // 2) Server tombstones must NEVER be deleted via deleteOldTombstones().
      expect(gateway.deleteOldTombstonesCalls, 0);
    });
  });

  group('5D-0 — Reactive Query Storm Prevention & Heatmap Split', () {
    test(
        'notes_text save triggers zero watchCurrentStreak / analyticsDataVersion storms',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();
      final repo = TodayRepository(db, userId: kDefaultLocalUserId);
      const today = '2026-12-11';

      await repo.saveDailyCheckIn(
        date: today,
        productivityScore: 8,
        antiWasteScore: 8,
      );

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      var streakEmissions = 0;
      var sigEmissions = 0;

      final streakSub = repo.watchCurrentStreak(today).listen((_) {
        streakEmissions++;
      });
      addTearDown(streakSub.cancel);

      final analyticsSub =
          container.listen(analyticsDataVersionProvider, (_, next) {
        if (next.hasValue) sigEmissions++;
      }, fireImmediately: true);
      addTearDown(analyticsSub.close);

      await Future<void>.delayed(const Duration(milliseconds: 50));
      final initialStreakCount = streakEmissions;
      final initialSigCount = sigEmissions;
      expect(initialStreakCount, 1);
      expect(initialSigCount, 1);

      // Save notes_text repeatedly -> must NOT re-emit streak or analytics!
      await repo.updateNotes(date: today, notesText: '1. First note #study');
      await repo.updateNotes(
        date: today,
        notesText: '1. First note #study\n2. Second note',
      );
      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(streakEmissions, initialStreakCount);
      expect(sigEmissions, initialSigCount);

      // Changing productivityScore SHOULD refresh both!
      await repo.saveDailyCheckIn(date: today, productivityScore: 10);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(sigEmissions, greaterThan(initialSigCount));
    });

    testWidgets(
        'Switching Analytics period keeps yearlyHeatmapProvider cached without reloading 182 days',
        (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final prefs = await SharedPreferences.getInstance();
      final countingRepo =
          _CountingHeatmapAnalyticsRepo(db, userId: kDefaultLocalUserId);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            sharedPreferencesProvider.overrideWithValue(prefs),
            analyticsRepositoryProvider.overrideWithValue(countingRepo),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            theme: kDesignDirections[0].buildTheme(Brightness.light),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: AnalyticsScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(countingRepo.loadHeatmapCalls, 1);
      expect(countingRepo.loadPeriodCalls, 1);

      // Switch Week -> Month (SegmentedButton label "Month").
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();

      expect(countingRepo.loadPeriodCalls, 2);
      // 182-day heatmap was NOT re-queried on period switch!
      expect(countingRepo.loadHeatmapCalls, 1);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(db.close);
    });
  });

  group('5D-0 — TimerController Initialization Race Guard & Cleanup', () {
    test(
        'start() waits for ready and startup initialization never clobbers early user start',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final prefs = await SharedPreferences.getInstance();
      await TodayRepository(db).updateSettings(pomodoroFocusMin: 45);

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      // Immediately trigger start() right after container read (race condition).
      final ctrl = container.read(timerControllerProvider.notifier);
      await ctrl.start(plannedMinutes: 30);

      final st = container.read(timerControllerProvider);
      expect(st.status, TimerStatus.running);
      expect(st.plannedMinutes, 30);
    });

    test('Empty legacy text files part1_logic.txt & part2_ui.txt are removed',
        () {
      expect(File('lib/features/part1_logic.txt').existsSync(), isFalse);
      expect(File('lib/features/part2_ui.txt').existsSync(), isFalse);
    });
  });
}
