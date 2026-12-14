import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/deterministic_uuid.dart';
import '../../core/utils/logical_date.dart';
import '../../core/utils/pomodoro_math.dart';
import '../../core/utils/utc_time.dart';
import '../local/database.dart';
import '../local/database_provider.dart';
import 'auth_repository.dart';
import 'today_repository.dart';

class PomodoroRepository {
  PomodoroRepository(
    this._db, {
    required this._todayRepository,
    this.userId = kDefaultLocalUserId,
  });

  final AppDatabase _db;
  final TodayRepository _todayRepository;
  final String userId;

  static const String activeTimerRowId = 'current';

  Future<ActiveTimer?> loadActiveTimer() {
    return (_db.select(_db.activeTimers)
          ..where((t) =>
              t.id.equals(activeTimerRowId) & t.userId.equals(userId)))
        .getSingleOrNull();
  }

  Future<void> upsertActiveTimer({
    required String sessionId,
    required String logicalDate,
    String? taskId,
    String? projectId,
    required String mode,
    String phase = 'focus',
    required int plannedDurationSec,
    required DateTime startedAtUtc,
    DateTime? pausedAtUtc,
    required int accumulatedPausedSec,
  }) async {
    await _db.into(_db.activeTimers).insertOnConflictUpdate(
          ActiveTimersCompanion.insert(
            id: const Value(activeTimerRowId),
            userId: userId,
            sessionId: sessionId,
            logicalDate: logicalDate,
            taskId: Value(taskId),
            projectId: Value(projectId),
            mode: Value(mode),
            phase: Value(phase),
            plannedDurationSec: Value(plannedDurationSec),
            startedAt: startedAtUtc.toUtc(),
            pausedAt: Value(pausedAtUtc?.toUtc()),
            accumulatedPausedSec: Value(accumulatedPausedSec),
          ),
        );
  }

  Future<void> clearActiveTimer() async {
    await (_db.delete(_db.activeTimers)
          ..where((t) => t.id.equals(activeTimerRowId)))
        .go();
  }

  Stream<List<PomodoroSession>> watchDayFocusSessions(String date) {
    return (_db.select(_db.pomodoroSessions)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.kind.equals('focus') &
              t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
        .watch();
  }

  Future<String> saveFocusSession({
    String? sessionId,
    required String logicalDate,
    required DateTime startedAtUtc,
    required DateTime endedAtUtc,
    required String mode,
    required int plannedDurationSec,
    required int actualDurationSec,
    required bool completed,
    required bool wasInterrupted,
    required bool isManual,
    String kind = 'focus',
    String? taskId,
    String? projectId,
  }) async {
    await _todayRepository.ensureDailyLog(logicalDate);

    // Resolve project_id from task if not explicitly provided and promote
    // unscheduled tasks (`inbox` / `someday` / `this_week`) on focus sessions.
    var resolvedProjectId = projectId;
    if (taskId != null) {
      final task = await (_db.select(_db.tasks)
            ..where((t) => t.id.equals(taskId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (task != null) {
        resolvedProjectId ??= task.projectId;
        if (kind == 'focus' &&
            (task.bucket != 'scheduled' || task.date == null)) {
          final todayLogical = await _todayRepository.computeLogicalToday();
          if (logicalDate == todayLogical) {
            try {
              await _todayRepository.promoteUnscheduledTaskToToday(
                taskId: taskId,
                todayDate: logicalDate,
              );
            } on FrozenDayException {
              // Session still saves safely when today is already frozen.
            }
          }
        }
      }
    }

    final id = sessionId ?? DeterministicUuid.v4();
    final now = UtcTime.now();
    final safeActual = actualDurationSec < 0 ? 0 : actualDurationSec;
    final safePlanned = plannedDurationSec < 0 ? 0 : plannedDurationSec;

    final existing = await (_db.select(_db.pomodoroSessions)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();

    if (existing != null) {
      await (_db.update(_db.pomodoroSessions)..where((t) => t.id.equals(id)))
          .write(
        PomodoroSessionsCompanion(
          date: Value(logicalDate),
          startedAt: Value(startedAtUtc.toUtc()),
          endedAt: Value(endedAtUtc.toUtc()),
          durationSec: Value(safeActual),
          kind: Value(kind),
          taskId: Value(taskId),
          completed: Value(completed && !wasInterrupted),
          projectId: Value(resolvedProjectId),
          mode: Value(mode),
          plannedDurationSec: Value(safePlanned),
          actualDurationSec: Value(safeActual),
          wasInterrupted: Value(wasInterrupted),
          isManual: Value(isManual),
          deletedAt: const Value(null),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    } else {
      await _db.into(_db.pomodoroSessions).insert(
            PomodoroSessionsCompanion.insert(
              id: id,
              userId: userId,
              date: logicalDate,
              startedAt: startedAtUtc.toUtc(),
              endedAt: Value(endedAtUtc.toUtc()),
              durationSec: Value(safeActual),
              kind: Value(kind),
              taskId: Value(taskId),
              completed: Value(completed && !wasInterrupted),
              projectId: Value(resolvedProjectId),
              mode: Value(mode),
              plannedDurationSec: Value(safePlanned),
              actualDurationSec: Value(safeActual),
              wasInterrupted: Value(wasInterrupted),
              isManual: Value(isManual),
              createdAt: now,
              updatedAt: now,
              isSynced: const Value(false),
            ),
          );
    }

    if (kind == 'focus') {
      await _todayRepository.recomputeDailyStat(logicalDate);
    }
    return id;
  }

  /// Adds a manual focus session (`is_manual = true`) for users who forgot to
  /// run the timer.
  Future<String> addManualSession({
    required int durationMinutes,
    required DateTime startedAtLocal,
    String? taskId,
    String? projectId,
    int? dayCutoffHour,
  }) async {
    if (durationMinutes <= 0 || durationMinutes > 720) {
      throw ArgumentError('Duration must be between 1 and 720 minutes.');
    }
    if (startedAtLocal.isAfter(DateTime.now().add(const Duration(minutes: 5)))) {
      throw ArgumentError('Manual session cannot start in the future.');
    }
    final cutoff =
        dayCutoffHour ?? (await _todayRepository.ensureSettings()).dayCutoffHour;
    final logicalDate = LogicalDate.computeLogicalDate(startedAtLocal, cutoff);
    final startedUtc = startedAtLocal.toUtc();
    final durationSec = durationMinutes * 60;
    final endedUtc = startedUtc.add(Duration(seconds: durationSec));

    return saveFocusSession(
      logicalDate: logicalDate,
      startedAtUtc: startedUtc,
      endedAtUtc: endedUtc,
      mode: 'countdown',
      plannedDurationSec: durationSec,
      actualDurationSec: durationSec,
      completed: true,
      wasInterrupted: false,
      isManual: true,
      taskId: taskId,
      projectId: projectId,
    );
  }

  /// Soft-deletes a pomodoro session and updates `daily_stats`.
  Future<void> softDeleteSession(String sessionId) async {
    final existing = await (_db.select(_db.pomodoroSessions)
          ..where((t) => t.id.equals(sessionId)))
        .getSingleOrNull();
    if (existing == null) return;
    final now = UtcTime.now();
    await (_db.update(_db.pomodoroSessions)
          ..where((t) => t.id.equals(sessionId)))
        .write(
      PomodoroSessionsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
    await _todayRepository.recomputeDailyStat(existing.date);
  }

  /// Computes focus summary for [date] using overlap-safe interval union.
  Future<({int focusMinutes, int completedPomodoros})> getDayFocusSummary(
    String date,
  ) async {
    final rows = await (_db.select(_db.pomodoroSessions)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(date) &
              t.kind.equals('focus') &
              t.deletedAt.isNull()))
        .get();

    final focusMinutes = PomodoroMath.mergedFocusSeconds(rows) ~/ 60;
    final completed = PomodoroMath.countCompletedPomodoros(rows);
    return (focusMinutes: focusMinutes, completedPomodoros: completed);
  }
}

final pomodoroRepositoryProvider = Provider<PomodoroRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  final todayRepo = ref.watch(todayRepositoryProvider);
  return PomodoroRepository(
    db,
    todayRepository: todayRepo,
    userId: userId,
  );
});

final dayFocusSessionsStreamProvider =
    StreamProvider.family<List<PomodoroSession>, String>((ref, date) {
  return ref.watch(pomodoroRepositoryProvider).watchDayFocusSessions(date);
});
