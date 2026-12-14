import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/deterministic_uuid.dart';
import '../../core/utils/utc_time.dart';
import '../local/database.dart';
import '../local/database_provider.dart';
import 'auth_repository.dart';
import 'today_repository.dart';

/// Bridges Inbox operations directly onto `tasks WHERE bucket = 'inbox'`.
class InboxRepository {
  InboxRepository(
    this._db, {
    required this._todayRepository,
    this.userId = kDefaultLocalUserId,
  });

  final AppDatabase _db;
  final TodayRepository _todayRepository;
  final String userId;

  static const int maxNoteLength = 2000;

  /// Watches active Inbox tasks (`bucket = 'inbox'`, uncompleted, non-deleted).
  Stream<List<TaskItem>> watchInboxItems({bool includeArchived = false}) {
    return (_db.select(_db.tasks)
          ..where((t) {
            final base = t.userId.equals(userId) &
                t.bucket.equals('inbox') &
                t.parentTaskId.isNull() &
                t.deletedAt.isNull();
            return includeArchived ? base : (base & t.isCompleted.equals(false));
          })
          ..orderBy([
            (t) => OrderingTerm.desc(t.priority),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
        .watch();
  }

  Future<String> addInboxItem({
    required String title,
    String? projectId,
    int estimatedMinutes = 0,
    int priority = 0,
    String? note,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Inbox item title cannot be empty.');
    }
    final cleanNote = _clampNote(note);
    final id = DeterministicUuid.v4();
    final now = UtcTime.now();
    await _db.into(_db.tasks).insert(
          TasksCompanion.insert(
            id: id,
            userId: userId,
            title: trimmed,
            date: const Value(null),
            bucket: const Value('inbox'),
            plannedWeekStart: const Value(null),
            projectId: Value(projectId),
            estimatedMinutes: Value(estimatedMinutes.clamp(0, 1440)),
            priority: Value(priority.clamp(0, 3)),
            note: Value(cleanNote),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<void> updateInboxItem({
    required String id,
    String? title,
    String? projectId,
    bool clearProjectId = false,
    int? estimatedMinutes,
    int? priority,
    String? note,
    bool clearNote = false,
  }) async {
    final now = UtcTime.now();
    await (_db.update(_db.tasks)
          ..where((t) =>
              t.id.equals(id) &
              t.bucket.equals('inbox') &
              t.deletedAt.isNull()))
        .write(
      TasksCompanion(
        title: title != null && title.trim().isNotEmpty
            ? Value(title.trim())
            : const Value.absent(),
        projectId: clearProjectId
            ? const Value(null)
            : (projectId != null ? Value(projectId) : const Value.absent()),
        estimatedMinutes: estimatedMinutes != null
            ? Value(estimatedMinutes.clamp(0, 1440))
            : const Value.absent(),
        priority: priority != null
            ? Value(priority.clamp(0, 3))
            : const Value.absent(),
        note: clearNote
            ? const Value(null)
            : (note != null ? Value(_clampNote(note)) : const Value.absent()),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> softDeleteInboxItem(String id) async {
    final now = UtcTime.now();
    await _db.transaction(() async {
      await (_db.update(_db.tasks)
            ..where((t) =>
                (t.id.equals(id) | t.parentTaskId.equals(id)) &
                t.deletedAt.isNull()))
          .write(
        TasksCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    });
  }

  /// Schedules an active Inbox task (`bucket = 'inbox'`) to [targetDate] by
  /// converting it atomically into a `'scheduled'` task in `tasks`.
  /// Rejects archived, completed, or already-scheduled items.
  Future<String> scheduleToDate({
    required String inboxItemId,
    required String targetDate,
  }) async {
    final item = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(inboxItemId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (item == null || item.bucket != 'inbox' || item.isCompleted) {
      throw StateError('Inbox item does not exist or is already scheduled.');
    }

    await _todayRepository.ensureDailyLog(targetDate);
    await _todayRepository.assertDayNotFrozen(targetDate);

    final now = UtcTime.now();

    await _db.transaction(() async {
      final orderRow = await _db.customSelect(
        'SELECT COALESCE(MAX(sort_order), -1) + 1 AS next_order FROM tasks WHERE user_id = ? AND date = ? AND deleted_at IS NULL',
        variables: [
          Variable.withString(userId),
          Variable.withString(targetDate),
        ],
      ).getSingle();
      final nextOrder = orderRow.read<int>('next_order');

      await (_db.update(_db.tasks)
            ..where((t) =>
                t.id.equals(inboxItemId) &
                t.bucket.equals('inbox') &
                t.deletedAt.isNull()))
          .write(
        TasksCompanion(
          bucket: const Value('scheduled'),
          date: Value(targetDate),
          plannedWeekStart: const Value(null),
          sortOrder: Value(nextOrder),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );

      await (_db.update(_db.tasks)
            ..where((t) =>
                t.parentTaskId.equals(inboxItemId) & t.deletedAt.isNull()))
          .write(
        TasksCompanion(
          bucket: const Value('scheduled'),
          date: Value(targetDate),
          plannedWeekStart: const Value(null),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    });

    await _todayRepository.recomputeDailyStat(targetDate);
    return inboxItemId;
  }

  static String? _clampNote(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.length > maxNoteLength
        ? trimmed.substring(0, maxNoteLength)
        : trimmed;
  }
}

final inboxRepositoryProvider = Provider<InboxRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  final todayRepo = ref.watch(todayRepositoryProvider);
  return InboxRepository(
    db,
    todayRepository: todayRepo,
    userId: userId,
  );
});

final inboxItemsStreamProvider = StreamProvider<List<TaskItem>>((ref) {
  return ref.watch(inboxRepositoryProvider).watchInboxItems();
});
