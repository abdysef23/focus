import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../../core/utils/utc_time.dart';
import 'database.dart';
import 'local_backup_service.dart';

/// Checks `PRAGMA user_version` and creates a verified local backup BEFORE
/// Drift opens or runs `onUpgrade`, failing loudly on any error.
class PreMigrationSafety {
  const PreMigrationSafety._();

  static Future<String?> findDefaultSqlitePath() async {
    final docs = await getApplicationDocumentsDirectory();
    final docsCandidate = p.join(docs.path, 'muhasabat_al_nafs.sqlite');
    if (await File(docsCandidate).exists()) return docsCandidate;
    final support = await getApplicationSupportDirectory();
    final supportCandidate = p.join(support.path, 'muhasabat_al_nafs.sqlite');
    if (await File(supportCandidate).exists()) return supportCandidate;
    return null;
  }

  static Future<Directory> defaultBackupDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory(p.join(docs.path, 'muhasabat_backups'));
  }

  /// Reads SQLite `PRAGMA user_version` directly without opening Drift.
  static int readSqliteUserVersion(String sqlitePath) {
    final db = sqlite.sqlite3.open(sqlitePath, mode: sqlite.OpenMode.readOnly);
    try {
      final result = db.select('PRAGMA user_version;');
      if (result.isEmpty) return 0;
      return (result.first['user_version'] as num?)?.toInt() ?? 0;
    } finally {
      db.close();
    }
  }

  /// Ensures a raw SQLite copy + compressed JSON snapshot exists BEFORE Drift
  /// opens [sqliteFilePath] if `0 < PRAGMA user_version < targetSchemaVersion`.
  ///
  /// Throws on any I/O or SQLite error (never swallows exceptions silently).
  static Future<BackupArtifacts?> ensureBackupBeforeOpen({
    int targetSchemaVersion = AppDatabase.currentSchemaVersion,
    String? sqliteFilePath,
    Directory? backupDir,
  }) async {
    final resolvedPath = sqliteFilePath ?? await findDefaultSqlitePath();
    if (resolvedPath == null) return null;

    final dbFile = File(resolvedPath);
    if (!await dbFile.exists()) return null;

    final currentVersion = readSqliteUserVersion(resolvedPath);
    if (currentVersion <= 0 || currentVersion >= targetSchemaVersion) {
      return null;
    }

    final targetDir = backupDir ?? await defaultBackupDirectory();
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final stamp = UtcTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final prefix = 'pre_upgrade_v${currentVersion}_to_v$targetSchemaVersion';
    final sqliteCopyPath = p.join(targetDir.path, '${prefix}_$stamp.sqlite');
    final jsonPath = p.join(targetDir.path, '${prefix}_$stamp.json.gz');

    // Open raw sqlite3 directly (no Drift) to export JSON and checkpoint/copy.
    final rawDb = sqlite.sqlite3.open(resolvedPath);
    final payload = <String, dynamic>{
      'exported_at_utc': UtcTime.toIso(UtcTime.now()),
      'schema_version': currentVersion,
    };
    final counts = <String, int>{};

    try {
      final walFile = File('$resolvedPath-wal');
      if (await walFile.exists()) {
        rawDb.execute('PRAGMA wal_checkpoint(TRUNCATE);');
      }

      final tableRows = rawDb.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
      );
      final existingTables = [
        for (final row in tableRows) row['name'] as String,
      ];

      for (final table in existingTables) {
        final rows = rawDb.select('SELECT * FROM "$table"');
        final list = <Map<String, dynamic>>[
          for (final r in rows)
            {
              for (final col in rows.columnNames) col: r[col],
            },
        ];
        payload[table] = list;
        counts[table] = list.length;
      }
    } finally {
      rawDb.close();
    }

    final jsonString = const JsonEncoder.withIndent('  ').convert(payload);
    final gzipBytes = gzip.encode(utf8.encode(jsonString));
    await File(jsonPath).writeAsBytes(gzipBytes, flush: true);
    await dbFile.copy(sqliteCopyPath);

    final verifyDb =
        sqlite.sqlite3.open(sqliteCopyPath, mode: sqlite.OpenMode.readOnly);
    try {
      final qc = verifyDb.select('PRAGMA quick_check;');
      final status = qc.isNotEmpty
          ? (qc.first['quick_check']?.toString() ??
              (qc.first.values.isNotEmpty
                  ? qc.first.values.first?.toString() ?? ''
                  : ''))
          : '';
      if (status.toLowerCase() != 'ok') {
        throw StateError('Backup SQLite integrity check failed: $status');
      }
    } finally {
      verifyDb.close();
    }

    return BackupArtifacts(
      jsonFilePath: jsonPath,
      sqliteCopyPath: sqliteCopyPath,
      tableCounts: counts,
    );
  }
}

typedef PreMigrationCheckRunner = Future<BackupArtifacts?> Function();

final preMigrationSafetyRunnerProvider =
    Provider<PreMigrationCheckRunner>((ref) {
  return () => PreMigrationSafety.ensureBackupBeforeOpen(
        targetSchemaVersion: AppDatabase.currentSchemaVersion,
      );
});

/// Initial pre-migration gate result computed synchronously before `runApp`
/// inside `main()`. Defaults to `AsyncData(null)` in widget tests unless
/// explicitly overridden to simulate startup failure.
final initialPreMigrationStateProvider =
    Provider<AsyncValue<BackupArtifacts?>>(
  (ref) => const AsyncData<BackupArtifacts?>(null),
);

class PreMigrationGateController
    extends Notifier<AsyncValue<BackupArtifacts?>> {
  @override
  AsyncValue<BackupArtifacts?> build() {
    return ref.watch(initialPreMigrationStateProvider);
  }

  Future<void> retry() async {
    state = const AsyncLoading<BackupArtifacts?>();
    try {
      final result = await ref.read(preMigrationSafetyRunnerProvider)();
      if (!ref.mounted) return;
      state = AsyncData<BackupArtifacts?>(result);
    } catch (err, st) {
      if (!ref.mounted) return;
      state = AsyncError<BackupArtifacts?>(err, st);
    }
  }
}

final preMigrationSafetyProvider = NotifierProvider<PreMigrationGateController,
    AsyncValue<BackupArtifacts?>>(
  PreMigrationGateController.new,
);
