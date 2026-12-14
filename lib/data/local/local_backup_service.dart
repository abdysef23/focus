import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/utc_time.dart';
import 'database.dart';

class BackupArtifacts {
  const BackupArtifacts({
    required this.jsonFilePath,
    this.sqliteCopyPath,
    this.csvFilePath,
    required this.tableCounts,
  });

  final String jsonFilePath;
  final String? sqliteCopyPath;
  final String? csvFilePath;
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
    'calendar_events',
  ];

  static const String weeklyAutoBackupPrefsKey = 'last_weekly_auto_backup_at';
  static const Duration weeklyAutoBackupInterval = Duration(days: 7);

  /// Runs an automatic weekly JSON + CSV backup when 7+ days elapsed since last
  /// auto-backup, pruning older backup sets beyond the latest 5.
  static Future<BackupArtifacts?> runWeeklyAutoBackupIfDue(
    AppDatabase db,
    SharedPreferences prefs, {
    Directory? backupDir,
    DateTime? nowOverride,
  }) async {
    final now = (nowOverride ?? UtcTime.now()).toUtc();
    final rawLast = prefs.getString(weeklyAutoBackupPrefsKey);
    if (rawLast != null && rawLast.isNotEmpty) {
      final last = DateTime.tryParse(rawLast)?.toUtc();
      if (last != null && now.difference(last) < weeklyAutoBackupInterval) {
        return null;
      }
    }
    final result = await LocalBackupService(db).createLocalBackup(
      backupDir: backupDir,
      includeCsv: true,
      prefix: 'muhasabat_weekly',
    );
    await prefs.setString(weeklyAutoBackupPrefsKey, UtcTime.toIso(now));
    return result;
  }

  /// Exports all existing tables from [_db] into a JSON file and copies the
  /// SQLite database file (when present) into [backupDir]. Optionally writes a
  /// combined human-readable CSV archive alongside it when [includeCsv] is true.
  Future<BackupArtifacts> createLocalBackup({
    Directory? backupDir,
    String? sqliteFilePath,
    String prefix = 'muhasabat_backup',
    bool includeCsv = false,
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

    String? csvFilePath;
    if (includeCsv) {
      csvFilePath = p.join(targetDir.path, '${prefix}_$stamp.csv');
      final csvContent = await _buildCsvSummary(existingTables);
      await File(csvFilePath).writeAsString(csvContent, flush: true);
    }

    await _pruneOldBackups(targetDir, prefix: prefix, keepLatest: 5);

    return BackupArtifacts(
      jsonFilePath: jsonPath,
      sqliteCopyPath: sqliteCopyPath,
      csvFilePath: csvFilePath,
      tableCounts: counts,
    );
  }

  static String _csvCell(Object? value) {
    if (value == null) return '';
    var str = value.toString();
    if (str.isNotEmpty) {
      final first = str[0];
      if (first == '=' ||
          first == '+' ||
          first == '-' ||
          first == '@' ||
          first == '\t' ||
          first == '\r') {
        str = "'$str";
      }
    }
    if (str.contains(',') ||
        str.contains('"') ||
        str.contains('\n') ||
        str.contains('\r')) {
      return '"${str.replaceAll('"', '""')}"';
    }
    return str;
  }

  Future<String> _buildCsvSummary(Set<String> existingTables) async {
    final buf = StringBuffer('\uFEFF'); // UTF-8 BOM for Excel Arabic support.
    buf.writeln('table,id,date_or_start,title_or_reason,value_or_score,updated_at,deleted_at');

    Future<void> appendRows(
      String table,
      String sql,
      List<Object?> Function(Map<String, dynamic> r) mapper,
    ) async {
      if (!existingTables.contains(table)) return;
      final rows = await _db.customSelect(sql).get();
      for (final row in rows) {
        final cols = [table, ...mapper(row.data)];
        buf.writeln(cols.map(_csvCell).join(','));
      }
    }

    await appendRows(
      'tasks',
      'SELECT id, date, title, is_completed, updated_at, deleted_at FROM tasks ORDER BY date DESC',
      (r) => [
        r['id'],
        r['date'],
        r['title'],
        r['is_completed'],
        r['updated_at'],
        r['deleted_at'],
      ],
    );
    await appendRows(
      'daily_logs',
      'SELECT id, date, highlight, productivity_score, updated_at, deleted_at FROM daily_logs ORDER BY date DESC',
      (r) => [
        r['id'],
        r['date'],
        r['highlight'] ?? '',
        r['productivity_score'],
        r['updated_at'],
        r['deleted_at'],
      ],
    );
    await appendRows(
      'pomodoro_sessions',
      'SELECT id, date, kind, actual_duration_sec, updated_at, deleted_at FROM pomodoro_sessions ORDER BY date DESC',
      (r) => [
        r['id'],
        r['date'],
        r['kind'],
        r['actual_duration_sec'],
        r['updated_at'],
        r['deleted_at'],
      ],
    );
    await appendRows(
      'time_waste_entries',
      'SELECT id, date, reason, minutes, updated_at, deleted_at FROM time_waste_entries ORDER BY date DESC',
      (r) => [
        r['id'],
        r['date'],
        r['reason'],
        r['minutes'],
        r['updated_at'],
        r['deleted_at'],
      ],
    );
    await appendRows(
      'calendar_events',
      'SELECT id, start_date, title, start_time, updated_at, deleted_at FROM calendar_events ORDER BY start_date DESC',
      (r) => [
        r['id'],
        r['start_date'],
        r['title'],
        r['start_time'],
        r['updated_at'],
        r['deleted_at'],
      ],
    );
    await appendRows(
      'challenges',
      'SELECT id, start_date, title, streak_threshold, updated_at, deleted_at FROM challenges ORDER BY start_date DESC',
      (r) => [
        r['id'],
        r['start_date'],
        r['title'],
        r['streak_threshold'],
        r['updated_at'],
        r['deleted_at'],
      ],
    );
    return buf.toString();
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
        final pairedCsv = File('$base.csv');
        if (await pairedCsv.exists()) {
          await pairedCsv.delete();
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
