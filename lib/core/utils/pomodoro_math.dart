import '../../data/local/database.dart';

/// Pure UTC math helpers for Pomodoro sessions and overlap-safe focus totals.
abstract final class PomodoroMath {
  /// Computes elapsed focus seconds from UTC timestamps without 1s DB writes.
  static int elapsedSeconds({
    required DateTime startedAtUtc,
    DateTime? pausedAtUtc,
    required int accumulatedPausedSec,
    required DateTime nowUtc,
  }) {
    final start = startedAtUtc.toUtc();
    final refEnd = (pausedAtUtc ?? nowUtc).toUtc();
    final span = refEnd.difference(start).inSeconds;
    final active = span - accumulatedPausedSec;
    return active < 0 ? 0 : active;
  }

  /// Computes remaining countdown seconds (clamped to >= 0).
  static int remainingSeconds({
    required int plannedDurationSec,
    required int elapsedSec,
  }) {
    final rem = plannedDurationSec - elapsedSec;
    return rem < 0 ? 0 : rem;
  }

  /// Extracts normalized non-overlapping UTC focus intervals from [sessions].
  static List<({DateTime start, DateTime end})> mergeFocusIntervals(
    Iterable<PomodoroSession> sessions,
  ) {
    final intervals = <({DateTime start, DateTime end})>[];

    for (final s in sessions) {
      if (s.deletedAt != null || s.kind != 'focus') continue;
      final dur = s.actualDurationSec > 0 ? s.actualDurationSec : s.durationSec;
      if (dur <= 0) continue;

      final start = s.startedAt.toUtc();
      final rawEnd = s.endedAt?.toUtc();
      final ({DateTime start, DateTime end}) interval;

      if (rawEnd != null && rawEnd.isAfter(start)) {
        final spanSec = rawEnd.difference(start).inSeconds;
        if (spanSec > dur + 2) {
          // Session contained pause gaps: anchor interval at [end - dur, end]
          // so its active duration equals `dur` while preserving end timestamp.
          interval = (
            start: rawEnd.subtract(Duration(seconds: dur)),
            end: rawEnd,
          );
        } else {
          interval = (
            start: start,
            end: start.add(Duration(seconds: dur)),
          );
        }
      } else {
        interval = (
          start: start,
          end: start.add(Duration(seconds: dur)),
        );
      }
      intervals.add(interval);
    }

    return mergeUtcIntervals(intervals);
  }

  /// Merges arbitrary overlapping UTC intervals into disjoint sorted ranges.
  static List<({DateTime start, DateTime end})> mergeUtcIntervals(
    Iterable<({DateTime start, DateTime end})> raw,
  ) {
    final intervals = [
      for (final i in raw)
        if (i.end.isAfter(i.start))
          (start: i.start.toUtc(), end: i.end.toUtc()),
    ];
    if (intervals.isEmpty) return const [];

    intervals.sort((a, b) => a.start.compareTo(b.start));
    final merged = <({DateTime start, DateTime end})>[];
    var currentStart = intervals.first.start;
    var currentEnd = intervals.first.end;

    for (var i = 1; i < intervals.length; i++) {
      final next = intervals[i];
      if (!next.start.isAfter(currentEnd)) {
        if (next.end.isAfter(currentEnd)) {
          currentEnd = next.end;
        }
      } else {
        merged.add((start: currentStart, end: currentEnd));
        currentStart = next.start;
        currentEnd = next.end;
      }
    }
    merged.add((start: currentStart, end: currentEnd));
    return merged;
  }

  /// Sums total seconds across already-arbitrary intervals using union merge.
  static int mergedIntervalsSeconds(
    Iterable<({DateTime start, DateTime end})> intervals,
  ) {
    final merged = mergeUtcIntervals(intervals);
    var totalSeconds = 0;
    for (final span in merged) {
      totalSeconds += span.end.difference(span.start).inSeconds;
    }
    return totalSeconds;
  }

  /// Computes total focus seconds across [sessions] after merging overlapping
  /// time intervals so simultaneous or overlapping sessions never double-count.
  static int mergedFocusSeconds(Iterable<PomodoroSession> sessions) {
    final merged = mergeFocusIntervals(sessions);
    var totalSeconds = 0;
    for (final span in merged) {
      totalSeconds += span.end.difference(span.start).inSeconds;
    }
    return totalSeconds;
  }

  /// Counts only completed (non-interrupted) countdown focus pomodoros (derived for UI).
  static int countCompletedPomodoros(Iterable<PomodoroSession> sessions) {
    var count = 0;
    for (final s in sessions) {
      if (s.deletedAt != null || s.kind != 'focus') continue;
      if (s.mode == 'countdown' && s.completed && !s.wasInterrupted) {
        count++;
      }
    }
    return count;
  }

  /// Derives estimated pomodoro badge count for display only (never stored).
  static int derivedPomodoroCount({
    required int minutes,
    required int unitMinutes,
  }) {
    if (minutes <= 0 || unitMinutes <= 0) return 0;
    return (minutes / unitMinutes).ceil();
  }

  /// Computes net focus ratio: `focus / (focus + waste)`. Returns `1.0` if
  /// `focus > 0 && waste == 0`, or `0.0` when both are zero.
  static double netFocusRatio({
    required int focusMinutes,
    required int wastedMinutes,
  }) {
    final denom = focusMinutes + wastedMinutes;
    if (denom <= 0) return 0.0;
    return focusMinutes / denom;
  }

  /// Formats seconds as `MM:SS` (or `HH:MM:SS` if >= 60 minutes).
  static String formatDurationClock(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final hours = safe ~/ 3600;
    final mins = (safe % 3600) ~/ 60;
    final secs = safe % 60;
    if (hours > 0) {
      final m = mins.toString().padLeft(2, '0');
      final s = secs.toString().padLeft(2, '0');
      return '${hours.toString().padLeft(2, '0')}:$m:$s';
    }
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}
