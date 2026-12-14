import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/theme/design_directions.dart';
import '../../core/theme/project_visuals.dart';
import '../../core/utils/daily_capacity_math.dart';
import '../../core/utils/logical_date.dart';
import '../../data/local/database.dart';
import '../../data/repositories/calendar_events_repository.dart';
import '../../data/repositories/projects_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../events/events_screen.dart';
import '../recurring/recurring_tasks_screen.dart';
import '../shared/quick_add_sheet.dart';
import '../shared/task_move_helper.dart';
import '../timer/focus_timer_screen.dart';
import '../timer/timer_controller.dart';
import '../today/today_providers.dart';
import '../today/widgets/today_sheets.dart';
import '../today/widgets/weekly_review_sheet.dart';
import 'widgets/visual_calendar_grid.dart';

/// Unified Planning tab combining:
/// 0. Week Strip (Sat->Fri) + Selected Day + Unplanned (This Week & Inbox)
/// 1. Someday (`someday` bucket)
/// 2. Routines & Events
class PlanningScreen extends ConsumerStatefulWidget {
  const PlanningScreen({super.key});

  @override
  ConsumerState<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends ConsumerState<PlanningScreen> {
  int _selectedSubTab = 0;
  int _weekOffset = 0;
  String? _selectedDate;
  bool _gridView = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final todayAsync = ref.watch(logicalTodayProvider);
    final settings = ref.watch(userSettingsStreamProvider).value;
    final weekStartDay = settings?.weekStartDay ?? 6;
    final projectsAsync = ref.watch(projectsWithStatsStreamProvider(false));
    final projectById = <String, Project>{
      for (final item in projectsAsync.value ?? const <ProjectWithStats>[])
        item.project.id: item.project,
    };

    return todayAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(err.toString())),
      data: (todayDate) {
        final selectedDate = _selectedDate ?? todayDate;
        final currentWeekStart = LogicalDate.weekStartFor(
          todayDate,
          weekStartDay: weekStartDay,
        );
        final viewedWeekStart = LogicalDate.addDays(
          currentWeekStart,
          _weekOffset * 7,
        );
        final viewedWeekDates = [
          for (var i = 0; i < 7; i++) LogicalDate.addDays(viewedWeekStart, i),
        ];

        return Scaffold(
          floatingActionButton: _selectedSubTab == 2
              ? null
              : FloatingActionButton(
                  heroTag: 'planning-fab',
                  onPressed: () {
                    final dest = switch (_selectedSubTab) {
                      1 => QuickAddDestination.someday,
                      _ => selectedDate == todayDate
                          ? QuickAddDestination.today
                          : selectedDate == LogicalDate.addDays(todayDate, 1)
                              ? QuickAddDestination.tomorrow
                              : QuickAddDestination.pickDate,
                    };
                    showUnifiedQuickAddSheet(
                      context,
                      ref,
                      todayDate: todayDate,
                      weekStartDay: weekStartDay,
                      initialDestination: dest,
                      initialCustomDate: selectedDate,
                    );
                  },
                  tooltip: l10n.todayAddTaskButton,
                  child: const Icon(Icons.add_rounded),
                ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  tokens.pagePadding,
                  tokens.itemSpacing,
                  tokens.pagePadding,
                  tokens.itemSpacing * 0.5,
                ),
                child: Center(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SegmentedButton<int>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment<int>(
                          value: 0,
                          icon: const Icon(
                            Icons.calendar_view_week_rounded,
                            size: 18,
                          ),
                          label: Text(l10n.planningScheduleTab),
                        ),
                        ButtonSegment<int>(
                          value: 1,
                          icon: const Icon(Icons.upcoming_outlined, size: 18),
                          label: Text(l10n.planningSomedayTab),
                        ),
                        ButtonSegment<int>(
                          value: 2,
                          icon: const Icon(Icons.repeat_rounded, size: 18),
                          label: Text(l10n.planningRoutinesTab),
                        ),
                      ],
                      selected: {_selectedSubTab},
                      onSelectionChanged: (sel) =>
                          setState(() => _selectedSubTab = sel.first),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 920),
                    child: switch (_selectedSubTab) {
                      0 => _ScheduleAndUnplannedView(
                          todayDate: todayDate,
                          selectedDate: selectedDate,
                          currentWeekStart: currentWeekStart,
                          viewedWeekStart: viewedWeekStart,
                          viewedWeekDates: viewedWeekDates,
                          weekStartDay: weekStartDay,
                          projectById: projectById,
                          gridView: _gridView,
                          onToggleGridView: (v) =>
                              setState(() => _gridView = v),
                          onSelectDate: (ymd) =>
                              setState(() => _selectedDate = ymd),
                          onPrevWeek: () => setState(() {
                            _weekOffset -= 1;
                            _selectedDate = LogicalDate.addDays(
                              currentWeekStart,
                              _weekOffset * 7,
                            );
                          }),
                          onNextWeek: () => setState(() {
                            _weekOffset += 1;
                            _selectedDate = LogicalDate.addDays(
                              currentWeekStart,
                              _weekOffset * 7,
                            );
                          }),
                          onResetToday: () => setState(() {
                            _weekOffset = 0;
                            _selectedDate = todayDate;
                          }),
                        ),
                      1 => _SomedayBucketView(
                          todayDate: todayDate,
                          weekStartDay: weekStartDay,
                          projectById: projectById,
                        ),
                      _ => _RoutinesAndEventsView(todayDate: todayDate),
                    },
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

class _ScheduleAndUnplannedView extends ConsumerWidget {
  const _ScheduleAndUnplannedView({
    required this.todayDate,
    required this.selectedDate,
    required this.currentWeekStart,
    required this.viewedWeekStart,
    required this.viewedWeekDates,
    required this.weekStartDay,
    required this.projectById,
    required this.gridView,
    required this.onToggleGridView,
    required this.onSelectDate,
    required this.onPrevWeek,
    required this.onNextWeek,
    required this.onResetToday,
  });

  final String todayDate;
  final String selectedDate;
  final String currentWeekStart;
  final String viewedWeekStart;
  final List<String> viewedWeekDates;
  final int weekStartDay;
  final Map<String, Project> projectById;
  final bool gridView;
  final ValueChanged<bool> onToggleGridView;
  final ValueChanged<String> onSelectDate;
  final VoidCallback onPrevWeek;
  final VoidCallback onNextWeek;
  final VoidCallback onResetToday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final localeName = Localizations.localeOf(context).toLanguageTag();

    final weekTasksAsync = ref.watch(
      weekScheduledTasksStreamProvider(
        (startDate: viewedWeekDates.first, endDate: viewedWeekDates.last),
      ),
    );
    final dayTasksAsync = ref.watch(dayTasksStreamProvider(selectedDate));
    final dayEventsAsync =
        ref.watch(calendarEventsForDateProvider(selectedDate));
    final thisWeekAsync = ref.watch(
      bucketTasksStreamProvider(
        (bucket: 'this_week', plannedWeekStart: viewedWeekStart),
      ),
    );
    final inboxAsync = ref.watch(
      bucketTasksStreamProvider((bucket: 'inbox', plannedWeekStart: null)),
    );

    final weekMap =
        weekTasksAsync.value ?? const <String, List<TaskWithSubtasks>>{};
    final dayTasks = dayTasksAsync.value ?? const <TaskWithSubtasks>[];
    final dayEvents = dayEventsAsync.value ?? const <CalendarEvent>[];
    final thisWeekTasks = thisWeekAsync.value ?? const <TaskWithSubtasks>[];
    final inboxTasks = inboxAsync.value ?? const <TaskWithSubtasks>[];
    final leftovers = ref
            .watch(previousWeekLeftoversStreamProvider(currentWeekStart))
            .value ??
        const <TaskWithSubtasks>[];
    final selectedDayLog = ref.watch(dailyLogStreamProvider(selectedDate)).value;
    final settings = ref.watch(userSettingsStreamProvider).value;
    final capacity = DailyCapacityMath.compute(
      dayTasks: dayTasks,
      dayEvents: dayEvents,
      dailyFocusBudgetMin: settings?.dailyFocusBudgetMin ?? 360,
      effectiveDayHours: settings?.effectiveDayHours ?? 8,
      isOffDay: selectedDayLog?.dayType == 'off',
    );

    final viewToggle = SegmentedButton<bool>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment<bool>(
          value: false,
          icon: const Icon(Icons.view_agenda_outlined, size: 16),
          label: Text(l10n.planningViewLists),
        ),
        ButtonSegment<bool>(
          value: true,
          icon: const Icon(Icons.calendar_view_day_outlined, size: 16),
          label: Text(l10n.planningViewGrid),
        ),
      ],
      selected: {gridView},
      onSelectionChanged: (sel) => onToggleGridView(sel.first),
    );

    final weekNavRow = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onPrevWeek,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: InkWell(
                onTap: onResetToday,
                borderRadius: BorderRadius.circular(tokens.chipRadius),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${viewedWeekDates.first} → ${viewedWeekDates.last}',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: onNextWeek,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Center(child: viewToggle),
      ],
    );

    if (gridView) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.pagePadding,
          tokens.itemSpacing * 0.5,
          tokens.pagePadding,
          tokens.pagePadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding * 0.75),
                child: weekNavRow,
              ),
            ),
            SizedBox(height: tokens.itemSpacing * 0.75),
            Expanded(
              child: VisualCalendarGrid(
                todayDate: todayDate,
                selectedDate: selectedDate,
                viewedWeekDates: viewedWeekDates,
                weekStartDay: weekStartDay,
                weekTasksMap: weekMap,
                onSelectDate: onSelectDate,
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.pagePadding,
        tokens.itemSpacing * 0.5,
        tokens.pagePadding,
        96,
      ),
      children: [
        // Week navigation + horizontal Saturday -> Friday Week Strip
        Card(
          child: Padding(
            padding: EdgeInsets.all(tokens.cardPadding * 0.85),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                weekNavRow,
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final ymd in viewedWeekDates)
                      Expanded(
                        child: _WeekDayCell(
                          ymd: ymd,
                          localeName: localeName,
                          isSelected: ymd == selectedDate,
                          isToday: ymd == todayDate,
                          taskCount: weekMap[ymd]
                                  ?.where((t) => !t.effectiveCompleted)
                                  .length ??
                              0,
                          onTap: () => onSelectDate(ymd),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: tokens.itemSpacing),

        _DailyCapacityBar(summary: capacity),
        SizedBox(height: tokens.itemSpacing),

        // Selected Day Events & Tasks
        Card(
          child: Padding(
            padding: EdgeInsets.all(tokens.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DateFormat.yMMMMEEEEd(localeName)
                            .format(LogicalDate.parseYmdUtc(selectedDate)),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.todayAddTaskButton,
                      onPressed: () => showUnifiedQuickAddSheet(
                        context,
                        ref,
                        todayDate: todayDate,
                        weekStartDay: weekStartDay,
                        initialDestination: QuickAddDestination.pickDate,
                        initialCustomDate: selectedDate,
                      ),
                      icon: const Icon(Icons.add_circle_outline_rounded),
                    ),
                  ],
                ),
                if (dayEvents.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final ev in dayEvents)
                        Chip(
                          avatar: Icon(
                            Icons.event_rounded,
                            size: 16,
                            color: theme.colorScheme.secondary,
                          ),
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text('${ev.startTime}–${ev.endTime} '),
                              ),
                              Flexible(
                                child: Text(
                                  ev.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                if (dayTasks.isEmpty)
                  Text(
                    l10n.todayEmptyTasksTitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  Column(
                    children: [
                      for (final item in dayTasks) ...[
                        _PlanningTaskTile(
                          item: item,
                          project: item.task.projectId != null
                              ? projectById[item.task.projectId!]
                              : null,
                          todayDate: todayDate,
                          weekStartDay: weekStartDay,
                        ),
                        SizedBox(height: tokens.itemSpacing * 0.6),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: tokens.itemSpacing),

        if (leftovers.isNotEmpty) ...[
          Card(
            child: ListTile(
              leading: Icon(
                Icons.history_edu_rounded,
                color: tokens.warningAmberColor,
              ),
              title: Text(
                l10n.weeklyReviewLeftoversTitle(leftovers.length),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(l10n.weeklyReviewBannerSubtitle),
              trailing: FilledButton.tonal(
                onPressed: () => showWeeklyReviewSheet(
                  context,
                  todayDate: todayDate,
                  weekStartDate: currentWeekStart,
                ),
                child: Text(l10n.weeklyReviewBannerTitle),
              ),
              onTap: () => showWeeklyReviewSheet(
                context,
                todayDate: todayDate,
                weekStartDate: currentWeekStart,
              ),
            ),
          ),
          SizedBox(height: tokens.itemSpacing),
        ],

        // Unified Unplanned section: This Week + Inbox (empty groups collapsed to 1 line)
        Card(
          child: Padding(
            padding: EdgeInsets.all(tokens.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.planningUnplannedSection,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: tokens.itemSpacing * 0.75),

                // Group A: This Week
                Row(
                  children: [
                    Icon(
                      Icons.date_range_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${l10n.planningThisWeekHeader} (${thisWeekTasks.length})',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.todayAddTaskButton,
                      onPressed: () => showUnifiedQuickAddSheet(
                        context,
                        ref,
                        todayDate: todayDate,
                        weekStartDay: weekStartDay,
                        initialDestination: QuickAddDestination.thisWeek,
                      ),
                      icon: const Icon(Icons.add_rounded, size: 20),
                    ),
                  ],
                ),
                if (thisWeekTasks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l10n.planningThisWeekEmptyCompact,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  for (final item in thisWeekTasks) ...[
                    _PlanningTaskTile(
                      item: item,
                      project: item.task.projectId != null
                          ? projectById[item.task.projectId!]
                          : null,
                      todayDate: todayDate,
                      weekStartDay: weekStartDay,
                    ),
                    SizedBox(height: tokens.itemSpacing * 0.6),
                  ],

                const Divider(height: 16),

                // Group B: Inbox
                Row(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 18,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${l10n.inboxTitle} (${inboxTasks.length})',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.todayAddTaskButton,
                      onPressed: () => showUnifiedQuickAddSheet(
                        context,
                        ref,
                        todayDate: todayDate,
                        weekStartDay: weekStartDay,
                        initialDestination: QuickAddDestination.inbox,
                      ),
                      icon: const Icon(Icons.add_rounded, size: 20),
                    ),
                  ],
                ),
                if (inboxTasks.isEmpty)
                  Text(
                    l10n.planningInboxEmptyCompact,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  for (final item in inboxTasks) ...[
                    _PlanningTaskTile(
                      item: item,
                      project: item.task.projectId != null
                          ? projectById[item.task.projectId!]
                          : null,
                      todayDate: todayDate,
                      weekStartDay: weekStartDay,
                    ),
                    SizedBox(height: tokens.itemSpacing * 0.6),
                  ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WeekDayCell extends StatelessWidget {
  const _WeekDayCell({
    required this.ymd,
    required this.localeName,
    required this.isSelected,
    required this.isToday,
    required this.taskCount,
    required this.onTap,
  });

  final String ymd;
  final String localeName;
  final bool isSelected;
  final bool isToday;
  final int taskCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final dt = LogicalDate.parseYmdUtc(ymd);
    final shortDay = DateFormat.E(localeName).format(dt);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(tokens.chipRadius),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary
              : isToday
                  ? theme.colorScheme.primary.withValues(alpha: 0.10)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(tokens.chipRadius),
          border: isToday && !isSelected
              ? Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: 0.45),
                )
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              shortDay,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${dt.day}',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            SizedBox(
              height: 6,
              child: taskCount > 0
                  ? Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.primary,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _SomedayBucketView extends ConsumerWidget {
  const _SomedayBucketView({
    required this.todayDate,
    required this.weekStartDay,
    required this.projectById,
  });

  final String todayDate;
  final int weekStartDay;
  final Map<String, Project> projectById;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final somedayAsync = ref.watch(
      bucketTasksStreamProvider((bucket: 'someday', plannedWeekStart: null)),
    );

    return somedayAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(e.toString())),
      data: (items) {
        if (items.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(tokens.pagePadding),
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(tokens.cardPadding),
                  child: Text(
                    l10n.planningSomedayEmpty,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          );
        }

        return ListView.separated(
          padding: EdgeInsets.fromLTRB(
            tokens.pagePadding,
            tokens.itemSpacing * 0.5,
            tokens.pagePadding,
            96,
          ),
          itemCount: items.length,
          separatorBuilder: (_, _) => SizedBox(height: tokens.itemSpacing * 0.6),
          itemBuilder: (_, index) {
            final item = items[index];
            return _PlanningTaskTile(
              item: item,
              project: item.task.projectId != null
                  ? projectById[item.task.projectId!]
                  : null,
              todayDate: todayDate,
              weekStartDay: weekStartDay,
            );
          },
        );
      },
    );
  }
}

class _RoutinesAndEventsView extends ConsumerWidget {
  const _RoutinesAndEventsView({required this.todayDate});

  final String todayDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final eventsAsync = ref.watch(allCalendarEventsStreamProvider);
    final recurringAsync = ref.watch(recurringTemplatesStreamProvider);
    final eventCount = eventsAsync.value?.length ?? 0;
    final templateCount = recurringAsync.value?.length ?? 0;

    return ListView(
      padding: EdgeInsets.all(tokens.pagePadding),
      children: [
        Card(
          child: ListTile(
            leading: Icon(
              Icons.event_note_rounded,
              color: theme.colorScheme.secondary,
            ),
            title: Text(l10n.hubEventsTitle),
            subtitle: Text('${l10n.hubEventsSubtitle} ($eventCount)'),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => EventsScreen(logicalTodayDate: todayDate),
              ),
            ),
          ),
        ),
        SizedBox(height: tokens.itemSpacing),
        Card(
          child: ListTile(
            leading: Icon(
              Icons.repeat_rounded,
              color: theme.colorScheme.primary,
            ),
            title: Text(l10n.hubRecurringTitle),
            subtitle: Text('$templateCount'),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    RecurringTasksScreen(logicalTodayDate: todayDate),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PlanningTaskTile extends ConsumerWidget {
  const _PlanningTaskTile({
    required this.item,
    required this.project,
    required this.todayDate,
    required this.weekStartDay,
  });

  final TaskWithSubtasks item;
  final Project? project;
  final String todayDate;
  final int weekStartDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final task = item.task;
    final completed = item.effectiveCompleted;
    final activeTimer = ref.watch(
      timerControllerProvider.select(
        (s) => (
          active: s.status == TimerStatus.running ||
              s.status == TimerStatus.paused,
          taskId: s.taskId,
        ),
      ),
    );

    Future<void> toggle(String taskId, bool val) async {
      try {
        await ref.read(todayRepositoryProvider).toggleTaskCompletion(
              taskId: taskId,
              isCompleted: val,
            );
        ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      } on FrozenDayException {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)));
      }
    }

    Future<void> softDelete(String taskId) async {
      try {
        await ref.read(todayRepositoryProvider).softDeleteTask(taskId);
        ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      } on FrozenDayException {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)));
      }
    }

    Future<void> editTask(TaskItem target) async {
      final projects = [
        for (final p in ref.read(projectsWithStatsStreamProvider(false)).value ??
            const <ProjectWithStats>[])
          p.project,
      ];
      final result = await showTaskEditorSheet(
        context,
        task: target,
        projects: projects,
      );
      if (result == null || !context.mounted) return;
      try {
        final repo = ref.read(todayRepositoryProvider);
        await repo.updateTask(
          taskId: target.id,
          title: result.title,
          projectId: result.projectId,
          clearProjectId: result.projectId == null,
          estimatedMinutes: result.estimatedMinutes,
          customPomodoroMin: result.customPomodoroMin,
          clearCustomPomodoroMin: result.customPomodoroMin == null,
          priority: result.priority,
          note: result.note,
          clearNote: result.note == null,
        );
        if (result.rescheduleDate != null &&
            result.rescheduleDate != target.date) {
          await repo.rescheduleTaskDate(
            taskId: target.id,
            targetDate: result.rescheduleDate!,
          );
        }
        ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      } on FrozenDayException {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)));
      }
    }

    Future<void> addSubtask(TaskItem parent) async {
      final title = await showAddTaskDialog(context, isSubtask: true);
      if (title == null || !context.mounted) return;
      try {
        await ref.read(todayRepositoryProvider).addTask(
              date: parent.date ?? todayDate,
              title: title,
              parentTaskId: parent.id,
            );
        if (context.mounted) {
          ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
        }
      } on FrozenDayException {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)));
      }
    }

    Future<void> startFocus(TaskItem target) async {
      final allowed =
          await ref.read(timerControllerProvider.notifier).startOrSwitchTask(
                taskId: target.id,
                taskTitle: target.title,
                projectId: target.projectId,
                customPomodoroMin: target.customPomodoroMin,
              );
      if (!context.mounted) return;
      if (!allowed) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(content: Text(l10n.timerStopFirstToSwitchTask)),
          );
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const FocusTimerScreen(),
        ),
      );
    }

    final est = item.effectiveEstimatedMinutes;
    final tile = Container(
      padding: EdgeInsets.all(tokens.cardPadding * 0.7),
      decoration: BoxDecoration(
        color: tokens.subtleSurface,
        borderRadius: BorderRadius.circular(tokens.cardRadius * 0.85),
        border: Border.all(color: tokens.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (item.hasSubtasks)
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(
                    completed
                        ? Icons.check_circle_rounded
                        : Icons.checklist_rtl_rounded,
                    color: completed
                        ? tokens.successColor
                        : theme.colorScheme.primary,
                  ),
                )
              else
                Checkbox(
                  value: completed,
                  onChanged: (v) => toggle(task.id, v ?? false),
                ),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                  onTap: () => editTask(task),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration: completed && !item.hasSubtasks
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        if (project != null || est > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Wrap(
                              spacing: 6,
                              children: [
                                if (project != null)
                                  Text(
                                    project!.name,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: ProjectVisuals.parseColor(
                                        project!.colorHex,
                                      ),
                                    ),
                                  ),
                                if (est > 0)
                                  Text(
                                    '${est}m',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (!completed) ...[
                IconButton(
                  tooltip: l10n.quickMoveTooltip,
                  icon: const Icon(Icons.drive_file_move_outlined, size: 20),
                  onPressed: () => showQuickMoveSheet(
                    context,
                    ref,
                    task: task,
                    todayDate: todayDate,
                    weekStartDay: weekStartDay,
                  ),
                ),
                IconButton(
                  tooltip:
                      activeTimer.active && activeTimer.taskId != task.id
                          ? l10n.timerStopFirstToSwitchTask
                          : l10n.todayStartPomodoro,
                  icon: Icon(
                    Icons.play_circle_filled_rounded,
                    color: activeTimer.active && activeTimer.taskId != task.id
                        ? theme.disabledColor
                        : theme.colorScheme.primary,
                  ),
                  onPressed:
                      activeTimer.active && activeTimer.taskId != task.id
                          ? null
                          : () => startFocus(task),
                ),
              ],
              PopupMenuButton<String>(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                onSelected: (v) {
                  if (v == 'edit') editTask(task);
                  if (v == 'subtask') addSubtask(task);
                  if (v == 'move') {
                    showQuickMoveSheet(
                      context,
                      ref,
                      task: task,
                      todayDate: todayDate,
                      weekStartDay: weekStartDay,
                    );
                  }
                  if (v == 'delete') softDelete(task.id);
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text(l10n.todayEditTaskTitle),
                  ),
                  PopupMenuItem(
                    value: 'subtask',
                    child: Text(l10n.todayAddSubtaskTooltip),
                  ),
                  PopupMenuItem(
                    value: 'move',
                    child: Text(l10n.quickMoveTooltip),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(l10n.todayDeleteTaskTooltip),
                  ),
                ],
              ),
            ],
          ),
          if (item.hasSubtasks) ...[
            const SizedBox(height: 4),
            for (final sub in item.subtasks)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 20),
                child: Row(
                  children: [
                    Checkbox(
                      value: sub.isCompleted,
                      onChanged: (v) => toggle(sub.id, v ?? false),
                    ),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(tokens.chipRadius),
                        onTap: () => editTask(sub),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          child: Text(
                            sub.title,
                            style: theme.textTheme.bodySmall?.copyWith(
                              decoration: sub.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (!sub.isCompleted)
                      IconButton(
                        tooltip:
                            activeTimer.active && activeTimer.taskId != sub.id
                                ? l10n.timerStopFirstToSwitchTask
                                : l10n.todayStartPomodoro,
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                        icon: Icon(
                          Icons.play_circle_outline_rounded,
                          color: activeTimer.active &&
                                  activeTimer.taskId != sub.id
                              ? theme.disabledColor
                              : theme.colorScheme.primary,
                          size: 20,
                        ),
                        onPressed:
                            activeTimer.active && activeTimer.taskId != sub.id
                                ? null
                                : () => startFocus(sub),
                      ),
                    IconButton(
                      tooltip: l10n.todayDeleteTaskTooltip,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () => softDelete(sub.id),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );

    if (completed) return tile;

    return Dismissible(
      key: ValueKey('planning-swipe-${task.id}'),
      direction: DismissDirection.horizontal,
      confirmDismiss: (_) async {
        await showQuickMoveSheet(
          context,
          ref,
          task: task,
          todayDate: todayDate,
          weekStartDay: weekStartDay,
        );
        return false;
      },
      background: Container(
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(tokens.cardRadius * 0.85),
        ),
        child: Icon(
          Icons.drive_file_move_outlined,
          color: theme.colorScheme.primary,
        ),
      ),
      child: tile,
    );
  }
}

class _DailyCapacityBar extends StatelessWidget {
  const _DailyCapacityBar({required this.summary});

  final DailyCapacitySummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    final Color barColor = switch (summary.band) {
      CapacityBand.offDay => theme.colorScheme.outline,
      CapacityBand.comfortable => tokens.successColor,
      CapacityBand.nearLimit => tokens.warningAmberColor,
      CapacityBand.overbooked => theme.colorScheme.error,
    };

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.cardPadding * 0.85),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (summary.isOffDay)
              Text(
                l10n.capacityOffDayLabel,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              )
            else ...[
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.capacityBarLabel(
                      summary.scheduledMinutes,
                      summary.availableMinutes,
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: summary.band == CapacityBand.overbooked
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                  if (summary.band == CapacityBand.overbooked)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(tokens.chipRadius),
                      ),
                      child: Text(
                        l10n.capacityOverbookedBadge,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: summary.ratio,
                  minHeight: 7,
                  color: barColor,
                  backgroundColor: tokens.ringTrackColor,
                ),
              ),
              if (summary.unestimatedTaskCount > 0) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.capacityUnestimatedBadge(summary.unestimatedTaskCount),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
