import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/database.dart';
import '../../data/repositories/today_repository.dart';

final userSettingsStreamProvider = StreamProvider<UserSetting>((ref) {
  return ref.watch(todayRepositoryProvider).watchSettings();
});

final logicalTodayProvider = FutureProvider<String>((ref) async {
  return ref.watch(todayRepositoryProvider).computeLogicalToday();
});

final dayTasksStreamProvider =
    StreamProvider.family<List<TaskWithSubtasks>, String>((ref, date) {
  return ref.watch(todayRepositoryProvider).watchDayTasks(date);
});

final overdueTasksStreamProvider =
    StreamProvider.family<List<TaskWithSubtasks>, String>((ref, todayDate) {
  return ref.watch(todayRepositoryProvider).watchOverdueTasks(todayDate);
});

final overdueCountStreamProvider =
    StreamProvider.family<int, String>((ref, todayDate) {
  return ref.watch(todayRepositoryProvider).watchOverdueCount(todayDate);
});

final hubCountsStreamProvider = StreamProvider.family<
    ({int today, int upcoming, int inbox, int completed}), String>(
  (ref, todayDate) {
    return ref.watch(todayRepositoryProvider).watchHubCounts(todayDate);
  },
);

final upcomingTasksStreamProvider =
    StreamProvider.family<List<TaskWithSubtasks>, String>((ref, todayDate) {
  return ref.watch(todayRepositoryProvider).watchUpcomingTasks(todayDate);
});

final completedTasksStreamProvider =
    StreamProvider<List<TaskWithSubtasks>>((ref) {
  return ref.watch(todayRepositoryProvider).watchCompletedTasks();
});

final projectTasksStreamProvider =
    StreamProvider.family<List<TaskWithSubtasks>, String>((ref, projectId) {
  return ref.watch(todayRepositoryProvider).watchProjectTasks(projectId);
});

final dailyLogStreamProvider =
    StreamProvider.family<DailyLog?, String>((ref, date) {
  return ref.watch(todayRepositoryProvider).watchDailyLog(date);
});

final dayTimeWasteStreamProvider =
    StreamProvider.family<List<TimeWasteEntry>, String>((ref, date) {
  return ref.watch(todayRepositoryProvider).watchDayTimeWaste(date);
});

final currentStreakStreamProvider =
    StreamProvider.family<int, String>((ref, todayDate) {
  return ref.watch(todayRepositoryProvider).watchCurrentStreak(todayDate);
});

final recurringTemplatesStreamProvider =
    StreamProvider<List<RecurringTemplateWithSubtasks>>((ref) {
  return ref.watch(todayRepositoryProvider).watchRecurringTemplates();
});

final bucketTasksStreamProvider = StreamProvider.family<
    List<TaskWithSubtasks>, ({String bucket, String? plannedWeekStart})>(
  (ref, arg) {
    return ref.watch(todayRepositoryProvider).watchBucketTasks(
          arg.bucket,
          plannedWeekStart: arg.plannedWeekStart,
        );
  },
);

final previousWeekLeftoversStreamProvider =
    StreamProvider.family<List<TaskWithSubtasks>, String>(
  (ref, currentWeekStart) {
    return ref
        .watch(todayRepositoryProvider)
        .watchPreviousWeekLeftovers(currentWeekStart);
  },
);

final weekScheduledTasksStreamProvider = StreamProvider.family<
    Map<String, List<TaskWithSubtasks>>, ({String startDate, String endDate})>(
  (ref, arg) {
    return ref
        .watch(todayRepositoryProvider)
        .watchWeekScheduledTasks(arg.startDate, arg.endDate);
  },
);

final weeklyReviewStreamProvider =
    StreamProvider.family<WeeklyReview?, String>((ref, weekStartDate) {
  return ref.watch(todayRepositoryProvider).watchWeeklyReview(weekStartDate);
});

class TodayQuickAddTickNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void requestFocus() => state = state + 1;
}

final todayQuickAddTickProvider =
    NotifierProvider<TodayQuickAddTickNotifier, int>(
  TodayQuickAddTickNotifier.new,
);
