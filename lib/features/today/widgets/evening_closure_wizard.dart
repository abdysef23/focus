import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/design_directions.dart';
import '../../../core/utils/logical_date.dart';
import '../../../data/local/database.dart';
import '../../../data/repositories/challenges_repository.dart';
import '../../../data/repositories/today_repository.dart';
import '../../../data/sync/sync_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../challenges/challenges_providers.dart';
import '../../shared/keyboard_spacer.dart';
import '../../shared/quick_add_sheet.dart';
import '../today_providers.dart';

/// Opens the 4-step Evening Closure Wizard (`<=60s` target):
/// 1. Review Remaining & Procrastination (`defer_count >= 3`: Split / Someday / Delete)
/// 2. Daily Scores & Challenges check-in
/// 3. Prepare Tomorrow (top priorities & quick-add)
/// 4. Close & Freeze Day (locks historical `daily_stats` BEFORE carry-over copies)
Future<bool> showEveningClosureWizard(
  BuildContext context, {
  required String todayDate,
  required DailyLog? log,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _EveningClosureWizardSheet(
      todayDate: todayDate,
      initialProductivity: log?.productivityScore ?? 7,
      initialAntiWaste: log?.antiWasteScore ?? 7,
      initialHighlight: log?.highlight ?? '',
      initialIsOffDay: log?.dayType == 'off',
    ),
  );
  return saved ?? false;
}

class _EveningClosureWizardSheet extends ConsumerStatefulWidget {
  const _EveningClosureWizardSheet({
    required this.todayDate,
    required this.initialProductivity,
    required this.initialAntiWaste,
    required this.initialHighlight,
    required this.initialIsOffDay,
  });

  final String todayDate;
  final int initialProductivity;
  final int initialAntiWaste;
  final String initialHighlight;
  final bool initialIsOffDay;

  @override
  ConsumerState<_EveningClosureWizardSheet> createState() =>
      _EveningClosureWizardSheetState();
}

class _EveningClosureWizardSheetState
    extends ConsumerState<_EveningClosureWizardSheet> {
  int _step = 0;
  late double _productivity;
  late double _antiWaste;
  late final TextEditingController _highlightCtrl;
  late bool _isOffDay;
  bool _carryOverToTomorrow = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _productivity = widget.initialProductivity.toDouble().clamp(0, 10);
    _antiWaste = widget.initialAntiWaste.toDouble().clamp(0, 10);
    _highlightCtrl = TextEditingController(text: widget.initialHighlight);
    _isOffDay = widget.initialIsOffDay;
  }

  @override
  void dispose() {
    _highlightCtrl.dispose();
    super.dispose();
  }

  Future<void> _openSplitDialog(TaskItem task) async {
    final raw = await showDialog<String>(
      context: context,
      builder: (_) => const _SplitTaskDialog(),
    );
    if (raw == null || !mounted) return;
    final lines = [
      for (final line in raw.split('\n'))
        if (line.trim().isNotEmpty) line.trim(),
    ];
    if (lines.isEmpty) return;

    await ref.read(todayRepositoryProvider).splitTaskIntoSubtasks(
          parentTaskId: task.id,
          subtaskTitles: lines,
        );
    if (mounted) {
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    }
  }

  Future<void> _commitClosure() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);

    try {
      final tomorrowDate = LogicalDate.addDays(widget.todayDate, 1);
      await ref.read(todayRepositoryProvider).closeDayWithCarryover(
            todayDate: widget.todayDate,
            tomorrowDate: tomorrowDate,
            productivityScore: _productivity.round(),
            antiWasteScore: _antiWaste.round(),
            highlight: _highlightCtrl.text,
            dayType: _isOffDay ? 'off' : 'normal',
            carryOverToTomorrow: _carryOverToTomorrow,
          );
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      if (!mounted) return;
      navigator.pop(true);
      messenger
        ?..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l10n.closeDaySavedSnackbar)));
    } catch (err) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger
        ?..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(err.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final tomorrowDate = LogicalDate.addDays(widget.todayDate, 1);
    final weekStartDay =
        ref.watch(userSettingsStreamProvider).value?.weekStartDay ?? 6;

    final todayTasks =
        ref.watch(dayTasksStreamProvider(widget.todayDate)).value ??
            const <TaskWithSubtasks>[];
    final unfinished = [
      for (final t in todayTasks)
        if (!t.effectiveCompleted) t,
    ];
    var totalLeaves = 0;
    var doneLeaves = 0;
    for (final t in todayTasks) {
      totalLeaves += t.totalLeafCount;
      doneLeaves += t.completedLeafCount;
    }

    final stepTitles = [
      l10n.closureStep1Title,
      l10n.closureStep2Title,
      l10n.closureStep3Title,
      l10n.closureStep4Title,
    ];

    return Padding(
      padding: EdgeInsets.all(tokens.pagePadding),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.nightlight_round_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stepTitles[_step],
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.closureStepLabel(_step + 1, 4),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (_step + 1) / 4,
                minHeight: 5,
                backgroundColor: tokens.ringTrackColor,
              ),
            ),
            const SizedBox(height: 14),

            if (_step == 0)
              _Step1RemainingTasks(
                unfinished: unfinished,
                carryOver: _carryOverToTomorrow,
                onToggleCarryOver: (v) =>
                    setState(() => _carryOverToTomorrow = v),
                onSplit: _openSplitDialog,
                onMoveSomeday: (taskId) async {
                  await ref.read(todayRepositoryProvider).moveTaskBucket(
                        taskId: taskId,
                        targetBucket: 'someday',
                      );
                  ref
                      .read(syncControllerProvider.notifier)
                      .scheduleInactivitySync();
                },
                onDelete: (taskId) async {
                  await ref
                      .read(todayRepositoryProvider)
                      .softDeleteTask(taskId);
                  ref
                      .read(syncControllerProvider.notifier)
                      .scheduleInactivitySync();
                },
              )
            else if (_step == 1)
              _Step2ScoresAndChallenges(
                todayDate: widget.todayDate,
                productivity: _productivity,
                antiWaste: _antiWaste,
                highlightCtrl: _highlightCtrl,
                isOffDay: _isOffDay,
                onProductivityChanged: (v) =>
                    setState(() => _productivity = v),
                onAntiWasteChanged: (v) => setState(() => _antiWaste = v),
                onOffDayChanged: (v) => setState(() => _isOffDay = v),
              )
            else if (_step == 2)
              _Step3PrepareTomorrow(
                todayDate: widget.todayDate,
                tomorrowDate: tomorrowDate,
                weekStartDay: weekStartDay,
              )
            else
              _Step4FreezeConfirm(
                doneLeaves: doneLeaves,
                totalLeaves: totalLeaves,
                productivity: _productivity.round(),
                antiWaste: _antiWaste.round(),
                carryOver: _carryOverToTomorrow && unfinished.isNotEmpty,
                unfinishedCount: unfinished.length,
              ),

            const SizedBox(height: 16),
            Row(
              children: [
                if (_step > 0) ...[
                  OutlinedButton(
                    onPressed:
                        _saving ? null : () => setState(() => _step -= 1),
                    child: Text(l10n.closureBackButton),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: _step < 3
                      ? FilledButton.icon(
                          onPressed: () => setState(() => _step += 1),
                          icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                          label: Text(l10n.closureNextButton),
                        )
                      : FilledButton.icon(
                          onPressed: _saving ? null : _commitClosure,
                          icon: const Icon(
                            Icons.lock_clock_outlined,
                            size: 18,
                          ),
                          label: Text(l10n.closeDaySaveButton),
                        ),
                ),
              ],
            ),
            const KeyboardInsetSpacer(),
          ],
        ),
      ),
    );
  }
}

class _Step1RemainingTasks extends StatelessWidget {
  const _Step1RemainingTasks({
    required this.unfinished,
    required this.carryOver,
    required this.onToggleCarryOver,
    required this.onSplit,
    required this.onMoveSomeday,
    required this.onDelete,
  });

  final List<TaskWithSubtasks> unfinished;
  final bool carryOver;
  final ValueChanged<bool> onToggleCarryOver;
  final ValueChanged<TaskItem> onSplit;
  final ValueChanged<String> onMoveSomeday;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (unfinished.isEmpty)
          Card(
            child: Padding(
              padding: EdgeInsets.all(tokens.cardPadding),
              child: Text(
                l10n.todayEmptyTasksTitle,
                textAlign: TextAlign.center,
              ),
            ),
          )
        else ...[
          for (final item in unfinished) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: tokens.subtleSurface,
                borderRadius: BorderRadius.circular(tokens.chipRadius),
                border: Border.all(
                  color: item.task.deferCount >= 3
                      ? tokens.warningAmberColor.withValues(alpha: 0.65)
                      : tokens.borderColor,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.task.title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (item.task.deferCount >= 3)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.warningAmberColor
                                .withValues(alpha: 0.14),
                            borderRadius:
                                BorderRadius.circular(tokens.chipRadius),
                          ),
                          child: Text(
                            l10n.closureProcrastinationBadge(
                              item.task.deferCount,
                            ),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: tokens.warningAmberColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (item.task.deferCount >= 3) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ActionChip(
                          avatar: const Icon(Icons.call_split_rounded, size: 16),
                          label: Text(l10n.closureActionSplit),
                          onPressed: () => onSplit(item.task),
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.upcoming_outlined, size: 16),
                          label: Text(l10n.closureActionSomeday),
                          onPressed: () => onMoveSomeday(item.task.id),
                        ),
                        ActionChip(
                          avatar: Icon(
                            Icons.delete_outline_rounded,
                            size: 16,
                            color: theme.colorScheme.error,
                          ),
                          label: Text(l10n.closureActionDelete),
                          onPressed: () => onDelete(item.task.id),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.closeDayCarryoverTomorrowSwitch),
            value: carryOver,
            onChanged: onToggleCarryOver,
          ),
        ],
      ],
    );
  }
}

class _Step2ScoresAndChallenges extends ConsumerWidget {
  const _Step2ScoresAndChallenges({
    required this.todayDate,
    required this.productivity,
    required this.antiWaste,
    required this.highlightCtrl,
    required this.isOffDay,
    required this.onProductivityChanged,
    required this.onAntiWasteChanged,
    required this.onOffDayChanged,
  });

  final String todayDate;
  final double productivity;
  final double antiWaste;
  final TextEditingController highlightCtrl;
  final bool isOffDay;
  final ValueChanged<double> onProductivityChanged;
  final ValueChanged<double> onAntiWasteChanged;
  final ValueChanged<bool> onOffDayChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final challenges = ref.watch(challengesSummaryProvider(todayDate)).value ??
        const <ChallengeWithLogs>[];
    final activeChallenges = [
      for (final c in challenges)
        if (c.challenge.isActive &&
            todayDate.compareTo(c.challenge.startDate) >= 0 &&
            todayDate.compareTo(c.challenge.endDate) <= 0)
          c,
    ];
    final suggestedScore =
        ref.watch(challengeSuggestedScoreProvider(todayDate)).value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${l10n.todayProductivityLabel}: ${productivity.round()} / 10'),
        Slider(
          value: productivity,
          min: 0,
          max: 10,
          divisions: 10,
          label: '${productivity.round()}',
          onChanged: onProductivityChanged,
        ),
        Text('${l10n.todayAntiWasteLabel}: ${antiWaste.round()} / 10'),
        Slider(
          value: antiWaste,
          min: 0,
          max: 10,
          divisions: 10,
          label: '${antiWaste.round()}',
          onChanged: onAntiWasteChanged,
        ),
        TextField(
          controller: highlightCtrl,
          maxLines: 2,
          decoration: InputDecoration(
            hintText: l10n.closeDayHighlightHint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.chipRadius),
            ),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.closeDayOffDaySwitch),
          value: isOffDay,
          onChanged: onOffDayChanged,
        ),
        const Divider(height: 16),
        if (activeChallenges.isEmpty)
          Text(
            l10n.closureChallengesEmpty,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else ...[
          Text(
            l10n.navChallenges,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          for (final item in activeChallenges) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.challenge.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                for (final score in const [10, 7, 4])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    child: ChoiceChip(
                      selected: item.logs
                              .where((l) => l.date == todayDate)
                              .firstOrNull
                              ?.score ==
                          score,
                      label: Text('$score'),
                      onSelected: (_) async {
                        await ref
                            .read(challengesRepositoryProvider)
                            .logChallengeDay(
                              challengeId: item.challenge.id,
                              date: todayDate,
                              score: score,
                            );
                        ref
                            .read(syncControllerProvider.notifier)
                            .scheduleInactivitySync();
                      },
                    ),
                  ),
                if (suggestedScore != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    child: ActionChip(
                      label: Text('${l10n.challengesApplySuggestion} $suggestedScore'),
                      onPressed: () async {
                        await ref
                            .read(challengesRepositoryProvider)
                            .logChallengeDay(
                              challengeId: item.challenge.id,
                              date: todayDate,
                              score: suggestedScore,
                            );
                        ref
                            .read(syncControllerProvider.notifier)
                            .scheduleInactivitySync();
                      },
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
          ],
        ],
      ],
    );
  }
}

class _Step3PrepareTomorrow extends ConsumerWidget {
  const _Step3PrepareTomorrow({
    required this.todayDate,
    required this.tomorrowDate,
    required this.weekStartDay,
  });

  final String todayDate;
  final String tomorrowDate;
  final int weekStartDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final tomorrowTasks =
        ref.watch(dayTasksStreamProvider(tomorrowDate)).value ??
            const <TaskWithSubtasks>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  tomorrowDate,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: () => showUnifiedQuickAddSheet(
                context,
                ref,
                todayDate: todayDate,
                weekStartDay: weekStartDay,
                initialDestination: QuickAddDestination.tomorrow,
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l10n.todayAddTaskButton),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (tomorrowTasks.isEmpty)
          Card(
            child: Padding(
              padding: EdgeInsets.all(tokens.cardPadding),
              child: Text(
                l10n.closurePrepareTomorrowEmpty,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          for (final item in tomorrowTasks)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item.task.title),
              trailing: IconButton(
                icon: Icon(
                  item.task.isTopPriority
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: item.task.isTopPriority
                      ? tokens.warningAmberColor
                      : theme.colorScheme.onSurfaceVariant,
                ),
                onPressed: () async {
                  final nextTop = !item.task.isTopPriority;
                  final ok = await ref
                      .read(todayRepositoryProvider)
                      .setTaskTopPriority(
                        taskId: item.task.id,
                        isTopPriority: nextTop,
                      );
                  if (!ok && nextTop) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..clearSnackBars()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(l10n.todayTopPriorityMaxSnackbar),
                        ),
                      );
                    return;
                  }
                  ref
                      .read(syncControllerProvider.notifier)
                      .scheduleInactivitySync();
                },
              ),
            ),
      ],
    );
  }
}

class _Step4FreezeConfirm extends StatelessWidget {
  const _Step4FreezeConfirm({
    required this.doneLeaves,
    required this.totalLeaves,
    required this.productivity,
    required this.antiWaste,
    required this.carryOver,
    required this.unfinishedCount,
  });

  final int doneLeaves;
  final int totalLeaves;
  final int productivity;
  final int antiWaste;
  final bool carryOver;
  final int unfinishedCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.closureFreezeSummary(doneLeaves, totalLeaves),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.todayProductivityLabel}: $productivity/10 · ${l10n.todayAntiWasteLabel}: $antiWaste/10',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
              if (carryOver) ...[
              const SizedBox(height: 4),
              Text(
                '${l10n.closeDayCarryoverTomorrowSwitch} ($unfinishedCount)',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SplitTaskDialog extends StatefulWidget {
  const _SplitTaskDialog();

  @override
  State<_SplitTaskDialog> createState() => _SplitTaskDialogState();
}

class _SplitTaskDialogState extends State<_SplitTaskDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.closureSplitTitle),
      content: DelayedFocusField(
        delay: const Duration(milliseconds: 220),
        builder: (_, focusNode) => TextField(
          controller: _ctrl,
          focusNode: focusNode,
          autofocus: false,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: l10n.closureSplitHint,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_ctrl.text),
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}
