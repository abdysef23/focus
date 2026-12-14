import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/logical_date.dart';
import '../../core/utils/utc_time.dart';
import '../local/database.dart';
import '../local/database_provider.dart';
import 'auth_repository.dart';

/// Offline-first repository for calendar events (`calendar_events`).
///
/// Events represent fixed appointments, lectures, and time blocks. They are
/// expanded virtually on read via [occursOnDate] (zero generated child rows)
/// and are strictly excluded from daily task completion percentages.
class CalendarEventsRepository {
  CalendarEventsRepository(this._db, {required this.userId});

  final AppDatabase _db;
  final String userId;

  static const Uuid _uuid = Uuid();

  /// Returns whether [event] occurs on calendar date [ymd] (`YYYY-MM-DD`).
  ///
  /// - Single-day events have `endDate == null && (daysOfWeek == null || empty)`
  ///   and match only `ymd == startDate`.
  /// - Date-range / repeating events match `startDate <= ymd <= (endDate ?? ∞)`
  ///   and, when `daysOfWeek` is non-empty, `LogicalDate.isoWeekday(ymd)` must
  ///   be contained in `daysOfWeek` (ISO 1=Mon .. 7=Sun).
  static bool occursOnDate(CalendarEvent event, String ymd) {
    if (event.deletedAt != null) return false;
    if (ymd.compareTo(event.startDate) < 0) return false;

    final days = event.daysOfWeek;
    final hasDays = days != null && days.isNotEmpty;
    if (event.endDate != null) {
      if (ymd.compareTo(event.endDate!) > 0) return false;
    } else if (!hasDays) {
      // Single-day non-repeating event.
      return ymd == event.startDate;
    }

    if (hasDays) {
      final weekday = LogicalDate.isoWeekday(ymd);
      if (!days.contains(weekday)) return false;
    }
    return true;
  }

  /// Watches all active (non-deleted) calendar events ordered by `startDate`,
  /// then `startTime`.
  Stream<List<CalendarEvent>> watchAllEvents() {
    return (_db.select(_db.calendarEvents)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.asc(t.startDate),
            (t) => OrderingTerm.asc(t.startTime),
          ]))
        .watch();
  }

  /// Virtually expands all active events matching [ymd], sorted by `startTime`.
  Stream<List<CalendarEvent>> watchEventsForDate(String ymd) {
    return watchAllEvents().map((all) {
      final matched = [
        for (final ev in all)
          if (occursOnDate(ev, ymd)) ev,
      ]..sort((a, b) => a.startTime.compareTo(b.startTime));
      return matched;
    });
  }

  static final RegExp _hhmmRegex = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');

  static ({
    String title,
    String startDate,
    String? endDate,
    String startTime,
    String endTime,
    List<int>? daysOfWeek,
    String? note,
  }) _validateAndNormalizeEvent({
    required String title,
    required String startDate,
    String? endDate,
    required String startTime,
    required String endTime,
    List<int>? daysOfWeek,
    String? note,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Title must not be empty');
    }
    LogicalDate.parseYmdUtc(startDate);
    if (endDate != null) {
      LogicalDate.parseYmdUtc(endDate);
      if (endDate.compareTo(startDate) < 0) {
        throw ArgumentError.value(
          endDate,
          'endDate',
          'endDate must be >= startDate',
        );
      }
    }
    final cleanStart = startTime.trim();
    final cleanEnd = endTime.trim();
    if (!_hhmmRegex.hasMatch(cleanStart)) {
      throw ArgumentError.value(startTime, 'startTime', 'Invalid HH:mm');
    }
    if (!_hhmmRegex.hasMatch(cleanEnd)) {
      throw ArgumentError.value(endTime, 'endTime', 'Invalid HH:mm');
    }
    if (cleanStart == cleanEnd) {
      throw ArgumentError.value(
        endTime,
        'endTime',
        'endTime must differ from startTime',
      );
    }
    final filteredDays = daysOfWeek == null
        ? const <int>[]
        : (daysOfWeek.where((d) => d >= 1 && d <= 7).toSet().toList()..sort());
    final cleanNote = note?.trim();

    return (
      title: trimmed,
      startDate: startDate,
      endDate: endDate,
      startTime: cleanStart,
      endTime: cleanEnd,
      daysOfWeek: filteredDays.isEmpty ? null : filteredDays,
      note: cleanNote == null || cleanNote.isEmpty ? null : cleanNote,
    );
  }

  /// Creates a new calendar event marked dirty (`isSynced = false`).
  Future<CalendarEvent> createEvent({
    required String title,
    required String startDate,
    String? endDate,
    required String startTime,
    required String endTime,
    List<int>? daysOfWeek,
    String? note,
  }) async {
    final normalized = _validateAndNormalizeEvent(
      title: title,
      startDate: startDate,
      endDate: endDate,
      startTime: startTime,
      endTime: endTime,
      daysOfWeek: daysOfWeek,
      note: note,
    );
    final now = UtcTime.now();
    final id = _uuid.v4();

    await _db.into(_db.calendarEvents).insert(
          CalendarEventsCompanion.insert(
            id: id,
            userId: userId,
            title: normalized.title,
            startDate: normalized.startDate,
            endDate: Value(normalized.endDate),
            startTime: normalized.startTime,
            endTime: normalized.endTime,
            daysOfWeek: Value(normalized.daysOfWeek),
            note: Value(normalized.note),
            createdAt: now,
            updatedAt: now,
            isSynced: const Value(false),
          ),
        );

    return (_db.select(_db.calendarEvents)..where((t) => t.id.equals(id)))
        .getSingle();
  }

  /// Updates an existing calendar event and marks it dirty (`isSynced = false`).
  Future<void> updateEvent({
    required String id,
    required String title,
    required String startDate,
    String? endDate,
    required String startTime,
    required String endTime,
    List<int>? daysOfWeek,
    String? note,
  }) async {
    final normalized = _validateAndNormalizeEvent(
      title: title,
      startDate: startDate,
      endDate: endDate,
      startTime: startTime,
      endTime: endTime,
      daysOfWeek: daysOfWeek,
      note: note,
    );
    final now = UtcTime.now();

    await (_db.update(_db.calendarEvents)..where((t) => t.id.equals(id))).write(
      CalendarEventsCompanion(
        title: Value(normalized.title),
        startDate: Value(normalized.startDate),
        endDate: Value(normalized.endDate),
        startTime: Value(normalized.startTime),
        endTime: Value(normalized.endTime),
        daysOfWeek: Value(normalized.daysOfWeek),
        note: Value(normalized.note),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }

  /// Soft-deletes a calendar event so tombstone sync propagates.
  Future<void> deleteEvent(String id) async {
    final now = UtcTime.now();
    await (_db.update(_db.calendarEvents)..where((t) => t.id.equals(id))).write(
      CalendarEventsCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isSynced: const Value(false),
      ),
    );
  }
}

final calendarEventsRepositoryProvider =
    Provider<CalendarEventsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final userId = ref.watch(activeUserIdProvider);
  return CalendarEventsRepository(db, userId: userId);
});

final allCalendarEventsStreamProvider =
    StreamProvider<List<CalendarEvent>>((ref) {
  return ref.watch(calendarEventsRepositoryProvider).watchAllEvents();
});

final calendarEventsForDateProvider =
    StreamProvider.family<List<CalendarEvent>, String>((ref, ymd) {
  return ref.watch(calendarEventsRepositoryProvider).watchEventsForDate(ymd);
});
