import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/design_directions.dart';
import '../../../core/utils/logical_date.dart';
import '../../../data/local/database.dart';
import '../../../data/repositories/calendar_events_repository.dart';
import '../../../data/repositories/today_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../shared/quick_add_sheet.dart';

/// 5D-4 Visual Calendar Grid displaying fixed [CalendarEvent]s on an hourly
/// timeline (`06:00`–`23:00`) with a top strip for day tasks and tap-to-add
/// hour slots. Shows 3 consecutive days on mobile (`< 840px`) and 7 days on
/// wide/desktop viewports (`>= 840px`).
class VisualCalendarGrid extends ConsumerWidget {
  const VisualCalendarGrid({
    super.key,
    required this.todayDate,
    required this.selectedDate,
    required this.viewedWeekDates,
    required this.weekStartDay,
    required this.weekTasksMap,
    required this.onSelectDate,
  });

  final String todayDate;
  final String selectedDate;
  final List<String> viewedWeekDates;
  final int weekStartDay;
  final Map<String, List<TaskWithSubtasks>> weekTasksMap;
  final ValueChanged<String> onSelectDate;

  static const int startHour = 6;
  static const int endHour = 23;
  static const int totalHours = endHour - startHour + 1; // 18 hours
  static const double hourHeight = 48.0;

  static List<String> visibleDatesForWidth({
    required List<String> weekDates,
    required String selectedDate,
    required double maxWidth,
  }) {
    if (maxWidth >= 840 || weekDates.length <= 3) return weekDates;
    final idx = weekDates.indexOf(selectedDate);
    final start = idx < 0 ? 0 : idx.clamp(0, weekDates.length - 3);
    return weekDates.sublist(start, start + 3);
  }

  static int? _minutesFromMidnight(String hhmm) {
    final parts = hhmm.trim().split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return h * 60 + m;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final allEvents =
        ref.watch(allCalendarEventsStreamProvider).value ??
            const <CalendarEvent>[];

    return LayoutBuilder(
      builder: (context, constraints) {
        final visibleDates = visibleDatesForWidth(
          weekDates: viewedWeekDates,
          selectedDate: selectedDate,
          maxWidth: constraints.maxWidth,
        );

        return Card(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Text(
                  l10n.planningGridTapHint,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              // Day column headers + top day tasks strip
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: tokens.borderColor),
                  ),
                ),
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: 50),
                    for (final ymd in visibleDates)
                      Expanded(
                        child: _GridDayColumnHeader(
                          ymd: ymd,
                          localeName: localeName,
                          isSelected: ymd == selectedDate,
                          isToday: ymd == todayDate,
                          tasks: (weekTasksMap[ymd] ?? const <TaskWithSubtasks>[])
                              .where((t) => !t.effectiveCompleted)
                              .toList(),
                          onTap: () => onSelectDate(ymd),
                        ),
                      ),
                  ],
                ),
              ),
              // Scrollable hourly grid (06:00 .. 23:00)
              Expanded(
                child: SingleChildScrollView(
                  child: SizedBox(
                    height: totalHours * hourHeight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hour labels gutter
                        SizedBox(
                          width: 50,
                          child: Column(
                            children: [
                              for (var h = startHour; h <= endHour; h++)
                                SizedBox(
                                  height: hourHeight,
                                  child: Align(
                                    alignment: Alignment.topCenter,
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: Text(
                                          '${h.toString().padLeft(2, '0')}:00',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            fontSize: 10,
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        // Day columns
                        for (final ymd in visibleDates)
                          Expanded(
                            child: _GridDayTimelineColumn(
                              ymd: ymd,
                              todayDate: todayDate,
                              weekStartDay: weekStartDay,
                              events: [
                                for (final ev in allEvents)
                                  if (CalendarEventsRepository.occursOnDate(
                                    ev,
                                    ymd,
                                  ))
                                    ev,
                              ],
                              borderColor: tokens.borderColor,
                              eventColor: theme.colorScheme.secondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GridDayColumnHeader extends StatelessWidget {
  const _GridDayColumnHeader({
    required this.ymd,
    required this.localeName,
    required this.isSelected,
    required this.isToday,
    required this.tasks,
    required this.onTap,
  });

  final String ymd;
  final String localeName;
  final bool isSelected;
  final bool isToday;
  final List<TaskWithSubtasks> tasks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final dt = LogicalDate.parseYmdUtc(ymd);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(tokens.chipRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? theme.colorScheme.primary
                    : isToday
                        ? theme.colorScheme.primary.withValues(alpha: 0.12)
                        : Colors.transparent,
                borderRadius: BorderRadius.circular(tokens.chipRadius),
              ),
              child: Text(
                '${DateFormat.E(localeName).format(dt)} ${dt.day}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.planningDayTasksHeader(tasks.length),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (tasks.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  tasks.first.task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GridDayTimelineColumn extends ConsumerWidget {
  const _GridDayTimelineColumn({
    required this.ymd,
    required this.todayDate,
    required this.weekStartDay,
    required this.events,
    required this.borderColor,
    required this.eventColor,
  });

  final String ymd;
  final String todayDate;
  final int weekStartDay;
  final List<CalendarEvent> events;
  final Color borderColor;
  final Color eventColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    const gridMinStart = VisualCalendarGrid.startHour * 60;
    const gridMinEnd = (VisualCalendarGrid.endHour + 1) * 60;

    return Container(
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: borderColor.withValues(alpha: 0.6)),
        ),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              for (var h = VisualCalendarGrid.startHour;
                  h <= VisualCalendarGrid.endHour;
                  h++)
                InkWell(
                  key: ValueKey('grid-slot-$ymd-$h'),
                  onTap: () {
                    final startStr = '${h.toString().padLeft(2, '0')}:00';
                    final endStr = h >= 23
                        ? '23:59'
                        : '${(h + 1).toString().padLeft(2, '0')}:00';
                    showUnifiedQuickAddSheet(
                      context,
                      ref,
                      todayDate: todayDate,
                      weekStartDay: weekStartDay,
                      initialKind: QuickAddKind.event,
                      initialDestination: QuickAddDestination.pickDate,
                      initialCustomDate: ymd,
                      initialStartTime: startStr,
                      initialEndTime: endStr,
                    );
                  },
                  child: Container(
                    height: VisualCalendarGrid.hourHeight,
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: borderColor.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          for (final ev in events)
            Builder(
              builder: (_) {
                final sMin = VisualCalendarGrid._minutesFromMidnight(ev.startTime);
                final eMin = VisualCalendarGrid._minutesFromMidnight(ev.endTime);
                if (sMin == null ||
                    eMin == null ||
                    eMin <= sMin ||
                    eMin <= gridMinStart) {
                  return const SizedBox.shrink();
                }
                final clampedStart = sMin.clamp(gridMinStart, gridMinEnd - 15);
                final clampedEnd = eMin.clamp(clampedStart + 15, gridMinEnd);
                final top = ((clampedStart - gridMinStart) / 60.0) *
                    VisualCalendarGrid.hourHeight;
                final height = math.max(
                  22.0,
                  ((clampedEnd - clampedStart) / 60.0) *
                      VisualCalendarGrid.hourHeight,
                );
                return Positioned(
                  top: top,
                  left: 2,
                  right: 2,
                  height: height,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: eventColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: eventColor.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          ev.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: eventColor,
                          ),
                        ),
                        if (height >= 36)
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '${ev.startTime}–${ev.endTime}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 9,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
