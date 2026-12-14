import 'dart:math' as math;

import '../../data/local/database.dart';
import '../../data/repositories/today_repository.dart';
import 'pomodoro_math.dart';

enum CapacityBand { offDay, comfortable, nearLimit, overbooked }

class DailyCapacitySummary {
  const DailyCapacitySummary({
    required this.scheduledMinutes,
    required this.availableMinutes,
    required this.eventUnionMinutes,
    required this.unestimatedTaskCount,
    required this.isOffDay,
    required this.band,
    required this.ratio,
  });

  final int scheduledMinutes;
  final int availableMinutes;
  final int eventUnionMinutes;
  final int unestimatedTaskCount;
  final bool isOffDay;
  final CapacityBand band;
  final double ratio;
}

/// Pure domain calculator for the 5D-3 Daily Capacity Bar.
///
/// Computes:
/// `available = isOffDay ? 0 : min(dailyFocusBudgetMin, max(0, effectiveDayHours * 60 - eventUnionMin))`
/// where overlapping [calendarEvents] are merged via [PomodoroMath.mergeUtcIntervals].
abstract final class DailyCapacityMath {
  static ({int hours, int minutes})? _parseHhMm(String raw) {
    final parts = raw.trim().split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return (hours: h, minutes: m);
  }

  /// Merges overlapping [events] on a single day and returns total union minutes.
  static int mergedEventMinutes(Iterable<CalendarEvent> events) {
    final rawIntervals = <({DateTime start, DateTime end})>[];
    for (final ev in events) {
      if (ev.deletedAt != null) continue;
      final start = _parseHhMm(ev.startTime);
      final end = _parseHhMm(ev.endTime);
      if (start == null || end == null) continue;
      final sDt = DateTime.utc(2000, 1, 1, start.hours, start.minutes);
      var eDt = DateTime.utc(2000, 1, 1, end.hours, end.minutes);
      if (!eDt.isAfter(sDt) &&
          (end.hours != start.hours || end.minutes != start.minutes)) {
        // Overnight event (e.g. 22:00 -> 02:00): count remaining capacity of this day.
        eDt = DateTime.utc(2000, 1, 2, 0, 0);
      }
      if (eDt.isAfter(sDt)) {
        rawIntervals.add((start: sDt, end: eDt));
      }
    }
    final merged = PomodoroMath.mergeUtcIntervals(rawIntervals);
    var total = 0;
    for (final range in merged) {
      total += range.end.difference(range.start).inMinutes;
    }
    return total;
  }

  static DailyCapacitySummary compute({
    required List<TaskWithSubtasks> dayTasks,
    required List<CalendarEvent> dayEvents,
    required int dailyFocusBudgetMin,
    required int effectiveDayHours,
    required bool isOffDay,
  }) {
    final eventUnionMin = mergedEventMinutes(dayEvents);
    final rawHoursAvailable =
        math.max(0, (effectiveDayHours.clamp(0, 24) * 60) - eventUnionMin);
    final available = isOffDay
        ? 0
        : math.min(math.max(0, dailyFocusBudgetMin), rawHoursAvailable);

    var scheduled = 0;
    var unestimated = 0;
    for (final item in dayTasks) {
      if (item.effectiveCompleted) continue;
      if (item.hasSubtasks) {
        var subEstSum = 0;
        var unestimatedSubs = 0;
        for (final sub in item.subtasks) {
          if (sub.isCompleted) continue;
          if (sub.estimatedMinutes > 0) {
            subEstSum += sub.estimatedMinutes;
          } else {
            unestimatedSubs++;
          }
        }
        if (subEstSum > 0) {
          scheduled += subEstSum;
          unestimated += unestimatedSubs;
        } else if (item.task.estimatedMinutes > 0) {
          scheduled += item.task.estimatedMinutes;
        } else {
          unestimated += unestimatedSubs;
        }
      } else {
        if (item.task.estimatedMinutes > 0) {
          scheduled += item.task.estimatedMinutes;
        } else {
          unestimated++;
        }
      }
    }

    if (isOffDay) {
      return DailyCapacitySummary(
        scheduledMinutes: scheduled,
        availableMinutes: 0,
        eventUnionMinutes: eventUnionMin,
        unestimatedTaskCount: unestimated,
        isOffDay: true,
        band: CapacityBand.offDay,
        ratio: 0.0,
      );
    }

    final double ratio;
    if (available <= 0) {
      ratio = scheduled > 0 ? 1.0 : 0.0;
    } else {
      ratio = (scheduled / available).clamp(0.0, 1.0);
    }

    final CapacityBand band;
    if (scheduled > available) {
      band = CapacityBand.overbooked;
    } else if (available > 0 && scheduled >= (available * 0.8)) {
      band = CapacityBand.nearLimit;
    } else {
      band = CapacityBand.comfortable;
    }

    return DailyCapacitySummary(
      scheduledMinutes: scheduled,
      availableMinutes: available,
      eventUnionMinutes: eventUnionMin,
      unestimatedTaskCount: unestimated,
      isOffDay: false,
      band: band,
      ratio: ratio,
    );
  }
}
