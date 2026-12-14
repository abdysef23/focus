/// Pure calendar/logical-date helpers using `YYYY-MM-DD` strings.
///
/// Dates are computed using the user's `day_cutoff_hour` once at record
/// creation and stored as plain `YYYY-MM-DD` strings without timezone shifts.
abstract final class LogicalDate {
  static const int maxBackfillSpanDays = 3650;

  /// Computes the logical `YYYY-MM-DD` date for [localInstant] given
  /// [dayCutoffHour] (0..23).
  static String computeLogicalDate(
    DateTime localInstant,
    int dayCutoffHour,
  ) {
    final local = localInstant.isUtc ? localInstant.toLocal() : localInstant;
    final effective = local.hour < dayCutoffHour
        ? DateTime(local.year, local.month, local.day - 1)
        : DateTime(local.year, local.month, local.day);
    return formatYmd(effective);
  }

  /// Formats [date] as `YYYY-MM-DD` using its calendar components.
  static String formatYmd(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses `YYYY-MM-DD` into a UTC midnight [DateTime] for safe day math.
  static DateTime parseYmdUtc(String ymd) {
    final parts = ymd.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid YYYY-MM-DD date: $ymd');
    }
    return DateTime.utc(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Adds [days] calendar days to [ymd] and returns `YYYY-MM-DD`.
  static String addDays(String ymd, int days) {
    final dt = parseYmdUtc(ymd).add(Duration(days: days));
    return formatYmd(dt);
  }

  /// Whole calendar days from [fromYmd] to [toYmd] (`toYmd - fromYmd`).
  static int daysBetween(String fromYmd, String toYmd) {
    final from = parseYmdUtc(fromYmd);
    final to = parseYmdUtc(toYmd);
    return to.difference(from).inDays;
  }

  /// ISO weekday `1` (Monday) .. `7` (Sunday) for [ymd].
  static int isoWeekday(String ymd) => parseYmdUtc(ymd).weekday;

  /// Computes the week-start `YYYY-MM-DD` containing [ymd] for ISO [weekStartDay]
  /// (`1` = Monday .. `6` = Saturday .. `7` = Sunday).
  static String weekStartFor(String ymd, {int weekStartDay = 6}) {
    final wd = isoWeekday(ymd);
    final delta = (wd - weekStartDay + 7) % 7;
    return addDays(ymd, -delta);
  }

  /// Returns all 7 ordered `YYYY-MM-DD` dates for the week containing [ymd].
  static List<String> weekDatesFor(String ymd, {int weekStartDay = 6}) {
    final start = weekStartFor(ymd, weekStartDay: weekStartDay);
    return [for (var i = 0; i < 7; i++) addDays(start, i)];
  }

  /// Generates exclusive-end or inclusive list of missed dates strictly between
  /// [fromYmd] and [toYmd], i.e., `(fromYmd, toYmd)`.
  static List<String> datesBetweenExclusive(String fromYmd, String toYmd) {
    final diff = daysBetween(fromYmd, toYmd);
    if (diff <= 1) return const [];
    final bounded = diff > maxBackfillSpanDays ? maxBackfillSpanDays : diff;
    return [
      for (var i = 1; i < bounded; i++) addDays(fromYmd, i),
    ];
  }
}
