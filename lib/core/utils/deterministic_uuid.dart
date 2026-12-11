import 'package:uuid/uuid.dart';

/// Deterministic UUIDv5 generator for entities with natural unique keys.
///
/// Prevents duplicate records when two offline devices initialize the same
/// day, recurring instance, challenge log, or weekly review before syncing.
abstract final class DeterministicUuid {
  static const Uuid _uuid = Uuid();

  /// Fixed namespace UUID for Muhasabat Al-Nafs natural keys.
  static const String _appNamespace = '6ba7b810-9dad-11d1-80b4-00c04fd430c8';

  static String v4() => _uuid.v4();

  static String forDailyLog({required String userId, required String date}) =>
      _uuid.v5(_appNamespace, 'daily_log:$userId:$date');

  static String forRecurringTaskInstance({
    required String recurringTaskId,
    required String date,
  }) =>
      _uuid.v5(_appNamespace, 'recurring_instance:$recurringTaskId:$date');

  static String forCarriedTask({
    required String carriedFromTaskId,
    required String targetDate,
  }) =>
      _uuid.v5(_appNamespace, 'carried_task:$carriedFromTaskId:$targetDate');

  static String forChallengeLog({
    required String challengeId,
    required String date,
  }) =>
      _uuid.v5(_appNamespace, 'challenge_log:$challengeId:$date');

  static String forWeeklyReview({
    required String userId,
    required String weekStartDate,
  }) =>
      _uuid.v5(_appNamespace, 'weekly_review:$userId:$weekStartDate');
}
