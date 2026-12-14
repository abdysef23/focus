import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/deterministic_uuid.dart';
import '../../core/utils/logical_date.dart';
import '../../core/utils/pomodoro_math.dart';
import '../../core/utils/utc_time.dart';
import '../local/database.dart';
import '../local/database_provider.dart';
import 'auth_repository.dart';

class ChallengeWithLogs {
  const ChallengeWithLogs({
    required this.challenge,
    required this.logs,
    required this.currentStreak,
    required this.averageScore,
  });

  final Challenge challenge;
  final List<ChallengeLog> logs;
  final int currentStreak;
  final double? averageScore;
}

class ChallengesRepository {
  ChallengesRepository(this._db, {required this.userId});

  final AppDatabase _db;
  final String userId;

  Stream<List<Challenge>> watchChallenges() {
    return (_db.select(_db.challenges)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.desc(t.isActive),
            (t) => OrderingTerm.desc(t.startDate),
          ]))
        .watch();
  }

  Stream<ChallengeWithLogs?> watchChallengeDetail({
    required String challengeId,
    required String todayDate,
  }) {
    final trigger = _db.customSelect(
      'SELECT 1',
      readsFrom: {_db.challenges, _db.challengeLogs, _db.dailyLogs},
    );

    return trigger.watch().asyncMap((_) async {
      final challenge = await (_db.select(_db.challenges)
            ..where((t) => t.id.equals(challengeId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      if (challenge == null) return null;
      return _buildChallengeWithLogs(challenge, todayDate);
    });
  }

  Stream<List<ChallengeWithLogs>> watchChallengesWithSummary(String todayDate) {
    final trigger = _db.customSelect(
      'SELECT 1',
      readsFrom: {_db.challenges, _db.challengeLogs, _db.dailyLogs},
    );

    return trigger.watch().asyncMap((_) async {
      final list = await (_db.select(_db.challenges)
            ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm.desc(t.isActive),
              (t) => OrderingTerm.desc(t.startDate),
            ]))
          .get();
      if (list.isEmpty) return const <ChallengeWithLogs>[];

      final challengeIds = [for (final c in list) c.id];
      final minStartDate = list
          .map((c) => c.startDate)
          .reduce((a, b) => a.compareTo(b) <= 0 ? a : b);

      // Batch-fetch all challenge logs and all off-days once (no N+1 loop).
      final allLogs = await (_db.select(_db.challengeLogs)
            ..where((t) =>
                t.challengeId.isIn(challengeIds) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.date)]))
          .get();
      final logsByChallenge = <String, List<ChallengeLog>>{};
      for (final log in allLogs) {
        logsByChallenge.putIfAbsent(log.challengeId, () => []).add(log);
      }

      final offLogs = await (_db.select(_db.dailyLogs)
            ..where((t) =>
                t.userId.equals(userId) &
                t.dayType.equals('off') &
                t.deletedAt.isNull() &
                t.date.isBiggerOrEqualValue(minStartDate) &
                t.date.isSmallerOrEqualValue(todayDate)))
          .get();
      final offDates = {for (final l in offLogs) l.date};

      final results = <ChallengeWithLogs>[];
      for (final challenge in list) {
        final logs = logsByChallenge[challenge.id] ?? const <ChallengeLog>[];
        final filteredOffDates = {
          for (final d in offDates)
            if (d.compareTo(challenge.startDate) >= 0) d,
        };
        final streak = computeStreak(
          challenge: challenge,
          logs: logs,
          offDates: filteredOffDates,
          todayDate: todayDate,
        );
        final avg = logs.isEmpty
            ? null
            : logs.fold<int>(0, (sum, l) => sum + l.score) / logs.length;

        results.add(
          ChallengeWithLogs(
            challenge: challenge,
            logs: logs,
            currentStreak: streak,
            averageScore: avg,
          ),
        );
      }
      return results;
    });
  }

  Future<ChallengeWithLogs> _buildChallengeWithLogs(
    Challenge challenge,
    String todayDate,
  ) async {
    final logs = await (_db.select(_db.challengeLogs)
          ..where((t) =>
              t.challengeId.equals(challenge.id) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.date)]))
        .get();

    final offLogs = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.dayType.equals('off') &
              t.deletedAt.isNull() &
              t.date.isBiggerOrEqualValue(challenge.startDate) &
              t.date.isSmallerOrEqualValue(todayDate)))
        .get();
    final offDates = offLogs.map((l) => l.date).toSet();

    final streak = computeStreak(
      challenge: challenge,
      logs: logs,
      offDates: offDates,
      todayDate: todayDate,
    );

    final avg = logs.isEmpty
        ? null
        : logs.fold<int>(0, (sum, l) => sum + l.score) / logs.length;

    return ChallengeWithLogs(
      challenge: challenge,
      logs: logs,
      currentStreak: streak,
      averageScore: avg,
    );
  }

  /// Computes consecutive days meeting `challenge.streakThreshold` up to
  /// `min(todayDate, challenge.endDate)`. Off days never break the streak.
  static int computeStreak({
    required Challenge challenge,
    required List<ChallengeLog> logs,
    required Set<String> offDates,
    required String todayDate,
  }) {
    if (todayDate.compareTo(challenge.startDate) < 0) return 0;

    final endBound = todayDate.compareTo(challenge.endDate) <= 0
        ? todayDate
        : challenge.endDate;
    final logByDate = {for (final l in logs) l.date: l};

    var streak = 0;
    var cursor = endBound;
    while (cursor.compareTo(challenge.startDate) >= 0) {
      final log = logByDate[cursor];
      if (log != null && log.score >= challenge.streakThreshold) {
        streak++;
        cursor = LogicalDate.addDays(cursor, -1);
      } else if (offDates.contains(cursor)) {
        cursor = LogicalDate.addDays(cursor, -1);
      } else if (cursor == todayDate && log == null) {
        // Today hasn't been logged yet; keep yesterday's streak alive.
        cursor = LogicalDate.addDays(cursor, -1);
      } else {
        break;
      }
    }
    return streak;
  }

  /// Computes a balanced 0..10 initial score suggestion from day discipline.
  static int computeSuggestedInitialScore({
    required int completedTasks,
    required int totalTasks,
    required int focusMinutes,
    required int wastedMinutes,
  }) {
    if (totalTasks == 0 && focusMinutes == 0 && wastedMinutes == 0) {
      return 7;
    }
    final taskRatio =
        totalTasks == 0 ? 0.65 : (completedTasks / totalTasks).clamp(0.0, 1.0);
    final netFocusRatio = PomodoroMath.netFocusRatio(
      focusMinutes: focusMinutes,
      wastedMinutes: wastedMinutes,
    );
    final focusVolume = (focusMinutes / 120.0).clamp(0.0, 1.0);
    return ((taskRatio * 4.5) + (netFocusRatio * 3.5) + (focusVolume * 2.0))
        .round()
        .clamp(0, 10);
  }

  /// Reads today's `daily_stats` / live rows to suggest an initial score `0..10`.
  Future<int> computeSuggestedScoreForDate(String ymd) async {
    final stat = await (_db.select(_db.dailyStats)
          ..where((t) => t.userId.equals(userId) & t.date.equals(ymd)))
        .getSingleOrNull();
    if (stat != null) {
      return computeSuggestedInitialScore(
        completedTasks: stat.completedTasks,
        totalTasks: stat.totalTasks,
        focusMinutes: stat.focusMinutes,
        wastedMinutes: stat.wastedMinutes,
      );
    }

    final tasks = await (_db.select(_db.tasks)
          ..where((t) =>
              t.userId.equals(userId) &
              t.bucket.equals('scheduled') &
              t.date.equals(ymd) &
              t.deletedAt.isNull()))
        .get();
    final waste = await (_db.select(_db.timeWasteEntries)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(ymd) &
              t.deletedAt.isNull()))
        .get();
    final focus = await (_db.select(_db.pomodoroSessions)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.equals(ymd) &
              t.kind.equals('focus') &
              t.deletedAt.isNull()))
        .get();

    final leafTasks = [
      for (final t in tasks)
        if (!tasks.any((c) => c.parentTaskId == t.id)) t,
    ];
    final done = leafTasks.where((t) => t.isCompleted).length;
    final wastedMin = waste.fold<int>(0, (s, w) => s + w.minutes);
    final focusMin = PomodoroMath.mergedFocusSeconds(focus) ~/ 60;

    return computeSuggestedInitialScore(
      completedTasks: done,
      totalTasks: leafTasks.length,
      focusMinutes: focusMin,
      wastedMinutes: wastedMin,
    );
  }

  Future<String> createChallenge({
    required String title,
    required String startDate,
    required String endDate,
    int? streakThreshold,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Challenge title cannot be empty.');
    }
    if (endDate.compareTo(startDate) < 0) {
      throw ArgumentError('End date must be on or after start date.');
    }

    var threshold = streakThreshold;
    if (threshold == null) {
      final setting = await (_db.select(_db.settings)
            ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      threshold = setting?.streakThresholdDefault ?? 7;
    }

    final id = DeterministicUuid.v4();
    final now = UtcTime.now();
    await _db.into(_db.challenges).insert(
          ChallengesCompanion.insert(
            id: id,
            userId: userId,
            title: trimmed,
            startDate: startDate,
            endDate: endDate,
            streakThreshold: Value(threshold.clamp(0, 10)),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<void> extendChallenge({
    required String challengeId,
    required String newEndDate,
  }) async {
    final existing = await (_db.select(_db.challenges)
          ..where((t) => t.id.equals(challengeId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (existing == null) return;
    if (newEndDate.compareTo(existing.startDate) < 0) {
      throw ArgumentError('New end date cannot precede start date.');
    }

    await (_db.update(_db.challenges)..where((t) => t.id.equals(challengeId)))
        .write(
      ChallengesCompanion(
        endDate: Value(newEndDate),
        isActive: const Value(true),
        updatedAt: Value(UtcTime.now()),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> toggleChallengeActive(String challengeId, bool isActive) async {
    await (_db.update(_db.challenges)..where((t) => t.id.equals(challengeId)))
        .write(
      ChallengesCompanion(
        isActive: Value(isActive),
        updatedAt: Value(UtcTime.now()),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> softDeleteChallenge(String challengeId) async {
    final now = UtcTime.now();
    await _db.transaction(() async {
      await (_db.update(_db.challengeLogs)
            ..where((t) =>
                t.challengeId.equals(challengeId) & t.deletedAt.isNull()))
          .write(
        ChallengeLogsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      await (_db.update(_db.challenges)..where((t) => t.id.equals(challengeId)))
          .write(
        ChallengesCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
    });
  }

  Future<void> logChallengeDay({
    required String challengeId,
    required String date,
    required int score,
    String? lowScoreReason,
  }) async {
    final clampedScore = score.clamp(0, 10);
    final now = UtcTime.now();
    final existing = await (_db.select(_db.challengeLogs)
          ..where((t) =>
              t.challengeId.equals(challengeId) &
              t.date.equals(date) &
              t.deletedAt.isNull()))
        .getSingleOrNull();

    final reasonText =
        lowScoreReason != null && lowScoreReason.trim().isNotEmpty
            ? lowScoreReason.trim()
            : null;

    if (existing != null) {
      await (_db.update(_db.challengeLogs)
            ..where((t) => t.id.equals(existing.id)))
          .write(
        ChallengeLogsCompanion(
          score: Value(clampedScore),
          lowScoreReason: Value(reasonText),
          updatedAt: Value(now),
          isSynced: const Value(false),
        ),
      );
      return;
    }

    final id = DeterministicUuid.forChallengeLog(
      challengeId: challengeId,
      date: date,
    );
    await _db.into(_db.challengeLogs).insertOnConflictUpdate(
          ChallengeLogsCompanion.insert(
            id: id,
            userId: userId,
            challengeId: challengeId,
            date: date,
            score: clampedScore,
            lowScoreReason: Value(reasonText),
            createdAt: now,
            updatedAt: now,
            deletedAt: const Value(null),
            isSynced: const Value(false),
          ),
        );
  }
}

final challengesRepositoryProvider = Provider<ChallengesRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  return ChallengesRepository(db, userId: userId);
});
