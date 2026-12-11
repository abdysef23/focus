import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/utils/utc_time.dart';
import 'database.dart';

class BackupArtifacts {
  const BackupArtifacts({
    required this.jsonFilePath,
    this.sqliteCopyPath,
    required this.tableCounts,
  });

  final String jsonFilePath;
  final String? sqliteCopyPath;
  final Map<String, int> tableCounts;
}

/// Creates local JSON + SQLite file backups before migrations or on user demand.
class LocalBackupService {
  const LocalBackupService(this._db);

  final AppDatabase _db;

  static const List<String> _knownTables = [
    'settings',
    'daily_logs',
    'recurring_tasks',
    'tasks',
    'challenges',
    'challenge_logs',
    'weekly_reviews',
    'pomodoro_sessions',
    'time_waste_entries',
    'blocked_apps',
    'daily_stats',
    'projects',
    'inbox_items',
    'active_timers',
  ];

  /// Exports all existing tables from [_db] into a JSON file and copies the
  /// SQLite database file (when present) into [backupDir].
  Future<BackupArtifacts> createLocalBackup({
    Directory? backupDir,
    String? sqliteFilePath,
    String prefix = 'muhasabat_backup',
  }) async {
    final targetDir = backupDir ?? await _defaultBackupDirectory();
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final stamp = UtcTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');

    // Discover which tables currently exist so this works cleanly on v1 or v2.
    final existingRows = await _db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table'",
        )
        .get();
    final existingTables = {
      for (final row in existingRows) row.read<String>('name'),
    };

    final payload = <String, dynamic>{
      'exported_at_utc': UtcTime.toIso(UtcTime.now()),
      'schema_version': _db.schemaVersion,
    };
    final counts = <String, int>{};

    for (final table in _knownTables) {
      if (!existingTables.contains(table)) continue;
      final rows = await _db.customSelect('SELECT * FROM $table').get();
      final data = [for (final r in rows) r.data];
      payload[table] = data;
      counts[table] = data.length;
    }

    final jsonString = const JsonEncoder.withIndent('  ').convert(payload);
    final gzipBytes = gzip.encode(utf8.encode(jsonString));
    final jsonPath = p.join(targetDir.path, '${prefix}_$stamp.json.gz');
    await File(jsonPath).writeAsBytes(gzipBytes, flush: true);

    String? sqliteCopyPath;
    final resolvedSqlitePath = sqliteFilePath ?? await _findDefaultSqlitePath();
    if (resolvedSqlitePath != null) {
      final src = File(resolvedSqlitePath);
      if (await src.exists()) {
        try {
          await _db.customStatement('PRAGMA wal_checkpoint(TRUNCATE);');
        } catch (_) {
          // Ignore on non-WAL or read-only executors.
        }
        sqliteCopyPath = p.join(targetDir.path, '${prefix}_$stamp.sqlite');
        await src.copy(sqliteCopyPath);
      }
    }

    await _pruneOldBackups(targetDir, prefix: prefix, keepLatest: 5);

    return BackupArtifacts(
      jsonFilePath: jsonPath,
      sqliteCopyPath: sqliteCopyPath,
      tableCounts: counts,
    );
  }

  /// Keeps only the [keepLatest] most recent backup sets for [prefix].
  Future<void> _pruneOldBackups(
    Directory targetDir, {
    required String prefix,
    required int keepLatest,
  }) async {
    try {
      final entries = await targetDir.list().toList();
      final jsonFiles = entries
          .whereType<File>()
          .where((f) {
            final name = p.basename(f.path);
            return name.startsWith('${prefix}_') &&
                (name.endsWith('.json.gz') || name.endsWith('.json'));
          })
          .toList()
        ..sort((a, b) => b.path.compareTo(a.path));

      if (jsonFiles.length <= keepLatest) return;

      for (final oldFile in jsonFiles.sublist(keepLatest)) {
        await oldFile.delete();
        final base = oldFile.path
            .replaceFirst(RegExp(r'\.json\.gz$'), '')
            .replaceFirst(RegExp(r'\.json$'), '');
        final pairedSqlite = File('$base.sqlite');
        if (await pairedSqlite.exists()) {
          await pairedSqlite.delete();
        }
      }
    } catch (_) {
      // Non-fatal pruning error.
    }
  }

  static Future<Directory> _defaultBackupDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory(p.join(docs.path, 'muhasabat_backups'));
  }

  static Future<String?> _findDefaultSqlitePath() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final candidate = p.join(docs.path, 'muhasabat_al_nafs.sqlite');
      if (await File(candidate).exists()) return candidate;
      final support = await getApplicationSupportDirectory();
      final supportCandidate = p.join(support.path, 'muhasabat_al_nafs.sqlite');
      if (await File(supportCandidate).exists()) return supportCandidate;
    } catch (_) {
      // Ignore in test environments without platform channels.
    }
    return null;
  }
}
