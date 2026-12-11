/// Utilities for enforcing UTC-only timestamps across the application.
abstract final class UtcTime {
  /// Returns the current instant strictly in UTC.
  static DateTime now() => DateTime.now().toUtc();

  /// Normalizes any [DateTime] to UTC.
  static DateTime normalize(DateTime value) =>
      value.isUtc ? value : value.toUtc();

  /// Formats [value] as a UTC ISO-8601 string.
  static String toIso(DateTime value) => normalize(value).toIso8601String();

  /// Parses an ISO-8601 string and guarantees a UTC [DateTime].
  static DateTime fromIso(String raw) => DateTime.parse(raw).toUtc();
}
