import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/design_directions.dart';
import '../../core/theme/project_visuals.dart';
import '../../core/utils/logical_date.dart';
import '../../data/local/database.dart';
import '../../data/repositories/projects_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../challenges/challenges_screen.dart';
import '../shared/keyboard_spacer.dart';
import '../shared/quick_add_sheet.dart';
import '../shared/task_move_helper.dart';
import '../timer/focus_timer_screen.dart';
import '../timer/timer_controller.dart';
import '../today/today_providers.dart';
import '../today/widgets/today_sheets.dart';

/// Unified Goals & Commitments tab combining Study/Project Tracks and
/// Self-Discipline Challenges under a clean segmented toggle.
class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  int _selectedSegment = 0; // 0 = Projects, 1 = Challenges
  bool _showArchived = false;

  Future<void> _openProjectEditor({Project? existing}) async {
    final draft = await showDialog<_ProjectDraft>(
      context: context,
      builder: (_) => _ProjectEditorDialog(existing: existing),
    );
    if (draft == null) return;
    final repo = ref.read(projectsRepositoryProvider);
    if (existing == null) {
      await repo.createProject(
        name: draft.name,
        colorHex: draft.colorHex,
        icon: draft.icon,
      );
    } else {
      await repo.updateProject(
        id: existing.id,
        name: draft.name,
        colorHex: draft.colorHex,
        icon: draft.icon,
      );
    }
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final projectsAsync =
        ref.watch(projectsWithStatsStreamProvider(_showArchived));

    return Column(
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
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: SegmentedButton<int>(
                segments: [
                  ButtonSegment<int>(
                    value: 0,
                    icon: const Icon(Icons.folder_copy_outlined, size: 18),
                    label: Text(l10n.goalsProjectsTab),
                  ),
                  ButtonSegment<int>(
                    value: 1,
                    icon: const Icon(Icons.emoji_events_outlined, size: 18),
                    label: Text(l10n.goalsChallengesTab),
                  ),
                ],
                selected: {_selectedSegment},
                onSelectionChanged: (sel) =>
                    setState(() => _selectedSegment = sel.first),
              ),
            ),
          ),
        ),
        Expanded(
          child: _selectedSegment == 1
              ? const ChallengesScreen()
              : Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 880),
                    child: ListView(
                      padding: EdgeInsets.all(tokens.pagePadding),
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.hubProjectsTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                FilterChip(
                                  selected: _showArchived,
                                  label: Text(l10n.hubShowArchivedProjects),
                                  onSelected: (v) =>
                                      setState(() => _showArchived = v),
                                ),
                                FilledButton.icon(
                                  onPressed: () => _openProjectEditor(),
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: Text(l10n.hubAddProjectButton),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: tokens.itemSpacing),
                        projectsAsync.when(
                          loading: () => const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          error: (e, _) => Card(
                            child: Padding(
                              padding: EdgeInsets.all(tokens.cardPadding),
                              child: Text(e.toString()),
                            ),
                          ),
                          data: (projects) {
                            if (projects.isEmpty) {
                              return Card(
                                child: Padding(
                                  padding: EdgeInsets.all(tokens.cardPadding),
                                  child: Text(
                                    l10n.hubProjectsEmpty,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              );
                            }
                            return Column(
                              children: [
                                for (final item in projects) ...[
                                  _GoalProjectCard(
                                    item: item,
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => ProjectDetailScreen(
                                          project: item.project,
                                        ),
                                      ),
                                    ),
                                    onEdit: () => _openProjectEditor(
                                      existing: item.project,
                                    ),
                                    onToggleArchive: () async {
                                      await ref
                                          .read(projectsRepositoryProvider)
                                          .setProjectArchived(
                                            item.project.id,
                                            !item.project.isArchived,
                                          );
                                      ref
                                          .read(syncControllerProvider.notifier)
                                          .scheduleInactivitySync();
                                    },
                                  ),
                                  SizedBox(height: tokens.itemSpacing * 0.75),
                                ],
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _GoalProjectCard extends StatelessWidget {
  const _GoalProjectCard({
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

class ProjectDetailScreen extends ConsumerWidget {
  const ProjectDetailScreen({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final color = ProjectVisuals.parseColor(project.colorHex);
    final tasksAsync = ref.watch(projectTasksStreamProvider(project.id));
    final todayDate = ref.watch(logicalTodayProvider).value ??
        LogicalDate.computeLogicalDate(DateTime.now(), 4);
    final weekStartDay =
        ref.watch(userSettingsStreamProvider).value?.weekStartDay ?? 6;
    final activeTimer = ref.watch(
      timerControllerProvider.select(
        (s) => (
          active: s.status == TimerStatus.running ||
              s.status == TimerStatus.paused,
          taskId: s.taskId,
        ),
      ),
    );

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

    Future<void> toggleTask(String taskId, bool nextValue) async {
      try {
        await ref.read(todayRepositoryProvider).toggleTaskCompletion(
              taskId: taskId,
              isCompleted: nextValue,
            );
        ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      } on FrozenDayException {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)));
      }
    }

    Future<void> addSubtask(TaskItem parent) async {
      final subTitle = await showAddTaskDialog(context, isSubtask: true);
      if (subTitle == null || !context.mounted) return;
      try {
        await ref.read(todayRepositoryProvider).addTaskInBucket(
              title: subTitle,
              bucket: parent.bucket,
              date: parent.date,
              plannedWeekStart: parent.plannedWeekStart,
              parentTaskId: parent.id,
              projectId: project.id,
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

    Future<void> deleteTask(String taskId) async {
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

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(ProjectVisuals.iconForKey(project.icon), color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(project.name, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showUnifiedQuickAddSheet(
          context,
          ref,
          todayDate: todayDate,
          weekStartDay: weekStartDay,
          initialProjectId: project.id,
        ),
        tooltip: l10n.todayAddTaskButton,
        child: const Icon(Icons.add_rounded),
      ),
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Text(
                l10n.todayEmptyTasksTitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            );
          }
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(
                  tokens.pagePadding,
                  tokens.pagePadding,
                  tokens.pagePadding,
                  96,
                ),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    SizedBox(height: tokens.itemSpacing * 0.75),
                itemBuilder: (_, index) {
                  final item = items[index];
                  final task = item.task;
                  final completed = item.effectiveCompleted;
                  return Card(
                    child: Padding(
                      padding: EdgeInsets.all(tokens.cardPadding * 0.85),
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
                                  onChanged: (v) =>
                                      toggleTask(task.id, v ?? false),
                                ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      task.title,
                                      style: theme.textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        decoration: completed &&
                                                !item.hasSubtasks
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                    Text(
                                      _destinationLabel(l10n, task),
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!completed) ...[
                                IconButton(
                                  tooltip: l10n.quickMoveTooltip,
                                  icon: const Icon(
                                    Icons.drive_file_move_outlined,
                                    size: 20,
                                  ),
                                  onPressed: () => showQuickMoveSheet(
                                    context,
                                    ref,
                                    task: task,
                                    todayDate: todayDate,
                                    weekStartDay: weekStartDay,
                                  ),
                                ),
                                IconButton(
                                  tooltip: activeTimer.active &&
                                          activeTimer.taskId != task.id
                                      ? l10n.timerStopFirstToSwitchTask
                                      : l10n.todayStartPomodoro,
                                  icon: Icon(
                                    Icons.play_circle_filled_rounded,
                                    color: activeTimer.active &&
                                            activeTimer.taskId != task.id
                                        ? theme.disabledColor
                                        : theme.colorScheme.primary,
                                  ),
                                  onPressed: activeTimer.active &&
                                          activeTimer.taskId != task.id
                                      ? null
                                      : () => startFocus(task),
                                ),
                              ],
                              PopupMenuButton<String>(
                                onSelected: (v) {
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
                                  if (v == 'delete') deleteTask(task.id);
                                },
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    value: 'subtask',
                                    child: Text(l10n.projectAddSubtaskHint),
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
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: item.totalLeafCount == 0
                                    ? 0
                                    : item.completedLeafCount /
                                        item.totalLeafCount,
                                minHeight: 5,
                                backgroundColor: tokens.ringTrackColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            for (final sub in item.subtasks)
                              InkWell(
                                borderRadius:
                                    BorderRadius.circular(tokens.chipRadius),
                                onTap: () =>
                                    toggleTask(sub.id, !sub.isCompleted),
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 16,
                                  ),
                                  child: Row(
                                    children: [
                                      Checkbox(
                                        value: sub.isCompleted,
                                        onChanged: (v) =>
                                            toggleTask(sub.id, v ?? false),
                                      ),
                                      Expanded(
                                        child: Text(
                                          sub.title,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            decoration: sub.isCompleted
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                      ),
                                      if (!sub.isCompleted)
                                        IconButton(
                                          tooltip: activeTimer.active &&
                                                  activeTimer.taskId != sub.id
                                              ? l10n.timerStopFirstToSwitchTask
                                              : l10n.todayStartPomodoro,
                                          icon: Icon(
                                            Icons.play_circle_outline_rounded,
                                            color: activeTimer.active &&
                                                    activeTimer.taskId != sub.id
                                                ? theme.disabledColor
                                                : theme.colorScheme.primary,
                                            size: 20,
                                          ),
                                          onPressed: activeTimer.active &&
                                                  activeTimer.taskId != sub.id
                                              ? null
                                              : () => startFocus(sub),
                                        ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                        ),
                                        onPressed: () => deleteTask(sub.id),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  static String _destinationLabel(AppLocalizations l10n, TaskItem task) {
    return switch (task.bucket) {
      'scheduled' => task.date ?? '',
      'this_week' => l10n.bucketThisWeekLabel,
      'inbox' => l10n.bucketInboxLabel,
      'someday' => l10n.bucketSomedayLabel,
      _ => task.date ?? '',
    };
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
    _colorHex =
        widget.existing?.colorHex ?? ProjectVisuals.colorHexPalette.first;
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
                        color: ProjectVisuals.parseColor(hex),
                        shape: BoxShape.circle,
                        border: _colorHex == hex
                            ? Border.all(
                                color: theme.colorScheme.onSurface,
                                width: 3,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l10n.hubProjectIconLabel, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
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
