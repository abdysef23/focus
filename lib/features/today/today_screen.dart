import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/theme/project_visuals.dart';
import '../../core/utils/logical_date.dart';
import '../../core/utils/pomodoro_math.dart';
import '../../data/local/database.dart';
import '../../data/repositories/pomodoro_repository.dart';
import '../../data/repositories/projects_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../recurring/recurring_tasks_screen.dart';
import '../timer/focus_timer_screen.dart';
import '../timer/timer_controller.dart';
import 'today_providers.dart';
import 'widgets/numbered_notes_card.dart';
import 'widgets/today_header_card.dart';
import 'widgets/today_sheets.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key, this.compactTasksOnly = false});

  /// Used in TWM Compact Tile Mode (<450px) to show a clean tasks-only view.
  final bool compactTasksOnly;

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  String? _initializedDate;
  CarryoverCandidateSummary? _carryoverCandidate;
  bool _absencePromptShown = false;
  bool _showCompleted = true;
  bool _showOverdue = false;
  final TextEditingController _inlineAddCtrl = TextEditingController();
  final FocusNode _inlineAddFocus = FocusNode();

  @override
  void dispose() {
    _inlineAddCtrl.dispose();
    _inlineAddFocus.dispose();
    super.dispose();
  }

  Future<void> _ensureInitialized(String todayDate) async {
    if (_initializedDate == todayDate) return;
    _initializedDate = todayDate;

    final repo = ref.read(todayRepositoryProvider);
    final initResult = await repo.checkAndInitializeDay(todayDate);
    final candidate = await repo.findCarryoverCandidates(todayDate);

    if (!mounted) return;
    setState(() {
      _carryoverCandidate = candidate;
    });

    if (initResult.needsAbsencePrompt && !_absencePromptShown) {
      _absencePromptShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final l10n = AppLocalizations.of(context);
        final markOff = await showAbsenceResolutionDialog(
          context,
          missedDaysCount: initResult.missedDatesNeedingChoice.length,
        );
        if (markOff == null) return;
        await repo.resolveAbsence(
          missedDates: initResult.missedDatesNeedingChoice,
          markAsOffDays: markOff,
        );
        ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(
                markOff
                    ? l10n.absenceResolvedOff
                    : l10n.absenceResolvedMissed,
              ),
            ),
          );
      });
    }
  }

  Future<void> _refreshCarryover(String todayDate) async {
    final candidate =
        await ref.read(todayRepositoryProvider).findCarryoverCandidates(todayDate);
    if (!mounted) return;
    setState(() {
      _carryoverCandidate = candidate;
    });
  }

  @override
  Widget build(BuildContext context) {
    final todayAsync = ref.watch(logicalTodayProvider);

    return todayAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(err.toString())),
      data: (todayDate) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _ensureInitialized(todayDate);
        });

        final tasksAsync = ref.watch(dayTasksStreamProvider(todayDate));
        final overdueCount =
            ref.watch(overdueCountStreamProvider(todayDate)).value ?? 0;
        final overdueTasks = _showOverdue
            ? (ref.watch(overdueTasksStreamProvider(todayDate)).value ??
                const <TaskWithSubtasks>[])
            : const <TaskWithSubtasks>[];
        final logAsync = ref.watch(dailyLogStreamProvider(todayDate));
        final wasteAsync = ref.watch(dayTimeWasteStreamProvider(todayDate));
        final focusAsync = ref.watch(dayFocusSessionsStreamProvider(todayDate));
        final streakAsync = ref.watch(currentStreakStreamProvider(todayDate));
        final projectsAsync = ref.watch(projectsWithStatsStreamProvider(false));
        final settings = ref.watch(userSettingsStreamProvider).value;

        ref.listen<int>(todayQuickAddTickProvider, (prev, next) {
          if (mounted) {
            _inlineAddFocus.requestFocus();
          }
        });

        final tasks = tasksAsync.value ?? const <TaskWithSubtasks>[];
        final log = logAsync.value;
        final wasteEntries = wasteAsync.value ?? const <TimeWasteEntry>[];
        final focusSessions = focusAsync.value ?? const <PomodoroSession>[];
        final streak = streakAsync.value ?? 0;
        final projects = [
          for (final p in projectsAsync.value ?? const <ProjectWithStats>[])
            p.project,
        ];
        final projectById = {for (final p in projects) p.id: p};
        final unitPomodoroMin = settings?.pomodoroFocusMin ?? 25;

        final doneLeaves =
            tasks.fold<int>(0, (sum, item) => sum + item.completedLeafCount);
        final totalLeaves =
            tasks.fold<int>(0, (sum, item) => sum + item.totalLeafCount);
        final progress = totalLeaves == 0 ? 0.0 : doneLeaves / totalLeaves;
        final wastedMinutes =
            wasteEntries.fold<int>(0, (sum, e) => sum + e.minutes);
        final focusMinutes =
            PomodoroMath.mergedFocusSeconds(focusSessions) ~/ 60;
        final netFocusPercent = (PomodoroMath.netFocusRatio(
                  focusMinutes: focusMinutes,
                  wastedMinutes: wastedMinutes,
                ) *
                100)
            .round();
        final isOffDay = log?.dayType == 'off';
        final isFrozen = TodayRepository.isDayFrozen(log);
        final canReopen = TodayRepository.canReopenFrozenDay(log);

        if (widget.compactTasksOnly) {
          return _CompactTasksView(
            todayDate: todayDate,
            tasks: tasks,
            isFrozen: isFrozen,
            inlineAddCtrl: _inlineAddCtrl,
            onInlineAdd: () => _handleInlineAdd(todayDate),
            onToggleTask: (id, v) =>
                _handleToggleTask(taskId: id, nextValue: v),
            onStartFocus: _handleStartFocusOnTask,
          );
        }

        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.keyN, control: true): () =>
                _handleAddTask(todayDate),
            const SingleActivator(LogicalKeyboardKey.enter, control: true): () =>
                _handleCloseDay(
                  todayDate: todayDate,
                  log: log,
                  hasUnfinished: tasks.any((t) => !t.effectiveCompleted),
                ),
          },
          child: Focus(
            autofocus: true,
            child: _TodayBody(
              todayDate: todayDate,
              tasks: tasks,
              overdueCount: overdueCount,
              overdueTasks: overdueTasks,
              projectById: projectById,
              projects: projects,
              unitPomodoroMin: unitPomodoroMin,
              log: log,
              streak: streak,
              doneLeaves: doneLeaves,
              totalLeaves: totalLeaves,
              progress: progress,
              wastedMinutes: wastedMinutes,
              focusMinutes: focusMinutes,
              netFocusPercent: netFocusPercent,
              isOffDay: isOffDay,
              isFrozen: isFrozen,
              canReopen: canReopen,
              showCompleted: _showCompleted,
              showOverdue: _showOverdue,
              inlineAddCtrl: _inlineAddCtrl,
              inlineAddFocus: _inlineAddFocus,
              carryoverCandidate: _carryoverCandidate,
              onToggleShowCompleted: () =>
                  setState(() => _showCompleted = !_showCompleted),
              onToggleShowOverdue: () =>
                  setState(() => _showOverdue = !_showOverdue),
              onInlineAdd: () => _handleInlineAdd(todayDate),
              onReopenDay: () => _handleReopenDay(todayDate),
              onCarryOverAll: () => _handleCarryoverAll(todayDate),
              onCarryOverOverdueToToday: (taskId) =>
                  _handleCarryoverToToday(todayDate, taskId),
              onMoveOldOverdueToInbox: () =>
                  _handleMoveOldOverdueToInbox(todayDate),
              onAddTask: () => _handleAddTask(todayDate),
              onAddSubtask: (parentId) =>
                  _handleAddTask(todayDate, parentTaskId: parentId),
              onEditTask: (task) => _handleEditTask(task, projects),
              onStartFocus: _handleStartFocusOnTask,
              onToggleTask: (taskId, nextVal) => _handleToggleTask(
                taskId: taskId,
                nextValue: nextVal,
              ),
              onDeleteTask: _handleDeleteTask,
              onCarryOverSingle: (taskId) =>
                  _handleCarryoverSingle(todayDate, taskId),
              onOpenTimeWaste: () =>
                  _handleOpenTimeWaste(todayDate, wasteEntries),
              onToggleOffDay: () => _handleToggleOffDay(todayDate, isOffDay),
              onSaveNotes: (text) async {
                await ref
                    .read(todayRepositoryProvider)
                    .updateNotes(date: todayDate, notesText: text);
                ref
                    .read(syncControllerProvider.notifier)
                    .scheduleInactivitySync();
              },
              onOpenQuickCapture: () => _handleQuickCapture(todayDate),
              onCloseDay: () => _handleCloseDay(
                todayDate: todayDate,
                log: log,
                hasUnfinished: tasks.any((t) => !t.effectiveCompleted),
              ),
              onOpenRecurring: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      RecurringTasksScreen(logicalTodayDate: todayDate),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleInlineAdd(String todayDate) async {
    final text = _inlineAddCtrl.text.trim();
    if (text.isEmpty) return;
    _inlineAddCtrl.clear();
    try {
      await ref.read(todayRepositoryProvider).addTask(
            date: todayDate,
            title: text,
          );
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    } on FrozenDayException {
      _showFrozenError();
    }
  }

  Future<void> _handleStartFocusOnTask(TaskItem task) async {
    await ref.read(timerControllerProvider.notifier).startOrSwitchTask(
          taskId: task.id,
          taskTitle: task.title,
          projectId: task.projectId,
          customPomodoroMin: task.customPomodoroMin,
        );
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const FocusTimerScreen(),
      ),
    );
  }

  Future<void> _handleEditTask(TaskItem task, List<Project> projects) async {
    final result = await showTaskEditorSheet(
      context,
      task: task,
      projects: projects,
    );
    if (result == null) return;
    try {
      final repo = ref.read(todayRepositoryProvider);
      await repo.updateTask(
            taskId: task.id,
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
          result.rescheduleDate != task.date) {
        await repo.rescheduleTaskDate(
          taskId: task.id,
          targetDate: result.rescheduleDate!,
        );
      }
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    } on FrozenDayException {
      _showFrozenError();
    }
  }

  Future<void> _handleReopenDay(String todayDate) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(l10n.todayReopenWarningTitle),
        content: Text(l10n.todayReopenWarningBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dCtx).pop(false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dCtx).pop(true),
            child: Text(l10n.todayReopenDayButton),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(todayRepositoryProvider).reopenDay(todayDate);
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.todayReopenSuccess)));
  }

  void _showFrozenError() {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)),
      );
  }

  Future<void> _handleAddTask(
    String todayDate, {
    String? parentTaskId,
  }) async {
    final title = await showAddTaskDialog(
      context,
      isSubtask: parentTaskId != null,
    );
    if (title == null) return;
    try {
      await ref.read(todayRepositoryProvider).addTask(
            date: todayDate,
            title: title,
            parentTaskId: parentTaskId,
          );
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    } on FrozenDayException {
      _showFrozenError();
    }
  }

  Future<void> _handleToggleTask({
    required String taskId,
    required bool nextValue,
  }) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(todayRepositoryProvider);
    try {
      await repo.toggleTaskCompletion(taskId: taskId, isCompleted: nextValue);
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.snackbarTaskToggled),
            duration: const Duration(seconds: 2),
            action: SnackBarAction(
              label: l10n.undoAction,
              onPressed: () {
                repo.toggleTaskCompletion(
                  taskId: taskId,
                  isCompleted: !nextValue,
                );
              },
            ),
          ),
        );
    } on FrozenDayException {
      _showFrozenError();
    }
  }

  Future<void> _handleDeleteTask(String taskId) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(todayRepositoryProvider);
    try {
      await repo.softDeleteTask(taskId);
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.todayTaskDeleted),
            action: SnackBarAction(
              label: l10n.undoAction,
              onPressed: () async {
                await repo.restoreTask(taskId);
                ref
                    .read(syncControllerProvider.notifier)
                    .scheduleInactivitySync();
              },
            ),
          ),
        );
    } on FrozenDayException {
      _showFrozenError();
    }
  }

  Future<void> _handleCarryoverAll(String todayDate) async {
    final candidate = _carryoverCandidate;
    if (candidate == null) return;
    final l10n = AppLocalizations.of(context);
    try {
      final count =
          await ref.read(todayRepositoryProvider).carryOverUnfinishedTasks(
                fromDate: candidate.sourceDate,
                toDate: todayDate,
              );
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      await _refreshCarryover(todayDate);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text(l10n.todayCarryoverDone(count, todayDate))),
        );
    } on FrozenDayException {
      _showFrozenError();
    }
  }

  Future<void> _handleCarryoverToToday(String todayDate, String taskId) async {
    final l10n = AppLocalizations.of(context);
    try {
      final carried =
          await ref.read(todayRepositoryProvider).carryOverSingleTask(
                taskId: taskId,
                toDate: todayDate,
              );
      if (carried) {
        ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              carried
                  ? l10n.todayCarryoverDone(1, todayDate)
                  : l10n.todayCarryoverAlreadyExists,
            ),
          ),
        );
    } on FrozenDayException {
      _showFrozenError();
    }
  }

  Future<void> _handleMoveOldOverdueToInbox(String todayDate) async {
    final l10n = AppLocalizations.of(context);
    final moved = await ref
        .read(todayRepositoryProvider)
        .moveOldOverdueToInbox(todayDate, olderThanDays: 7);
    if (moved > 0) {
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(l10n.todayMoveOldOverdueDone(moved))),
      );
  }

  Future<void> _handleCarryoverSingle(String todayDate, String taskId) async {
    final l10n = AppLocalizations.of(context);
    final tomorrowDate = LogicalDate.addDays(todayDate, 1);
    try {
      final carried =
          await ref.read(todayRepositoryProvider).carryOverSingleTask(
                taskId: taskId,
                toDate: tomorrowDate,
              );
      if (carried) {
        ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              carried
                  ? l10n.todayCarryoverSingleDone
                  : l10n.todayCarryoverAlreadyExists,
            ),
          ),
        );
    } on FrozenDayException {
      _showFrozenError();
    }
  }

  Future<void> _handleOpenTimeWaste(
    String todayDate,
    List<TimeWasteEntry> entries,
  ) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(todayRepositoryProvider);
    final submission = await showTimeWasteSheet(
      context,
      existingEntries: entries,
      onDeleteEntry: (id) async {
        await repo.softDeleteTimeWaste(id);
        ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.todayWastedTimeDeleted),
              action: SnackBarAction(
                label: l10n.undoAction,
                onPressed: () async {
                  await repo.restoreTimeWaste(id);
                  ref
                      .read(syncControllerProvider.notifier)
                      .scheduleInactivitySync();
                },
              ),
            ),
          );
      },
    );
    if (submission == null) return;
    await repo.addTimeWaste(
      date: todayDate,
      reason: submission.reason,
      minutes: submission.minutes,
      note: submission.note,
    );
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.todayWastedTimeSaved(submission.minutes)),
        ),
      );
  }

  Future<void> _handleToggleOffDay(String todayDate, bool currentlyOff) async {
    await ref.read(todayRepositoryProvider).setDayType(
          date: todayDate,
          dayType: currentlyOff ? 'normal' : 'off',
        );
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
  }

  Future<void> _handleQuickCapture(String todayDate) async {
    final line = await showQuickCaptureSheet(context);
    if (line == null) return;
    await ref.read(todayRepositoryProvider).appendQuickNote(
          date: todayDate,
          lineContent: line,
        );
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.todayQuickCaptureSaved)));
  }

  Future<void> _handleCloseDay({
    required String todayDate,
    required DailyLog? log,
    required bool hasUnfinished,
  }) async {
    final l10n = AppLocalizations.of(context);
    final result = await showCloseDaySheet(
      context,
      initialProductivity: log?.productivityScore ?? 7,
      initialAntiWaste: log?.antiWasteScore ?? 7,
      initialHighlight: log?.highlight,
      initialIsOffDay: log?.dayType == 'off',
      hasUnfinishedTasks: hasUnfinished,
    );
    if (result == null) return;

    final repo = ref.read(todayRepositoryProvider);
    await repo.saveDailyCheckIn(
      date: todayDate,
      productivityScore: result.productivityScore,
      antiWasteScore: result.antiWasteScore,
      highlight: result.highlight,
      dayType: result.isOffDay ? 'off' : 'normal',
      freezeDay: true,
    );

    if (result.carryOverToTomorrow && hasUnfinished) {
      final tomorrowDate = LogicalDate.addDays(todayDate, 1);
      await repo.carryOverUnfinishedTasks(
        fromDate: todayDate,
        toDate: tomorrowDate,
      );
    }

    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.closeDaySavedSnackbar)));
  }
}

class _CompactTasksView extends StatelessWidget {
  const _CompactTasksView({
    required this.todayDate,
    required this.tasks,
    required this.isFrozen,
    required this.inlineAddCtrl,
    required this.onInlineAdd,
    required this.onToggleTask,
    required this.onStartFocus,
  });

  final String todayDate;
  final List<TaskWithSubtasks> tasks;
  final bool isFrozen;
  final TextEditingController inlineAddCtrl;
  final VoidCallback onInlineAdd;
  final void Function(String id, bool next) onToggleTask;
  final void Function(TaskItem task) onStartFocus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = Theme.of(context).extension<AppDesignTokens>()!;
    final incomplete = [for (final t in tasks) if (!t.effectiveCompleted) t];

    return Column(
      children: [
        if (!isFrozen)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: inlineAddCtrl,
                    onSubmitted: (_) => onInlineAdd(),
                    decoration: InputDecoration(
                      hintText: l10n.todayQuickAddHint,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(tokens.chipRadius),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  icon: const Icon(Icons.add_rounded),
                  onPressed: onInlineAdd,
                ),
              ],
            ),
          ),
        Expanded(
          child: incomplete.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      l10n.todayEmptyTasksTitle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  itemCount: incomplete.length,
                  itemBuilder: (_, i) {
                    final item = incomplete[i];
                    return ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      leading: Checkbox(
                        value: item.effectiveCompleted,
                        onChanged: item.hasSubtasks
                            ? null
                            : (v) => onToggleTask(item.task.id, v ?? false),
                      ),
                      title: Text(
                        item.task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.play_arrow_rounded),
                        onPressed: () => onStartFocus(item.task),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _TodayBody extends StatelessWidget {
  const _TodayBody({
    required this.todayDate,
    required this.tasks,
    required this.overdueCount,
    required this.overdueTasks,
    required this.projectById,
    required this.projects,
    required this.unitPomodoroMin,
    required this.log,
    required this.streak,
    required this.doneLeaves,
    required this.totalLeaves,
    required this.progress,
    required this.wastedMinutes,
    required this.focusMinutes,
    required this.netFocusPercent,
    required this.isOffDay,
    required this.isFrozen,
    required this.canReopen,
    required this.showCompleted,
    required this.showOverdue,
    required this.inlineAddCtrl,
    required this.inlineAddFocus,
    required this.carryoverCandidate,
    required this.onToggleShowCompleted,
    required this.onToggleShowOverdue,
    required this.onInlineAdd,
    required this.onReopenDay,
    required this.onCarryOverAll,
    required this.onCarryOverOverdueToToday,
    required this.onMoveOldOverdueToInbox,
    required this.onAddTask,
    required this.onAddSubtask,
    required this.onEditTask,
    required this.onStartFocus,
    required this.onToggleTask,
    required this.onDeleteTask,
    required this.onCarryOverSingle,
    required this.onOpenTimeWaste,
    required this.onToggleOffDay,
    required this.onSaveNotes,
    required this.onOpenQuickCapture,
    required this.onCloseDay,
    required this.onOpenRecurring,
  });

  final String todayDate;
  final List<TaskWithSubtasks> tasks;
  final int overdueCount;
  final List<TaskWithSubtasks> overdueTasks;
  final Map<String, Project> projectById;
  final List<Project> projects;
  final int unitPomodoroMin;
  final DailyLog? log;
  final int streak;
  final int doneLeaves;
  final int totalLeaves;
  final double progress;
  final int wastedMinutes;
  final int focusMinutes;
  final int netFocusPercent;
  final bool isOffDay;
  final bool isFrozen;
  final bool canReopen;
  final bool showCompleted;
  final bool showOverdue;
  final TextEditingController inlineAddCtrl;
  final FocusNode inlineAddFocus;
  final CarryoverCandidateSummary? carryoverCandidate;
  final VoidCallback onToggleShowCompleted;
  final VoidCallback onToggleShowOverdue;
  final VoidCallback onInlineAdd;
  final VoidCallback onReopenDay;
  final VoidCallback onCarryOverAll;
  final void Function(String taskId) onCarryOverOverdueToToday;
  final VoidCallback onMoveOldOverdueToInbox;
  final VoidCallback onAddTask;
  final void Function(String parentTaskId) onAddSubtask;
  final void Function(TaskItem task) onEditTask;
  final void Function(TaskItem task) onStartFocus;
  final void Function(String taskId, bool nextValue) onToggleTask;
  final void Function(String taskId) onDeleteTask;
  final void Function(String taskId) onCarryOverSingle;
  final VoidCallback onOpenTimeWaste;
  final VoidCallback onToggleOffDay;
  final Future<void> Function(String text) onSaveNotes;
  final VoidCallback onOpenQuickCapture;
  final VoidCallback onCloseDay;
  final VoidCallback onOpenRecurring;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    final incompleteTasks = [
      for (final t in tasks) if (!t.effectiveCompleted) t,
    ];
    final completedTasks = [
      for (final t in tasks) if (t.effectiveCompleted) t,
    ];
    final totalEstMin = incompleteTasks.fold<int>(
      0,
      (sum, t) => sum + t.effectiveEstimatedMinutes,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;

        Widget buildTaskCard(TaskWithSubtasks item) => _TaskItemCard(
              item: item,
              project: item.task.projectId != null
                  ? projectById[item.task.projectId!]
                  : null,
              unitPomodoroMin: unitPomodoroMin,
              isFrozen: isFrozen,
              onStartFocus: onStartFocus,
              onEditTask: onEditTask,
              onToggleTask: onToggleTask,
              onAddSubtask: onAddSubtask,
              onDeleteTask: onDeleteTask,
              onCarryOverSingle: onCarryOverSingle,
            );

        final tasksHeaderWidget = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.todayTasksSectionTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (incompleteTasks.isNotEmpty || totalEstMin > 0)
                        Text(
                          l10n.todayTasksCountAndEstimate(
                            incompleteTasks.length,
                            totalEstMin,
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.recurringTitle,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: onOpenRecurring,
                  icon: const Icon(Icons.repeat_rounded),
                ),
                const SizedBox(width: 4),
                FilledButton.icon(
                  onPressed: isFrozen ? null : onAddTask,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l10n.todayAddTaskButton),
                ),
              ],
            ),
            SizedBox(height: tokens.itemSpacing),
            if (!isFrozen) ...[
              Container(
                padding: const EdgeInsetsDirectional.only(
                  start: 12,
                  end: 4,
                ),
                decoration: BoxDecoration(
                  color: tokens.subtleSurface,
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                  border: Border.all(color: tokens.borderColor),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.add_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: inlineAddCtrl,
                        focusNode: inlineAddFocus,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => onInlineAdd(),
                        decoration: InputDecoration(
                          hintText: l10n.todayQuickAddHint,
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.addAction,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: onInlineAdd,
                      icon: Icon(
                        Icons.arrow_forward_rounded,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: tokens.itemSpacing),
            ],
            if (tasks.isEmpty)
              Container(
                padding: EdgeInsets.all(tokens.cardPadding * 1.2),
                decoration: BoxDecoration(
                  color: tokens.subtleSurface,
                  borderRadius: BorderRadius.circular(tokens.cardRadius),
                  border: Border.all(color: tokens.borderColor),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.task_alt_rounded,
                      size: 36,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.todayEmptyTasksTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.todayEmptyTasksSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
          ],
        );

        final overdueFooterWidget = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (overdueCount > 0) ...[
              SizedBox(height: tokens.itemSpacing),
              const Divider(),
              InkWell(
                borderRadius: BorderRadius.circular(tokens.chipRadius),
                onTap: onToggleShowOverdue,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Icon(
                        Icons.history_rounded,
                        color: tokens.warningAmberColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.todayOverdueSectionTitle(overdueCount),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: tokens.warningAmberColor,
                          ),
                        ),
                      ),
                      Icon(
                        showOverdue
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                      ),
                    ],
                  ),
                ),
              ),
              if (showOverdue) ...[
                if (overdueTasks.any(
                  (o) =>
                      o.task.date.compareTo(LogicalDate.addDays(todayDate, -7)) <
                      0,
                ))
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: OutlinedButton.icon(
                        onPressed: onMoveOldOverdueToInbox,
                        icon: const Icon(Icons.move_to_inbox_rounded, size: 18),
                        label: Text(l10n.todayMoveOldOverdueButton),
                      ),
                    ),
                  ),
                for (final overdue in overdueTasks)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: EdgeInsets.all(tokens.cardPadding * 0.7),
                    decoration: BoxDecoration(
                      color: tokens.subtleSurface,
                      borderRadius: BorderRadius.circular(tokens.chipRadius),
                      border: Border.all(color: tokens.borderColor),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                overdue.task.title,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                overdue.task.date,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () =>
                              onCarryOverOverdueToToday(overdue.task.id),
                          child: Text(l10n.todayCarrySingleToToday),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
            SizedBox(height: tokens.itemSpacing),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onOpenTimeWaste,
                    icon: Icon(
                      Icons.hourglass_bottom_rounded,
                      color: tokens.warningAmberColor,
                      size: 18,
                    ),
                    label: Text(
                      l10n.todayWastedTimeButton,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const FocusTimerScreen(),
                      ),
                    ),
                    icon: Icon(
                      Icons.play_circle_outline_rounded,
                      color: theme.colorScheme.primary,
                      size: 18,
                    ),
                    label: Text(
                      l10n.todayStartPomodoro,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );

        final tasksCard = Card(
          child: Padding(
            padding: EdgeInsets.all(tokens.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                tasksHeaderWidget,
                if (incompleteTasks.isNotEmpty)
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: incompleteTasks.length,
                    separatorBuilder: (_, _) =>
                        SizedBox(height: tokens.itemSpacing * 0.75),
                    itemBuilder: (_, i) => buildTaskCard(incompleteTasks[i]),
                  ),
                if (completedTasks.isNotEmpty) ...[
                  SizedBox(height: tokens.itemSpacing),
                  Center(
                    child: ActionChip(
                      avatar: Icon(
                        showCompleted
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 18,
                      ),
                      label: Text(
                        showCompleted
                            ? l10n.todayHideCompleted(completedTasks.length)
                            : l10n.todayShowCompleted(completedTasks.length),
                      ),
                      onPressed: onToggleShowCompleted,
                    ),
                  ),
                  if (showCompleted) ...[
                    SizedBox(height: tokens.itemSpacing * 0.75),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: completedTasks.length,
                      separatorBuilder: (_, _) =>
                          SizedBox(height: tokens.itemSpacing * 0.75),
                      itemBuilder: (_, i) => buildTaskCard(completedTasks[i]),
                    ),
                  ],
                ],
                overdueFooterWidget,
              ],
            ),
          ),
        );

        final rightColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DailyScoresSummaryCard(log: log),
            SizedBox(height: tokens.itemSpacing),
            NumberedNotesCard(
              logicalDate: todayDate,
              notesText: log?.notesText ?? '',
              extractedTags: log?.extractedTags ?? const [],
              onSaveNotes: onSaveNotes,
              onOpenQuickCapture: onOpenQuickCapture,
            ),
            SizedBox(height: tokens.itemSpacing),
            FilledButton.icon(
              onPressed: isFrozen ? null : onCloseDay,
              icon: const Icon(Icons.nightlight_round_outlined),
              label: Text(l10n.todayCloseDayButton),
            ),
          ],
        );

        final headerSection = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TodayHeaderCard(
              logicalDate: todayDate,
              progress: progress,
              doneLeaves: doneLeaves,
              totalLeaves: totalLeaves,
              streakDays: streak,
              wastedMinutes: wastedMinutes,
              focusMinutes: focusMinutes,
              netFocusPercent: netFocusPercent,
              isOffDay: isOffDay,
              isFrozen: isFrozen,
              onWastedTimeTap: onOpenTimeWaste,
              onToggleOffDay: onToggleOffDay,
            ),
            if (isFrozen) ...[
              SizedBox(height: tokens.itemSpacing),
              Container(
                padding: EdgeInsets.all(tokens.cardPadding * 0.85),
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(tokens.cardRadius),
                  border: Border.all(
                    color: theme.colorScheme.secondary.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lock_clock_rounded,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.todayFrozenBanner,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    if (canReopen)
                      OutlinedButton(
                        onPressed: onReopenDay,
                        child: Text(l10n.todayReopenDayButton),
                      ),
                  ],
                ),
              ),
            ],
            if (isOffDay) ...[
              SizedBox(height: tokens.itemSpacing),
              _InfoStrip(
                icon: Icons.beach_access_rounded,
                color: theme.colorScheme.secondary,
                text: l10n.todayOffDayBanner,
              ),
            ],
            if (carryoverCandidate != null) ...[
              SizedBox(height: tokens.itemSpacing),
              _CarryoverBanner(
                candidate: carryoverCandidate!,
                onCarryOver: onCarryOverAll,
              ),
            ],
            SizedBox(height: tokens.itemSpacing),
          ],
        );

        Widget wrapCentered(Widget child) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: child,
              ),
            );

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                tokens.pagePadding,
                tokens.pagePadding,
                tokens.pagePadding,
                tokens.pagePadding + 84,
              ),
              sliver: isWide
                  ? SliverToBoxAdapter(
                      child: wrapCentered(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            headerSection,
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 6, child: tasksCard),
                                SizedBox(width: tokens.itemSpacing),
                                Expanded(flex: 5, child: rightColumn),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )
                  : SliverMainAxisGroup(
                      slivers: [
                        SliverToBoxAdapter(
                          child: wrapCentered(headerSection),
                        ),
                        SliverToBoxAdapter(
                          child: wrapCentered(
                            Padding(
                              padding: EdgeInsets.only(
                                bottom: incompleteTasks.isEmpty
                                    ? 0
                                    : tokens.itemSpacing * 0.75,
                              ),
                              child: Card(
                                child: Padding(
                                  padding: EdgeInsets.all(tokens.cardPadding),
                                  child: tasksHeaderWidget,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (incompleteTasks.isNotEmpty)
                          SliverList.builder(
                            itemCount: incompleteTasks.length,
                            itemBuilder: (_, i) => wrapCentered(
                              Padding(
                                padding: EdgeInsets.only(
                                  bottom: tokens.itemSpacing * 0.75,
                                ),
                                child: buildTaskCard(incompleteTasks[i]),
                              ),
                            ),
                          ),
                        if (completedTasks.isNotEmpty)
                          SliverToBoxAdapter(
                            child: wrapCentered(
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: tokens.itemSpacing * 0.5,
                                ),
                                child: Center(
                                  child: ActionChip(
                                    avatar: Icon(
                                      showCompleted
                                          ? Icons.keyboard_arrow_up_rounded
                                          : Icons.keyboard_arrow_down_rounded,
                                      size: 18,
                                    ),
                                    label: Text(
                                      showCompleted
                                          ? l10n.todayHideCompleted(
                                              completedTasks.length,
                                            )
                                          : l10n.todayShowCompleted(
                                              completedTasks.length,
                                            ),
                                    ),
                                    onPressed: onToggleShowCompleted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (completedTasks.isNotEmpty && showCompleted)
                          SliverList.builder(
                            itemCount: completedTasks.length,
                            itemBuilder: (_, i) => wrapCentered(
                              Padding(
                                padding: EdgeInsets.only(
                                  bottom: tokens.itemSpacing * 0.75,
                                ),
                                child: buildTaskCard(completedTasks[i]),
                              ),
                            ),
                          ),
                        SliverToBoxAdapter(
                          child: wrapCentered(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Card(
                                  child: Padding(
                                    padding:
                                        EdgeInsets.all(tokens.cardPadding),
                                    child: overdueFooterWidget,
                                  ),
                                ),
                                SizedBox(height: tokens.itemSpacing),
                                rightColumn,
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _InfoStrip extends StatelessWidget {
  const _InfoStrip({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    return Container(
      padding: EdgeInsets.all(tokens.cardPadding * 0.85),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _CarryoverBanner extends StatelessWidget {
  const _CarryoverBanner({
    required this.candidate,
    required this.onCarryOver,
  });

  final CarryoverCandidateSummary candidate;
  final VoidCallback onCarryOver;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return Container(
      padding: EdgeInsets.all(tokens.cardPadding * 0.85),
      decoration: BoxDecoration(
        color: tokens.warningAmberColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        border: Border.all(
          color: tokens.warningAmberColor.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.move_to_inbox_rounded,
            color: tokens.warningAmberColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.todayCarryoverBannerTitle(
                candidate.unfinishedLeafCount,
                candidate.sourceDate,
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onCarryOver,
            child: Text(l10n.todayCarryoverButton),
          ),
        ],
      ),
    );
  }
}

class _TaskItemCard extends StatelessWidget {
  const _TaskItemCard({
    required this.item,
    required this.project,
    required this.unitPomodoroMin,
    required this.isFrozen,
    required this.onStartFocus,
    required this.onEditTask,
    required this.onToggleTask,
    required this.onAddSubtask,
    required this.onDeleteTask,
    required this.onCarryOverSingle,
  });

  final TaskWithSubtasks item;
  final Project? project;
  final int unitPomodoroMin;
  final bool isFrozen;
  final void Function(TaskItem task) onStartFocus;
  final void Function(TaskItem task) onEditTask;
  final void Function(String taskId, bool nextValue) onToggleTask;
  final void Function(String parentTaskId) onAddSubtask;
  final void Function(String taskId) onDeleteTask;
  final void Function(String taskId) onCarryOverSingle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final task = item.task;
    final completed = item.effectiveCompleted;
    final est = task.estimatedMinutes;
    final poms = PomodoroMath.derivedPomodoroCount(
      minutes: est,
      unitMinutes: task.customPomodoroMin ?? unitPomodoroMin,
    );

    return Container(
      padding: EdgeInsets.all(tokens.cardPadding * 0.75),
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
              SizedBox(
                width: 48,
                height: 48,
                child: item.hasSubtasks
                    ? Icon(
                        completed
                            ? Icons.check_circle_rounded
                            : Icons.checklist_rtl_rounded,
                        color: completed
                            ? tokens.successColor
                            : theme.colorScheme.primary,
                      )
                    : Checkbox(
                        value: completed,
                        onChanged: isFrozen
                            ? null
                            : (val) => onToggleTask(task.id, val ?? false),
                      ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                  onTap: isFrozen ? null : () => onEditTask(task),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration: completed && !item.hasSubtasks
                                ? TextDecoration.lineThrough
                                : null,
                            color: completed
                                ? theme.colorScheme.onSurfaceVariant
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                        if (project != null ||
                            est > 0 ||
                            task.priority > 0 ||
                            task.recurringTaskId != null ||
                            task.carriedFromTaskId != null ||
                            item.hasSubtasks)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                if (project != null)
                                  _TagPill(
                                    label: project!.name,
                                    color: ProjectVisuals.parseColor(
                                      project!.colorHex,
                                    ),
                                  ),
                                if (est > 0)
                                  _TagPill(
                                    label: poms > 0
                                        ? '${est}m · $poms🍅'
                                        : '${est}m',
                                    color: theme.colorScheme.primary,
                                  ),
                                if (task.priority > 0)
                                  _TagPill(
                                    label: '!' * task.priority,
                                    color: tokens.warningAmberColor,
                                  ),
                                if (task.recurringTaskId != null)
                                  _TagPill(
                                    label: l10n.todayRecurringBadge,
                                    color: theme.colorScheme.primary,
                                  ),
                                if (task.carriedFromTaskId != null)
                                  _TagPill(
                                    label: l10n.todayCarriedOverBadge,
                                    color: tokens.warningAmberColor,
                                  ),
                                if (item.hasSubtasks)
                                  _TagPill(
                                    label: l10n.todaySubtasksProgress(
                                      item.completedLeafCount,
                                      item.totalLeafCount,
                                    ),
                                    color: theme.colorScheme.secondary,
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              // 1-Tap Play Pomodoro button right next to each incomplete task
              if (!completed)
                IconButton(
                  tooltip: l10n.todayStartPomodoro,
                  constraints:
                      const BoxConstraints(minWidth: 48, minHeight: 48),
                  icon: Icon(
                    Icons.play_circle_filled_rounded,
                    color: theme.colorScheme.primary,
                    size: 30,
                  ),
                  onPressed: () => onStartFocus(task),
                ),
              PopupMenuButton<String>(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onSelected: (v) {
                  if (v == 'edit') onEditTask(task);
                  if (v == 'subtask') onAddSubtask(task.id);
                  if (v == 'carry') onCarryOverSingle(task.id);
                  if (v == 'delete') onDeleteTask(task.id);
                },
                itemBuilder: (_) => [
                  if (!isFrozen)
                    PopupMenuItem(
                      value: 'edit',
                      child: Text(l10n.todayEditTaskTitle),
                    ),
                  if (!isFrozen)
                    PopupMenuItem(
                      value: 'subtask',
                      child: Text(l10n.todayAddSubtaskTooltip),
                    ),
                  if (!completed)
                    PopupMenuItem(
                      value: 'carry',
                      child: Text(l10n.todayCarryoverSingleAction),
                    ),
                  if (!isFrozen)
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
                    : item.completedLeafCount / item.totalLeafCount,
                minHeight: 5,
                backgroundColor: tokens.ringTrackColor,
              ),
            ),
            const SizedBox(height: 6),
            for (final sub in item.subtasks)
              InkWell(
                borderRadius: BorderRadius.circular(tokens.chipRadius),
                onTap: isFrozen
                    ? null
                    : () => onToggleTask(sub.id, !sub.isCompleted),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 48,
                        height: 48,
                        child: Checkbox(
                          value: sub.isCompleted,
                          onChanged: isFrozen
                              ? null
                              : (val) => onToggleTask(sub.id, val ?? false),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          sub.title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            decoration: sub.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            color: sub.isCompleted
                                ? theme.colorScheme.onSurfaceVariant
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                      if (!isFrozen)
                        IconButton(
                          tooltip: l10n.todayDeleteTaskTooltip,
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () => onDeleteTask(sub.id),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(tokens.chipRadius * 0.8),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DailyScoresSummaryCard extends StatelessWidget {
  const _DailyScoresSummaryCard({required this.log});

  final DailyLog? log;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final prod = log?.productivityScore;
    final antiWaste = log?.antiWasteScore;
    final highlight = log?.highlight;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.todayQuickScoresTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: tokens.itemSpacing * 0.75),
            Row(
              children: [
                Expanded(
                  child: _ScoreTile(
                    label: l10n.todayProductivityLabel,
                    valueText:
                        prod != null ? '$prod / 10' : l10n.todayNotRatedYet,
                    color: theme.colorScheme.primary,
                  ),
                ),
                SizedBox(width: tokens.itemSpacing * 0.75),
                Expanded(
                  child: _ScoreTile(
                    label: l10n.todayAntiWasteLabel,
                    valueText: antiWaste != null
                        ? '$antiWaste / 10'
                        : l10n.todayNotRatedYet,
                    color: tokens.successColor,
                  ),
                ),
              ],
            ),
            if (highlight != null && highlight.isNotEmpty) ...[
              SizedBox(height: tokens.itemSpacing * 0.75),
              Container(
                padding: EdgeInsets.all(tokens.cardPadding * 0.75),
                decoration: BoxDecoration(
                  color: tokens.subtleSurface,
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                  border: Border.all(color: tokens.borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 16,
                          color: theme.colorScheme.secondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.todayHighlightLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(highlight, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScoreTile extends StatelessWidget {
  const _ScoreTile({
    required this.label,
    required this.valueText,
    required this.color,
  });

  final String label;
  final String valueText;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    return Container(
      padding: EdgeInsets.all(tokens.cardPadding * 0.75),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(tokens.chipRadius),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            valueText,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
