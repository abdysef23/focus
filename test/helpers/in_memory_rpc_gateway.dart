import 'dart:math' as math;

import 'package:muhasabat_al_nafs/core/utils/utc_time.dart';
import 'package:muhasabat_al_nafs/data/sync/sync_service.dart';

/// Shared in-memory emulator of PostgreSQL `sync_push_batch` and
/// `sync_pull_delta` RPCs for deterministic offline/multi-device unit tests.
class InMemoryRpcSyncGateway implements RemoteSyncGateway {
  InMemoryRpcSyncGateway({
    this.authenticatedUserId,
    this.serverSchemaVersion = 5,
    this.pullPageSize = 500,
    this.pullGlobalCap = 1500,
    this.onBeforePush,
  });

  /// When set, forces server-side `auth.uid()` binding onto every pushed row
  /// (ignoring any client-supplied `user_id`) and scopes pulls to this UID.
  String? authenticatedUserId;
  int serverSchemaVersion;
  int pullPageSize;
  int pullGlobalCap;
  Future<void> Function(Map<String, List<Map<String, dynamic>>> payload)?
      onBeforePush;

  int requestCount = 0;
  int deleteOldTombstonesCalls = 0;
  final List<String> pushedTables = [];
  final List<int> pushBatchSizes = [];
  final List<int> pullPageSizes = [];
  final Map<String, Map<String, Map<String, dynamic>>> tables = {};
  int _tick = 0;

  DateTime _nextClockTimestamp() {
    _tick++;
    return DateTime.utc(2026, 12, 11, 12, 0, 0)
        .add(Duration(milliseconds: _tick * 10));
  }

  void _requireMatchingSchema(int clientSchemaVersion) {
    if (clientSchemaVersion != serverSchemaVersion) {
      throw SyncSchemaOutdatedException(
        serverVersion: serverSchemaVersion,
        clientVersion: clientSchemaVersion,
      );
    }
  }

  @override
  Future<int?> fetchServerSchemaVersion() async {
    requestCount++;
    return serverSchemaVersion;
  }

  @override
  Future<Map<String, dynamic>> syncPushBatch({
    required int clientSchemaVersion,
    required Map<String, List<Map<String, dynamic>>> payload,
  }) async {
    requestCount++;
    _requireMatchingSchema(clientSchemaVersion);

    final totalRows =
        payload.values.fold<int>(0, (sum, list) => sum + list.length);
    if (totalRows > 0) {
      pushBatchSizes.add(totalRows);
    }

    if (onBeforePush != null) {
      await onBeforePush!(payload);
    }

    final applied = <Map<String, dynamic>>[];
    final rejected = <Map<String, dynamic>>[];
    final conflicts = <Map<String, dynamic>>[];

    for (final table in SyncEngine.syncTableOrder) {
      final rows = payload[table];
      if (rows == null || rows.isEmpty) continue;
      pushedTables.add(table);
      final store = tables.putIfAbsent(table, () => {});

      for (final raw in rows) {
        final copy = Map<String, dynamic>.from(raw);
        final id = copy['id'] as String;
        if (authenticatedUserId != null) {
          copy['user_id'] = authenticatedUserId!;
        }
        final clientUpdated = UtcTime.fromIso(copy['updated_at'] as String);
        final existing = store[id];

        if (table == 'daily_logs') {
          final baseRaw =
              copy['base_server_updated_at'] ?? copy['server_updated_at'];
          final baseSrv =
              baseRaw != null ? UtcTime.fromIso(baseRaw as String) : null;
          copy.remove('base_server_updated_at');

          if (existing != null) {
            final existingSrv =
                UtcTime.fromIso(existing['server_updated_at'] as String);
            final existingNotes = existing['notes_text'] as String? ?? '';
            final clientNotes = copy['notes_text'] as String? ?? '';
            if ((baseSrv == null || !existingSrv.isAtSameMomentAs(baseSrv)) &&
                existingNotes != clientNotes) {
              conflicts.add({
                'table': 'daily_logs',
                'id': id,
                'server_row': Map<String, dynamic>.from(existing),
              });
              continue;
            }
            final existingUpdated =
                UtcTime.fromIso(existing['updated_at'] as String);
            if (existingUpdated.isAfter(clientUpdated)) {
              rejected.add({
                'table': 'daily_logs',
                'id': id,
                'reason': 'stale_updated_at',
                'server_row': Map<String, dynamic>.from(existing),
              });
              continue;
            }
          }
        } else if (table == 'pomodoro_sessions') {
          if (existing != null) {
            final existingDeleted = existing['deleted_at'];
            final clientDeleted = copy['deleted_at'];
            final sameImmutable = existing['started_at'] == copy['started_at'] &&
                existing['ended_at'] == copy['ended_at'] &&
                existing['duration_sec'] == copy['duration_sec'] &&
                existing['planned_duration_sec'] ==
                    copy['planned_duration_sec'] &&
                existing['actual_duration_sec'] ==
                    copy['actual_duration_sec'] &&
                existing['mode'] == copy['mode'] &&
                existing['kind'] == copy['kind'] &&
                existing['date'] == copy['date'];

            if (sameImmutable &&
                existingDeleted == null &&
                clientDeleted != null) {
              final nextSrv = _nextClockTimestamp().toIso8601String();
              existing['deleted_at'] = clientDeleted;
              existing['updated_at'] = copy['updated_at'];
              existing['server_updated_at'] = nextSrv;
              applied.add({
                'table': table,
                'id': id,
                'updated_at': copy['updated_at'],
                'server_updated_at': nextSrv,
              });
            } else {
              rejected.add({
                'table': 'pomodoro_sessions',
                'id': id,
                'reason': existingDeleted != null && clientDeleted == null
                    ? 'append_only_no_resurrect'
                    : 'append_only_immutable',
                'server_row': Map<String, dynamic>.from(existing),
              });
            }
            continue;
          }
        } else if (existing != null) {
          final existingUpdated =
              UtcTime.fromIso(existing['updated_at'] as String);
          if (existingUpdated.isAfter(clientUpdated)) {
            rejected.add({
              'table': table,
              'id': id,
              'reason': 'stale_updated_at',
              'server_row': Map<String, dynamic>.from(existing),
            });
            continue;
          }
        }

        final nextSrv = _nextClockTimestamp().toIso8601String();
        copy['server_updated_at'] = nextSrv;
        store[id] = copy;
        applied.add({
          'table': table,
          'id': id,
          'updated_at': copy['updated_at'],
          'server_updated_at': nextSrv,
        });
      }
    }

    return {
      'applied': applied,
      'rejected': rejected,
      'conflicts': conflicts,
    };
  }

  @override
  Future<Map<String, dynamic>> syncPullDelta({
    required int clientSchemaVersion,
    required Map<String, dynamic> cursors,
  }) async {
    requestCount++;
    _requireMatchingSchema(clientSchemaVersion);

    var remaining = pullGlobalCap;
    final rowsOut = <String, dynamic>{};
    final hasMoreOut = <String, dynamic>{};
    final nextCursors = <String, dynamic>{};

    for (final table in SyncEngine.syncTableOrder) {
      if (remaining <= 0) {
        rowsOut[table] = <Map<String, dynamic>>[];
        hasMoreOut[table] = true;
        continue;
      }

      final limit = math.min(pullPageSize, remaining);
      final rawCursor = cursors[table];
      DateTime? cursorTs;
      String? cursorId;
      var strictKeyset = false;
      if (rawCursor is Map) {
        final tsStr = rawCursor['ts'] as String?;
        if (tsStr != null && tsStr.isNotEmpty) {
          cursorTs = UtcTime.fromIso(tsStr);
        }
        cursorId = rawCursor['id'] as String?;
        strictKeyset = rawCursor['strict_keyset'] == true;
      }

      final store = tables[table] ?? const <String, Map<String, dynamic>>{};
      final windowStart = cursorTs == null
          ? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)
          : cursorTs.subtract(const Duration(minutes: 2));

      final matching = store.values.where((r) {
        if (authenticatedUserId != null &&
            r['user_id'] != authenticatedUserId) {
          return false;
        }
        final srv = UtcTime.fromIso(r['server_updated_at'] as String);
        if (strictKeyset && cursorTs != null && cursorId != null) {
          if (srv.isAfter(cursorTs)) return true;
          if (srv.isAtSameMomentAs(cursorTs)) {
            return (r['id'] as String).compareTo(cursorId) > 0;
          }
          return false;
        }
        return !srv.isBefore(windowStart);
      }).toList()
        ..sort((a, b) {
          final tsA = UtcTime.fromIso(a['server_updated_at'] as String);
          final tsB = UtcTime.fromIso(b['server_updated_at'] as String);
          final cmp = tsA.compareTo(tsB);
          if (cmp != 0) return cmp;
          return (a['id'] as String).compareTo(b['id'] as String);
        });

      final hasMore = matching.length > limit;
      final page = matching
          .take(limit)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      if (page.isNotEmpty) {
        pullPageSizes.add(page.length);
      }

      rowsOut[table] = page;
      hasMoreOut[table] = hasMore;

      if (page.isNotEmpty) {
        final last = page.last;
        nextCursors[table] = {
          'ts': last['server_updated_at'],
          'id': last['id'],
          if (hasMore) 'strict_keyset': true,
        };
      }
      remaining -= page.length;
    }

    return {
      'rows': rowsOut,
      'has_more': hasMoreOut,
      'next_cursors': nextCursors,
    };
  }
}
