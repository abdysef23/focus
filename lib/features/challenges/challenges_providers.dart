import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/challenges_repository.dart';

final challengesSummaryProvider =
    StreamProvider.family<List<ChallengeWithLogs>, String>((ref, todayDate) {
  return ref
      .watch(challengesRepositoryProvider)
      .watchChallengesWithSummary(todayDate);
});

final challengeDetailProvider = StreamProvider.family<ChallengeWithLogs?,
    ({String challengeId, String todayDate})>((ref, args) {
  return ref.watch(challengesRepositoryProvider).watchChallengeDetail(
        challengeId: args.challengeId,
        todayDate: args.todayDate,
      );
});

final challengeSuggestedScoreProvider =
    FutureProvider.family<int, String>((ref, todayDate) {
  return ref
      .watch(challengesRepositoryProvider)
      .computeSuggestedScoreForDate(todayDate);
});
