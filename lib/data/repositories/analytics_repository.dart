import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/logical_date.dart';
import '../../core/utils/pomodoro_math.dart';
import '../../core/utils/waste_reason_helper.dart';
import '../local/database.dart';
import '../local/database_provider.dart';
import 'auth_repository.dart';

enum AnalyticsPeriodType { today, week, month, custom }

class AnalyticsDayPoint {
  const AnalyticsDayPoint({
    required this.date,
    required this.completedTasks,
    required this.totalTasks,
    required this.wastedMinutes,
    required this.focusMinutes,
    required this.isOffDay,
    this.productivityScore,
    this.antiWasteScore,
  });

  final String date;
  final int completedTasks;
  final int totalTasks;
  final int wastedMinutes;
  final int focusMinutes;
  final bool isOffDay;
  final int? productivityScore;
  final int? antiWasteScore;

  double get completionRatio =>
      totalTasks == 0 ? 0.0 : completedTasks / totalTasks;
}

class ProjectFocusBreakdown {
  const ProjectFocusBreakdown({
    required this.projectId,
    required this.projectName,
    required this.colorHex,
    required this.focusMinutes,
    required this.ratio,
  });

  final String? projectId;
  final String? projectName;
  final String colorHex;
  final int focusMinutes;
  final double ratio;
}

class WasteReasonSummary {
  const WasteReasonSummary({
    required this.reason,
    required this.totalMinutes,
    required this.entryCount,
  });

  final String reason;
  final int totalMinutes;
  final int entryCount;
}

class PeakHourSummary {
  const PeakHourSummary({
    required this.hour,
    required this.totalMinutes,
  });

  final int hour;
  final int totalMinutes;
}

class GanttBlock {
  const GanttBlock({
    required this.isWaste,
    required this.startMinuteOfDay,
    required this.endMinuteOfDay,
  });

  final bool isWaste;
  final int startMinuteOfDay;
  final int endMinuteOfDay;
}

class GanttDaySummary {
  const GanttDaySummary({
    required this.date,
    required this.focusBlocks,
    required this.wasteBlocks,
    required this.unionMinutes,
  });

  final String date;
  final List<GanttBlock> focusBlocks;
  final List<GanttBlock> wasteBlocks;
  final int unionMinutes;
}

class ProjectEstimationAccuracy {
  const ProjectEstimationAccuracy({
    required this.projectId,
    required this.projectName,
    required this.colorHex,
    required this.estimatedMinutes,
    required this.actualFocusMinutes,
    required this.accuracyPercent,
  });

  final String? projectId;
  final String? projectName;
  final String colorHex;
  final int estimatedMinutes;
  final int actualFocusMinutes;
  final int accuracyPercent;
}

class PeriodAnalyticsData {
  const PeriodAnalyticsData({
    required this.startDate,
    required this.endDate,
    required this.completedTasks,
    required this.totalTasks,
    required this.avgProductivity,
    required this.avgAntiWaste,
    required this.totalWastedMinutes,
    required this.totalFocusMinutes,
    required this.completedPomodoros,
    required this.netFocusRatio,
    required this.projectBreakdown,
    required this.offDaysCount,
    required this.dayPoints,
    required this.topWasteReasons,
    required this.peakDistractionHour,
    this.yearlyHeatmap = const {},
    this.ganttDays = const [],
    this.estimationAccuracy = const [],
  });

  final String startDate;
  final String endDate;
  final int completedTasks;
  final int totalTasks;
  final double? avgProductivity;
  final double? avgAntiWaste;
  final int totalWastedMinutes;
  final int totalFocusMinutes;
  final int completedPomodoros;
  final double netFocusRatio;
  final List<ProjectFocusBreakdown> projectBreakdown;
  final int offDaysCount;
  final List<AnalyticsDayPoint> dayPoints;
  final List<WasteReasonSummary> topWasteReasons;
  final PeakHourSummary? peakDistractionHour;
  final Map<String, AnalyticsDayPoint> yearlyHeatmap;
  final List<GanttDaySummary> ganttDays;
  final List<ProjectEstimationAccuracy> estimationAccuracy;

  double get cumulativeRatio =>
      totalTasks == 0 ? 0.0 : completedTasks / totalTasks;

  int get cumulativePercent => (cumulativeRatio * 100).round();

  int get netFocusPercent => (netFocusRatio * 100).round();
}

class AnalyticsRepository {
  AnalyticsRepository(this._db, {required this.userId});

  final AppDatabase _db;
  final String userId;

  static (String start, String end) computeWeekBounds({
    required String anchorDate,
    required int weekStartDay,
  }) {
    final anchorIso = LogicalDate.isoWeekday(anchorDate);
    final diffFromStart = (anchorIso - weekStartDay + 7) % 7;
    final start = LogicalDate.addDays(anchorDate, -diffFromStart);
    final end = LogicalDate.addDays(start, 6);
    return (start, end);
  }

  static (String start, String end) computeMonthBounds(String anchorDate) {
    final dt = LogicalDate.parseYmdUtc(anchorDate);
    final start = DateTime.utc(dt.year, dt.month, 1);
    final end = DateTime.utc(dt.year, dt.month + 1, 0);
    return (LogicalDate.formatYmd(start), LogicalDate.formatYmd(end));
  }

  static String shiftMonth(String anchorDate, int deltaMonths) {
    final dt = LogicalDate.parseYmdUtc(anchorDate);
    final shifted = DateTime.utc(dt.year, dt.month + deltaMonths, 1);
    return LogicalDate.formatYmd(shifted);
  }

  Future<PeriodAnalyticsData> loadPeriodAnalytics({
    required String startDate,
    required String endDate,
    required String todayDate,
  }) async {
    // 1. Load daily_logs, daily_stats, tasks, waste, and focus sessions.
    // Note: inbox_items are intentionally excluded from task ratios.
    final logs = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.date.isBiggerOrEqualValue(startDate) &
              t.date.isSmallerOrEqualValue(endDate)))
        .get();
    final logByDate = {for (final l in logs) l.date: l};

    final stats = await (_db.select(_db.dailyStats)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.isBiggerOrEqualValue(startDate) &
              t.date.isSmallerOrEqualValue(endDate)))
        .get();
    final statByDate = {for (final s in stats) s.date: s};

    final dayCount = LogicalDate.daysBetween(startDate, endDate) + 1;
    final missingTaskDates = <String>[
      for (var i = 0; i < dayCount; i++)
        if (!statByDate.containsKey(LogicalDate.addDays(startDate, i)))
          LogicalDate.addDays(startDate, i),
    ];

    // Only query tasks for dates within [startDate, endDate] missing from daily_stats.
    final tasksByDate = <String, List<TaskItem>>{};
    if (missingTaskDates.isNotEmpty) {
      final periodTasks = await (_db.select(_db.tasks)
            ..where((t) =>
                t.userId.equals(userId) &
                t.deletedAt.isNull() &
                t.bucket.equals('scheduled') &
                t.date.isIn(missingTaskDates)))
          .get();
      for (final t in periodTasks) {
        if (t.date != null) {
          tasksByDate.putIfAbsent(t.date!, () => []).add(t);
        }
      }
    }

    final wasteEntries = await (_db.select(_db.timeWasteEntries)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.date.isBiggerOrEqualValue(startDate) &
              t.date.isSmallerOrEqualValue(endDate)))
        .get();

    final focusSessions = await (_db.select(_db.pomodoroSessions)
          ..where((t) =>
              t.userId.equals(userId) &
              t.kind.equals('focus') &
              t.deletedAt.isNull() &
              t.date.isBiggerOrEqualValue(startDate) &
              t.date.isSmallerOrEqualValue(endDate)))
        .get();

    final focusByDate = <String, List<PomodoroSession>>{};
    final focusByProject = <String?, List<PomodoroSession>>{};
    for (final s in focusSessions) {
      focusByDate.putIfAbsent(s.date, () => []).add(s);
      focusByProject.putIfAbsent(s.projectId, () => []).add(s);
    }

    final projects = await (_db.select(_db.projects)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull()))
        .get();
    final projectById = {for (final p in projects) p.id: p};

    final dayPoints = <AnalyticsDayPoint>[];

    var cumulativeDone = 0;
    var cumulativeTotal = 0;
    var offDaysCount = 0;
    var prodSum = 0;
    var prodCount = 0;
    var antiWasteSum = 0;
    var antiWasteCount = 0;

    for (var i = 0; i < dayCount; i++) {
      final date = LogicalDate.addDays(startDate, i);
      final log = logByDate[date];
      final isOff = log?.dayType == 'off';
      final cached = statByDate[date];

      int done;
      int total;
      if (cached != null) {
        done = cached.completedTasks;
        total = cached.totalTasks;
      } else {
        (done, total) = _computeLeafCounts(tasksByDate[date] ?? const []);
      }

      final wastedMin = cached?.wastedMinutes ??
          wasteEntries
              .where((w) => w.date == date)
              .fold<int>(0, (sum, w) => sum + w.minutes);

      final focusMin = cached?.focusMinutes ??
          (PomodoroMath.mergedFocusSeconds(focusByDate[date] ?? const []) ~/
              60);

      dayPoints.add(
        AnalyticsDayPoint(
          date: date,
          completedTasks: done,
          totalTasks: total,
          wastedMinutes: wastedMin,
          focusMinutes: focusMin,
          isOffDay: isOff,
          productivityScore: log?.productivityScore,
          antiWasteScore: log?.antiWasteScore,
        ),
      );

      if (isOff) {
        offDaysCount++;
      } else {
        cumulativeDone += done;
        cumulativeTotal += total;
        if (log?.productivityScore != null) {
          prodSum += log!.productivityScore!;
          prodCount++;
        }
        if (log?.antiWasteScore != null) {
          antiWasteSum += log!.antiWasteScore!;
          antiWasteCount++;
        }
      }
    }

    // 2. Overlap-safe focus totals and project breakdown (for Donut Chart).
    // Compute from exact seconds before rounding minutes so Donut slices sum
    // accurately to Total Focus.
    final totalFocusSec = PomodoroMath.mergedFocusSeconds(focusSessions);
    final totalFocusMinutes = totalFocusSec ~/ 60;
    final completedPomodoros =
        PomodoroMath.countCompletedPomodoros(focusSessions);

    final rawProjectSeconds = <String?, int>{};
    var totalProjectSeconds = 0;
    for (final entry in focusByProject.entries) {
      final secs = PomodoroMath.mergedFocusSeconds(entry.value);
      if (secs > 0) {
        rawProjectSeconds[entry.key] = secs;
        totalProjectSeconds += secs;
      }
    }

    final sortedEntries = rawProjectSeconds.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final projectMinutes = <String?, int>{};
    var assignedMinutes = 0;
    for (final entry in sortedEntries) {
      final m = entry.value ~/ 60;
      projectMinutes[entry.key] = m;
      assignedMinutes += m;
    }
    // Distribute any leftover whole minutes from seconds summation by largest
    // sub-minute remainder so project slice minutes match Total Focus.
    var remainderMinutes = math.max(0, totalFocusMinutes - assignedMinutes);
    if (remainderMinutes > 0 && sortedEntries.isNotEmpty) {
      final byRem = List<MapEntry<String?, int>>.from(sortedEntries)
        ..sort((a, b) => (b.value % 60).compareTo(a.value % 60));
      var idx = 0;
      while (remainderMinutes > 0 && idx < byRem.length) {
        final key = byRem[idx].key;
        projectMinutes[key] = (projectMinutes[key] ?? 0) + 1;
        remainderMinutes--;
        idx++;
      }
    }

    final projectBreakdown = <ProjectFocusBreakdown>[
      for (final entry in sortedEntries)
        if ((projectMinutes[entry.key] ?? 0) > 0 || entry.value > 0)
          ProjectFocusBreakdown(
            projectId: entry.key,
            projectName:
                entry.key == null ? null : projectById[entry.key!]?.name,
            colorHex: entry.key == null
                ? '#7C8581'
                : (projectById[entry.key!]?.colorHex ?? '#1F4E43'),
            focusMinutes: projectMinutes[entry.key] ?? 0,
            ratio: totalProjectSeconds == 0
                ? 0.0
                : entry.value / totalProjectSeconds,
          ),
    ]..sort((a, b) => b.focusMinutes.compareTo(a.focusMinutes));

    // 3. Time waste breakdown & Peak Distraction Hour (local hour from UTC).
    final reasonTotals = <String, ({int minutes, int count})>{};
    final hourTotals = <int, int>{};
    var totalWastedMinutes = 0;

    for (final entry in wasteEntries) {
      totalWastedMinutes += entry.minutes;
      final normalizedKey = WasteReasonHelper.normalizeKey(entry.reason);
      final prev = reasonTotals[normalizedKey];
      reasonTotals[normalizedKey] = (
        minutes: (prev?.minutes ?? 0) + entry.minutes,
        count: (prev?.count ?? 0) + 1,
      );

      final localHour = entry.occurredAt.toLocal().hour;
      hourTotals[localHour] = (hourTotals[localHour] ?? 0) + entry.minutes;
    }

    final netFocusRatio = PomodoroMath.netFocusRatio(
      focusMinutes: totalFocusMinutes,
      wastedMinutes: totalWastedMinutes,
    );

    final topWasteReasons = [
      for (final e in reasonTotals.entries)
        WasteReasonSummary(
          reason: e.key,
          totalMinutes: e.value.minutes,
          entryCount: e.value.count,
        ),
    ]..sort((a, b) => b.totalMinutes.compareTo(a.totalMinutes));

    PeakHourSummary? peakHour;
    for (final e in hourTotals.entries) {
      if (peakHour == null || e.value > peakHour.totalMinutes) {
        peakHour = PeakHourSummary(hour: e.key, totalMinutes: e.value);
      }
    }

    // 3b. Unified Gantt Timeline per day (Focus merged + Time Waste union).
    final wasteByDate = <String, List<TimeWasteEntry>>{};
    for (final w in wasteEntries) {
      wasteByDate.putIfAbsent(w.date, () => []).add(w);
    }

    final ganttDays = <GanttDaySummary>[];
    for (var i = 0; i < dayCount; i++) {
      final date = LogicalDate.addDays(startDate, i);
      final dayFocus = focusByDate[date] ?? const <PomodoroSession>[];
      final dayWaste = wasteByDate[date] ?? const <TimeWasteEntry>[];
      if (dayFocus.isEmpty && dayWaste.isEmpty) continue;

      final mergedFocusUtc = PomodoroMath.mergeFocusIntervals(dayFocus);
      final rawWasteUtc = <({DateTime start, DateTime end})>[
        for (final w in dayWaste)
          if (w.minutes > 0)
            (
              start: w.occurredAt.toUtc(),
              end: w.occurredAt.toUtc().add(Duration(minutes: w.minutes)),
            ),
      ];
      final mergedWasteUtc = PomodoroMath.mergeUtcIntervals(rawWasteUtc);
      final unionSec = PomodoroMath.mergedIntervalsSeconds([
        ...mergedFocusUtc,
        ...mergedWasteUtc,
      ]);

      List<GanttBlock> expandSpanBlocks(
        ({DateTime start, DateTime end}) span, {
        required bool isWaste,
      }) {
        final sLocal = span.start.toLocal();
        final eLocal = span.end.toLocal();
        final sMin = (sLocal.hour * 60 + sLocal.minute).clamp(0, 1439);
        final eMin = eLocal.hour * 60 + eLocal.minute;
        final crossesMidnight = eLocal.year != sLocal.year ||
            eLocal.month != sLocal.month ||
            eLocal.day != sLocal.day ||
            eMin <= sMin;
        if (crossesMidnight) {
          return [
            GanttBlock(
              isWaste: isWaste,
              startMinuteOfDay: sMin,
              endMinuteOfDay: 1440,
            ),
            if (eMin > 0)
              GanttBlock(
                isWaste: isWaste,
                startMinuteOfDay: 0,
                endMinuteOfDay: eMin.clamp(1, 1440),
              ),
          ];
        }
        return [
          GanttBlock(
            isWaste: isWaste,
            startMinuteOfDay: sMin,
            endMinuteOfDay: eMin.clamp(1, 1440),
          ),
        ];
      }

      final focusBlocks = [
        for (final span in mergedFocusUtc)
          ...expandSpanBlocks(span, isWaste: false),
      ];
      final wasteBlocks = [
        for (final span in mergedWasteUtc)
          ...expandSpanBlocks(span, isWaste: true),
      ];

      ganttDays.add(
        GanttDaySummary(
          date: date,
          focusBlocks: focusBlocks,
          wasteBlocks: wasteBlocks,
          unionMinutes: (unionSec / 60).round(),
        ),
      );
    }

    // 3c. Estimation Accuracy per Project (SQL SUM/GROUP BY matching ProjectsRepository leaf/parent rule).
    final estRows = await _db.customSelect(
      '''
      SELECT t.project_id AS project_id,
        SUM(
          CASE
            WHEN NOT EXISTS (
              SELECT 1 FROM tasks c
              WHERE c.parent_task_id = t.id AND c.deleted_at IS NULL
            ) THEN t.estimated_minutes
            WHEN COALESCE((
              SELECT SUM(c.estimated_minutes)
              FROM tasks c
              WHERE c.parent_task_id = t.id AND c.deleted_at IS NULL
            ), 0) = 0 THEN t.estimated_minutes
            ELSE 0
          END
        ) AS total_est
      FROM tasks t
      WHERE t.user_id = ?
        AND t.deleted_at IS NULL
        AND t.bucket = 'scheduled'
        AND t.date >= ?
        AND t.date <= ?
      GROUP BY t.project_id
      HAVING total_est > 0
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(startDate),
        Variable.withString(endDate),
      ],
    ).get();
    final estimatedByProject = <String?, int>{
      for (final r in estRows)
        r.readNullable<String>('project_id'): r.read<int>('total_est'),
    };

    final estKeys = <String?>{
      ...estimatedByProject.keys,
      ...projectMinutes.keys,
    };
    final estimationAccuracy = <ProjectEstimationAccuracy>[];
    for (final pid in estKeys) {
      final est = estimatedByProject[pid] ?? 0;
      final actual = projectMinutes[pid] ?? 0;
      if (est <= 0 || actual <= 0) continue;
      final denom = math.max(est, actual);
      final accuracy =
          ((1.0 - ((actual - est).abs() / denom)).clamp(0.0, 1.0) * 100)
              .round();
      estimationAccuracy.add(
        ProjectEstimationAccuracy(
          projectId: pid,
          projectName: pid == null ? null : projectById[pid]?.name,
          colorHex: pid == null
              ? '#7C8581'
              : (projectById[pid]?.colorHex ?? '#1F4E43'),
          estimatedMinutes: est,
          actualFocusMinutes: actual,
          accuracyPercent: accuracy,
        ),
      );
    }
    estimationAccuracy.sort(
      (a, b) => b.estimatedMinutes.compareTo(a.estimatedMinutes),
    );

    return PeriodAnalyticsData(
      startDate: startDate,
      endDate: endDate,
      completedTasks: cumulativeDone,
      totalTasks: cumulativeTotal,
      avgProductivity: prodCount == 0 ? null : prodSum / prodCount,
      avgAntiWaste: antiWasteCount == 0 ? null : antiWasteSum / antiWasteCount,
      totalWastedMinutes: totalWastedMinutes,
      totalFocusMinutes: totalFocusMinutes,
      completedPomodoros: completedPomodoros,
      netFocusRatio: netFocusRatio,
      projectBreakdown: projectBreakdown,
      offDaysCount: offDaysCount,
      dayPoints: dayPoints,
      topWasteReasons: topWasteReasons,
      peakDistractionHour: peakHour,
      ganttDays: ganttDays,
      estimationAccuracy: estimationAccuracy,
    );
  }

  /// Loads the 182-day (26-week) heatmap independently so switching between
  /// Today/Week/Month never reloads 182 days of stats and logs.
  Future<Map<String, AnalyticsDayPoint>> loadYearlyHeatmap(
    String todayDate,
  ) async {
    final yearStart = LogicalDate.addDays(todayDate, -181);
    final yearStats = await (_db.select(_db.dailyStats)
          ..where((t) =>
              t.userId.equals(userId) &
              t.date.isBiggerOrEqualValue(yearStart) &
              t.date.isSmallerOrEqualValue(todayDate)))
        .get();
    final yearLogs = await (_db.select(_db.dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.deletedAt.isNull() &
              t.date.isBiggerOrEqualValue(yearStart) &
              t.date.isSmallerOrEqualValue(todayDate)))
        .get();

    final yearStatMap = {for (final s in yearStats) s.date: s};
    final yearLogMap = {for (final l in yearLogs) l.date: l};
    final heatmap = <String, AnalyticsDayPoint>{};

    for (var i = 0; i < 182; i++) {
      final date = LogicalDate.addDays(yearStart, i);
      final s = yearStatMap[date];
      final l = yearLogMap[date];
      if (s != null || l != null) {
        heatmap[date] = AnalyticsDayPoint(
          date: date,
          completedTasks: s?.completedTasks ?? 0,
          totalTasks: s?.totalTasks ?? 0,
          wastedMinutes: s?.wastedMinutes ?? 0,
          focusMinutes: s?.focusMinutes ?? 0,
          isOffDay: l?.dayType == 'off',
          productivityScore: l?.productivityScore,
          antiWasteScore: l?.antiWasteScore,
        );
      }
    }
    return heatmap;
  }

  static (int done, int total) _computeLeafCounts(List<TaskItem> tasks) {
    final childrenByParent = <String, List<TaskItem>>{};
    for (final t in tasks) {
      if (t.parentTaskId != null) {
        childrenByParent.putIfAbsent(t.parentTaskId!, () => []).add(t);
      }
    }
    var done = 0;
    var total = 0;
    for (final parent in tasks.where((t) => t.parentTaskId == null)) {
      final subs = childrenByParent[parent.id] ?? const [];
      if (subs.isEmpty) {
        total++;
        if (parent.isCompleted) done++;
      } else {
        total += subs.length;
        done += subs.where((s) => s.isCompleted).length;
      }
    }
    return (done, total);
  }
}

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  return AnalyticsRepository(db, userId: userId);
});

final analyticsDataVersionProvider = StreamProvider<String>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  return db
      .customSelect(
        '''
    SELECT
      COALESCE((SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') FROM daily_stats WHERE user_id = ?), '') || '|' ||
      COALESCE((SELECT COUNT(*) || ':' || COALESCE(SUM(COALESCE(productivity_score, -1)), 0) || ':' || COALESCE(SUM(COALESCE(anti_waste_score, -1)), 0) || ':' || COALESCE(SUM(CASE WHEN day_type = 'off' THEN 1 ELSE 0 END), 0) || ':' || COALESCE(SUM(CASE WHEN deleted_at IS NULL THEN 1 ELSE 0 END), 0) || ':' || COALESCE(MAX(server_updated_at), '') FROM daily_logs WHERE user_id = ?), '') || '|' ||
      COALESCE((SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') || ':' || COALESCE(MAX(server_updated_at), '') FROM tasks WHERE user_id = ?), '') || '|' ||
      COALESCE((SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') || ':' || COALESCE(MAX(server_updated_at), '') FROM pomodoro_sessions WHERE user_id = ?), '') || '|' ||
      COALESCE((SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') || ':' || COALESCE(MAX(server_updated_at), '') FROM time_waste_entries WHERE user_id = ?), '') || '|' ||
      COALESCE((SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') || ':' || COALESCE(MAX(server_updated_at), '') FROM projects WHERE user_id = ?), '') AS sig
    ''',
        variables: [
          for (var i = 0; i < 6; i++) Variable.withString(userId),
        ],
        readsFrom: {
          db.dailyStats,
          db.dailyLogs,
          db.tasks,
          db.pomodoroSessions,
          db.timeWasteEntries,
          db.projects,
        },
      )
      .watchSingle()
      .map((r) => r.read<String>('sig'))
      .distinct();
});

typedef PeriodAnalyticsArgs = ({
  String startDate,
  String endDate,
  String todayDate,
});

final periodAnalyticsProvider =
    FutureProvider.autoDispose.family<PeriodAnalyticsData, PeriodAnalyticsArgs>(
  (ref, args) async {
    await ref.watch(analyticsDataVersionProvider.future);
    return ref.watch(analyticsRepositoryProvider).loadPeriodAnalytics(
          startDate: args.startDate,
          endDate: args.endDate,
          todayDate: args.todayDate,
        );
  },
);

final yearlyHeatmapProvider =
    FutureProvider.family<Map<String, AnalyticsDayPoint>, String>(
  (ref, todayDate) async {
    await ref.watch(analyticsDataVersionProvider.future);
    return ref.watch(analyticsRepositoryProvider).loadYearlyHeatmap(todayDate);
  },
);
