import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/theme/project_visuals.dart';
import '../../core/utils/logical_date.dart';
import '../../data/local/database.dart';
import '../../data/repositories/projects_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../events/events_screen.dart';
import '../recurring/recurring_tasks_screen.dart';
import '../shared/keyboard_spacer.dart';
import '../timer/focus_timer_screen.dart';
import '../timer/timer_controller.dart';
import '../today/today_providers.dart';
import 'inbox_screen.dart';

class TasksHubScreen extends ConsumerStatefulWidget {
  const TasksHubScreen({
    super.key,
    required this.onOpenTodayTab,
  });

  final VoidCallback onOpenTodayTab;

  @override
  ConsumerState<TasksHubScreen> createState() => _TasksHubScreenState();
}

class _TasksHubScreenState extends ConsumerState<TasksHubScreen> {
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final todayAsync = ref.watch(logicalTodayProvider);
    final settings = ref.watch(userSettingsStreamProvider).value;
    final cutoffHour = settings?.dayCutoffHour ?? 4;
    final todayDate = todayAsync.value ??
        LogicalDate.computeLogicalDate(DateTime.now(), cutoffHour);
    final projectsAsync =
        ref.watch(projectsWithStatsStreamProvider(_showArchived));
    final counts = ref.watch(hubCountsStreamProvider(todayDate)).value;
    final inboxCount = counts?.inbox ?? 0;
    final todayCount = counts?.today ?? 0;
    final upcomingCount = counts?.upcoming ?? 0;
    final completedCount = counts?.completed ?? 0;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: ListView(
          padding: EdgeInsets.all(tokens.pagePadding),
          children: [
            Text(
              l10n.hubSmartListsTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: tokens.itemSpacing * 0.75),

            // 4 Smart Lists ONLY (Today, Upcoming, Inbox, Completed)
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 600 ? 4 : 2;
                final spacing = tokens.itemSpacing * 0.75;
                final itemWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    _SmartListTile(
                      width: itemWidth,
                      icon: Icons.today_rounded,
                      color: theme.colorScheme.primary,
                      title: l10n.hubSmartToday,
                      count: todayCount,
                      onTap: widget.onOpenTodayTab,
                    ),
                    _SmartListTile(
                      width: itemWidth,
                      icon: Icons.upcoming_rounded,
                      color: theme.colorScheme.secondary,
                      title: l10n.hubSmartUpcoming,
                      count: upcomingCount,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              _UpcomingTasksScreen(todayDate: todayDate),
                        ),
                      ),
                    ),
                    _SmartListTile(
                      width: itemWidth,
                      icon: Icons.inbox_rounded,
                      color: tokens.warningAmberColor,
                      title: l10n.hubSmartInbox,
                      count: inboxCount,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const InboxScreen(),
                        ),
                      ),
                    ),
                    _SmartListTile(
                      width: itemWidth,
                      icon: Icons.check_circle_outline_rounded,
                      color: tokens.successColor,
                      title: l10n.hubSmartCompleted,
                      count: completedCount,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const _CompletedTasksScreen(),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: tokens.itemSpacing),

            // Recurring Tasks shortcut card
            Card(
              child: ListTile(
                minVerticalPadding: 14,
                leading: Icon(
                  Icons.repeat_rounded,
                  color: theme.colorScheme.primary,
                ),
                title: Text(
                  l10n.hubRecurringTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        RecurringTasksScreen(logicalTodayDate: todayDate),
                  ),
                ),
              ),
            ),
            SizedBox(height: tokens.itemSpacing * 0.75),

            // Fixed Calendar Events shortcut card
            Card(
              child: ListTile(
                minVerticalPadding: 14,
                leading: Icon(
                  Icons.event_note_rounded,
                  color: theme.colorScheme.secondary,
                ),
                title: Text(
                  l10n.hubEventsTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  l10n.hubEventsSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => EventsScreen(logicalTodayDate: todayDate),
                  ),
                ),
              ),
            ),
            SizedBox(height: tokens.itemSpacing * 1.25),

            // Projects Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.hubProjectsTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _openProjectDialog(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l10n.hubAddProjectButton),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.hubShowArchivedProjects,
                style: theme.textTheme.bodyMedium,
              ),
              value: _showArchived,
              onChanged: (v) => setState(() => _showArchived = v),
            ),
            SizedBox(height: tokens.itemSpacing * 0.5),

            projectsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(err.toString())),
              data: (projects) {
                if (projects.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: EdgeInsets.all(tokens.cardPadding * 1.3),
                      child: Column(
                        children: [
                          Icon(
                            Icons.folder_open_rounded,
                            size: 40,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.hubProjectsEmpty,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    for (var i = 0; i < projects.length; i++) ...[
                      _ProjectCard(
                        item: projects[i],
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => _ProjectDetailScreen(
                              project: projects[i].project,
                              todayDate: todayDate,
                            ),
                          ),
                        ),
                        onEdit: () => _openProjectDialog(
                          context,
                          existing: projects[i].project,
                        ),
                        onToggleArchive: () {
                          ref
                              .read(projectsRepositoryProvider)
                              .setProjectArchived(
                                projects[i].project.id,
                                !projects[i].project.isArchived,
                              );
                          ref
                              .read(syncControllerProvider.notifier)
                              .scheduleInactivitySync();
                        },
                      ),
                      if (i < projects.length - 1)
                        SizedBox(height: tokens.itemSpacing * 0.75),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openProjectDialog(
    BuildContext context, {
    Project? existing,
  }) async {
    final result = await showDialog<_ProjectDraft>(
      context: context,
      builder: (_) => _ProjectEditorDialog(existing: existing),
    );
    if (result == null) return;
    final repo = ref.read(projectsRepositoryProvider);
    if (existing == null) {
      await repo.createProject(
        name: result.name,
        colorHex: result.colorHex,
        icon: result.icon,
      );
    } else {
      await repo.updateProject(
        id: existing.id,
        name: result.name,
        colorHex: result.colorHex,
        icon: result.icon,
      );
    }
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
  }
}

class _SmartListTile extends StatelessWidget {
  const _SmartListTile({
    required this.width,
    required this.icon,
    required this.color,
    required this.title,
    required this.count,
    required this.onTap,
  });

  final double width;
  final IconData icon;
  final Color color;
  final String title;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    return SizedBox(
      width: width,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(tokens.cardRadius),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(tokens.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: color, size: 22),
                    const Spacer(),
                    Text(
                      '$count',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.item,
    required this.onTap,
    required this.onEdit,
    required this.onToggleArchive,
  });

  final ProjectWithStats item;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onToggleArchive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final project = item.project;
    final color = ProjectVisuals.parseColor(project.colorHex);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(tokens.cardPadding * 0.85),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                ),
                child: Icon(
                  ProjectVisuals.iconForKey(project.icon),
                  color: color,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            project.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (project.isArchived) ...[
                          const SizedBox(width: 6),
                          Chip(
                            label: Text(l10n.hubProjectArchivedBadge),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.hubProjectStats(
                        item.incompleteTasks,
                        item.totalEstimatedMinutes,
                        item.totalFocusedMinutes,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onSelected: (v) {
                  if (v == 'edit') onEdit();
                  if (v == 'archive') onToggleArchive();
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text(l10n.todayEditTaskTitle),
                  ),
                  PopupMenuItem(
                    value: 'archive',
                    child: Text(
                      project.isArchived
                          ? l10n.hubProjectUnarchiveAction
                          : l10n.hubProjectArchiveAction,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectDraft {
  const _ProjectDraft({
    required this.name,
    required this.colorHex,
    required this.icon,
  });

  final String name;
  final String colorHex;
  final String icon;
}

class _ProjectEditorDialog extends StatefulWidget {
  const _ProjectEditorDialog({this.existing});

  final Project? existing;

  @override
  State<_ProjectEditorDialog> createState() => _ProjectEditorDialogState();
}

class _ProjectEditorDialogState extends State<_ProjectEditorDialog> {
  late final TextEditingController _nameController;
  late String _colorHex;
  late String _icon;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _colorHex = widget.existing?.colorHex ?? ProjectVisuals.colorHexPalette.first;
    _icon = widget.existing?.icon ?? ProjectVisuals.iconKeys.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(
        widget.existing == null
            ? l10n.hubAddProjectButton
            : l10n.todayEditTaskTitle,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DelayedFocusField(
              delay: const Duration(milliseconds: 220),
              builder: (_, focusNode) => TextField(
                controller: _nameController,
                focusNode: focusNode,
                autofocus: false,
                decoration: InputDecoration(hintText: l10n.hubProjectNameHint),
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.hubProjectColorLabel, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final hex in ProjectVisuals.colorHexPalette)
                  InkWell(
                    onTap: () => setState(() => _colorHex = hex),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ProjectVisuals.parseColor(hex),
                        border: Border.all(
                          color: _colorHex == hex
                              ? theme.colorScheme.onSurface
                              : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l10n.hubProjectIconLabel, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final key in ProjectVisuals.iconKeys)
                  ChoiceChip(
                    selected: _icon == key,
                    label: Icon(ProjectVisuals.iconForKey(key), size: 18),
                    onSelected: (_) => setState(() => _icon = key),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) return;
            Navigator.of(context).pop(
              _ProjectDraft(name: name, colorHex: _colorHex, icon: _icon),
            );
          },
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}

class _UpcomingTasksScreen extends ConsumerWidget {
  const _UpcomingTasksScreen({required this.todayDate});

  final String todayDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = Theme.of(context).extension<AppDesignTokens>()!;
    final tasksAsync = ref.watch(upcomingTasksStreamProvider(todayDate));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.hubSmartUpcoming)),
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Text(l10n.upcomingEmpty));
          }
          return ListView.separated(
            padding: EdgeInsets.all(tokens.pagePadding),
            itemCount: items.length,
            separatorBuilder: (_, _) =>
                SizedBox(height: tokens.itemSpacing * 0.75),
            itemBuilder: (ctx, i) {
              final item = items[i];
              return Card(
                child: ListTile(
                  leading: Checkbox(
                    value: item.effectiveCompleted,
                    onChanged: item.hasSubtasks
                        ? null
                        : (v) async {
                            await ref
                                .read(todayRepositoryProvider)
                                .toggleTaskCompletion(
                                  taskId: item.task.id,
                                  isCompleted: v ?? false,
                                );
                            ref
                                .read(syncControllerProvider.notifier)
                                .scheduleInactivitySync();
                          },
                  ),
                  title: Text(item.task.title),
                  subtitle: Text(item.task.date ?? ''),
                  trailing: Builder(
                    builder: (btnCtx) {
                      final activeTimer = ref.watch(
                        timerControllerProvider.select(
                          (s) => (
                            active: s.status == TimerStatus.running ||
                                s.status == TimerStatus.paused,
                            taskId: s.taskId,
                          ),
                        ),
                      );
                      final blocked = activeTimer.active &&
                          activeTimer.taskId != item.task.id;
                      return IconButton(
                        tooltip: blocked
                            ? l10n.timerStopFirstToSwitchTask
                            : l10n.todayStartPomodoro,
                        icon: Icon(
                          Icons.play_arrow_rounded,
                          color: blocked ? Theme.of(btnCtx).disabledColor : null,
                        ),
                        onPressed: blocked
                            ? null
                            : () async {
                                final allowed = await ref
                                    .read(timerControllerProvider.notifier)
                                    .startOrSwitchTask(
                                      taskId: item.task.id,
                                      taskTitle: item.task.title,
                                      projectId: item.task.projectId,
                                      customPomodoroMin:
                                          item.task.customPomodoroMin,
                                    );
                                if (!btnCtx.mounted) return;
                                if (!allowed) {
                                  ScaffoldMessenger.of(btnCtx)
                                    ..clearSnackBars()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          l10n.timerStopFirstToSwitchTask,
                                        ),
                                      ),
                                    );
                                  return;
                                }
                                Navigator.of(btnCtx).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const FocusTimerScreen(),
                                  ),
                                );
                              },
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _CompletedTasksScreen extends ConsumerWidget {
  const _CompletedTasksScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = Theme.of(context).extension<AppDesignTokens>()!;
    final tasksAsync = ref.watch(completedTasksStreamProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.hubSmartCompleted)),
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Text(l10n.completedEmpty));
          }
          return ListView.separated(
            padding: EdgeInsets.all(tokens.pagePadding),
            itemCount: items.length,
            separatorBuilder: (_, _) =>
                SizedBox(height: tokens.itemSpacing * 0.75),
            itemBuilder: (_, i) {
              final item = items[i];
              return Card(
                child: ListTile(
                  leading: Icon(
                    Icons.check_circle_rounded,
                    color: tokens.successColor,
                  ),
                  title: Text(
                    item.task.title,
                    style: const TextStyle(
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  subtitle: Text(item.task.date ?? ''),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ProjectDetailScreen extends ConsumerStatefulWidget {
  const _ProjectDetailScreen({
    required this.project,
    required this.todayDate,
  });

  final Project project;
  final String todayDate;

  @override
  ConsumerState<_ProjectDetailScreen> createState() =>
      _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends ConsumerState<_ProjectDetailScreen> {
  final _quickCtrl = TextEditingController();

  @override
  void dispose() {
    _quickCtrl.dispose();
    super.dispose();
  }

  Future<void> _addToToday() async {
    final text = _quickCtrl.text.trim();
    if (text.isEmpty) return;
    _quickCtrl.clear();
    try {
      await ref.read(todayRepositoryProvider).addTask(
            date: widget.todayDate,
            title: text,
            projectId: widget.project.id,
          );
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    } on FrozenDayException {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final tasksAsync = ref.watch(projectTasksStreamProvider(widget.project.id));

    return Scaffold(
      appBar: AppBar(title: Text(widget.project.name)),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(tokens.pagePadding),
            child: Card(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.cardPadding,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _quickCtrl,
                        onSubmitted: (_) => _addToToday(),
                        decoration: InputDecoration(
                          hintText: l10n.todayQuickAddHint,
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: Icon(
                        Icons.add_circle_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      onPressed: _addToToday,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: tasksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(err.toString())),
              data: (items) {
                if (items.isEmpty) {
                  return Center(child: Text(l10n.todayEmptyTasksTitle));
                }
                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    tokens.pagePadding,
                    0,
                    tokens.pagePadding,
                    tokens.pagePadding,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      SizedBox(height: tokens.itemSpacing * 0.75),
                  itemBuilder: (ctx, i) {
                    final item = items[i];
                    return Card(
                      child: ListTile(
                        leading: Checkbox(
                          value: item.effectiveCompleted,
                          onChanged: item.hasSubtasks
                              ? null
                              : (v) async {
                                  try {
                                    await ref
                                        .read(todayRepositoryProvider)
                                        .toggleTaskCompletion(
                                          taskId: item.task.id,
                                          isCompleted: v ?? false,
                                        );
                                    ref
                                        .read(syncControllerProvider.notifier)
                                        .scheduleInactivitySync();
                                  } on FrozenDayException {
                                    if (!ctx.mounted) return;
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      SnackBar(
                                        content:
                                            Text(l10n.todayFrozenErrorSnackbar),
                                      ),
                                    );
                                  }
                                },
                        ),
                        title: Text(item.task.title),
                        subtitle: Text(item.task.date ?? ''),
                        trailing: !item.effectiveCompleted
                            ? Builder(
                                builder: (btnCtx) {
                                  final activeTimer = ref.watch(
                                    timerControllerProvider.select(
                                      (s) => (
                                        active:
                                            s.status == TimerStatus.running ||
                                                s.status == TimerStatus.paused,
                                        taskId: s.taskId,
                                      ),
                                    ),
                                  );
                                  final blocked = activeTimer.active &&
                                      activeTimer.taskId != item.task.id;
                                  return IconButton(
                                    tooltip: blocked
                                        ? l10n.timerStopFirstToSwitchTask
                                        : l10n.todayStartPomodoro,
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    icon: Icon(
                                      Icons.play_arrow_rounded,
                                      color: blocked
                                          ? theme.disabledColor
                                          : null,
                                    ),
                                    onPressed: blocked
                                        ? null
                                        : () async {
                                            final allowed = await ref
                                                .read(timerControllerProvider
                                                    .notifier)
                                                .startOrSwitchTask(
                                                  taskId: item.task.id,
                                                  taskTitle: item.task.title,
                                                  projectId:
                                                      item.task.projectId,
                                                  customPomodoroMin: item
                                                      .task.customPomodoroMin,
                                                );
                                            if (!btnCtx.mounted) return;
                                            if (!allowed) {
                                              ScaffoldMessenger.of(btnCtx)
                                                ..clearSnackBars()
                                                ..showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      l10n.timerStopFirstToSwitchTask,
                                                    ),
                                                  ),
                                                );
                                              return;
                                            }
                                            Navigator.of(btnCtx).push(
                                              MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    const FocusTimerScreen(),
                                              ),
                                            );
                                          },
                                  );
                                },
                              )
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
