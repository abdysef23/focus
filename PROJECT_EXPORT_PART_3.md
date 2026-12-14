# Project Code Export for AI Review (Part 3 of 3)

---

## lib/features/today/widgets/evening_closure_wizard.dart
- **Path:** lib/features/today/widgets/evening_closure_wizard.dart

`dart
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
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.closureSplitTitle),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: l10n.closureSplitHint,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text),
            child: Text(l10n.saveAction),
          ),
        ],
      ),
    );
    ctrl.dispose();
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
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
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
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.pagePadding,
        tokens.pagePadding,
        tokens.pagePadding,
        tokens.pagePadding + bottomInset,
      ),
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
        if (c.challenge.isActive) c,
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
                  await ref.read(todayRepositoryProvider).setTaskTopPriority(
                        taskId: item.task.id,
                        isTopPriority: !item.task.isTopPriority,
                      );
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

`

---

## lib/features/today/widgets/numbered_notes_card.dart
- **Path:** lib/features/today/widgets/numbered_notes_card.dart

`dart
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/design_directions.dart';
import '../../../core/utils/notes_helper.dart';
import '../../../data/repositories/today_repository.dart';
import '../../../data/sync/sync_service.dart';
import '../../../l10n/app_localizations.dart';

class NumberedNotesCard extends ConsumerStatefulWidget {
  const NumberedNotesCard({
    super.key,
    required this.logicalDate,
    required this.notesText,
    required this.extractedTags,
    required this.onSaveNotes,
    required this.onOpenQuickCapture,
  });

  final String logicalDate;
  final String notesText;
  final List<String> extractedTags;
  final Future<void> Function(String text) onSaveNotes;
  final VoidCallback onOpenQuickCapture;

  @override
  ConsumerState<NumberedNotesCard> createState() => _NumberedNotesCardState();
}

class _NumberedNotesCardState extends ConsumerState<NumberedNotesCard> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late final AppLifecycleListener _lifecycleListener;
  late final TodayRepository _cachedTodayRepo;
  late final SyncController _cachedSyncCtrl;

  Timer? _debounceTimer;
  String _lastSavedText = '';
  bool _isDirty = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _cachedTodayRepo = ref.read(todayRepositoryProvider);
    _cachedSyncCtrl = ref.read(syncControllerProvider.notifier);
    _lastSavedText = widget.notesText;
    _controller = TextEditingController(text: widget.notesText);
    _focusNode = FocusNode()..addListener(_handleFocusChange);
    _lifecycleListener = AppLifecycleListener(
      onPause: _flushImmediately,
      onInactive: _flushImmediately,
      onDetach: _flushImmediately,
      onHide: _flushImmediately,
    );
  }

  @override
  void didUpdateWidget(covariant NumberedNotesCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.logicalDate != widget.logicalDate) {
      _debounceTimer?.cancel();
      _isDirty = false;
      _lastSavedText = widget.notesText;
      _controller.text = widget.notesText;
    } else if (!_isDirty &&
        widget.notesText != _lastSavedText &&
        widget.notesText != _controller.text) {
      _lastSavedText = widget.notesText;
      _controller.value = TextEditingValue(
        text: widget.notesText,
        selection: TextSelection.collapsed(offset: widget.notesText.length),
      );
    }
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus) {
      _flushImmediately();
    }
  }

  void _onChanged(String value) {
    _isDirty = value != _lastSavedText;
    if (mounted) setState(() {});
    _debounceTimer?.cancel();
    if (!_isDirty) return;
    _debounceTimer = Timer(const Duration(milliseconds: 500), _flushImmediately);
  }

  Future<void> _flushImmediately() async {
    _debounceTimer?.cancel();
    final current = _controller.text;
    if (!_isDirty && current == _lastSavedText) return;

    if (mounted) {
      setState(() {
        _isSaving = true;
      });
    }
    _lastSavedText = current;
    _isDirty = false;
    await _persistNotesSafe(current);
    if (mounted) {
      setState(() {
        _isSaving = false;
      });
    }
  }

  Future<void> _persistNotesSafe(String text) async {
    if (mounted) {
      await widget.onSaveNotes(text);
    } else {
      await _cachedTodayRepo.updateNotes(
        date: widget.logicalDate,
        notesText: text,
      );
      _cachedSyncCtrl.scheduleInactivitySync();
    }
  }

  void _insertTimestamp() {
    final tag = '${NotesHelper.formatTimeTag(DateTime.now())} ';
    final value = _controller.value;
    final text = value.text;
    final selection = value.selection;

    String updated;
    int nextOffset;

    if (selection.isValid && selection.start >= 0) {
      updated = text.replaceRange(selection.start, selection.end, tag);
      nextOffset = selection.start + tag.length;
    } else if (text.trim().isEmpty) {
      updated = '1. $tag';
      nextOffset = updated.length;
    } else {
      final separator = text.endsWith('\n') || text.endsWith(' ') ? '' : ' ';
      updated = '$text$separator$tag';
      nextOffset = updated.length;
    }

    if (updated.length > NotesHelper.maxNotesLength) return;

    _controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: nextOffset),
    );
    _onChanged(updated);
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    if (_isDirty || _controller.text != _lastSavedText) {
      unawaited(
        _cachedTodayRepo
            .updateNotes(date: widget.logicalDate, notesText: _controller.text)
            .then((_) => _cachedSyncCtrl.scheduleInactivitySync()),
      );
    }
    _lifecycleListener.dispose();
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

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
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.todayNotesTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  _isSaving || _isDirty
                      ? l10n.todayNotesSavingLabel
                      : l10n.todayAutoSavedLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: _isSaving || _isDirty
                        ? theme.colorScheme.secondary
                        : tokens.successColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: tokens.itemSpacing * 0.75),
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              maxLines: 8,
              minLines: 4,
              maxLength: NotesHelper.maxNotesLength,
              onChanged: _onChanged,
              inputFormatters: [
                _NumberedNewlineFormatter(),
              ],
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
              decoration: InputDecoration(
                hintText: l10n.todayNotesHint,
                filled: true,
                fillColor: tokens.subtleSurface,
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                  borderSide: BorderSide(color: tokens.borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                  borderSide: BorderSide(color: tokens.borderColor),
                ),
              ),
            ),
            if (widget.extractedTags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.todayNotesTagsTitle,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  for (final tag in widget.extractedTags)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.warningAmberColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(tokens.chipRadius),
                      ),
                      child: Text(
                        '#$tag',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: tokens.warningAmberColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: widget.onOpenQuickCapture,
                  icon: const Icon(Icons.bolt_rounded, size: 18),
                  label: Text(l10n.todayQuickCaptureButton),
                ),
                OutlinedButton.icon(
                  onPressed: _insertTimestamp,
                  icon: const Icon(Icons.schedule_rounded, size: 18),
                  label: Text(l10n.todayInsertTimeButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberedNewlineFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return NotesHelper.handleNumberedNewline(
      previous: oldValue,
      next: newValue,
    );
  }
}

`

---

## lib/features/today/widgets/today_header_card.dart
- **Path:** lib/features/today/widgets/today_header_card.dart

`dart
import 'dart:math' as math;

import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/design_directions.dart';
import '../../../core/utils/logical_date.dart';
import '../../../l10n/app_localizations.dart';

class TodayHeaderCard extends StatelessWidget {
  const TodayHeaderCard({
    super.key,
    required this.logicalDate,
    required this.progress,
    required this.doneLeaves,
    required this.totalLeaves,
    required this.streakDays,
    required this.wastedMinutes,
    required this.focusMinutes,
    required this.netFocusPercent,
    required this.isOffDay,
    this.isFrozen = false,
    required this.onWastedTimeTap,
    required this.onToggleOffDay,
  });

  final String logicalDate;
  final double progress;
  final int doneLeaves;
  final int totalLeaves;
  final int streakDays;
  final int wastedMinutes;
  final int focusMinutes;
  final int netFocusPercent;
  final bool isOffDay;
  final bool isFrozen;
  final VoidCallback onWastedTimeTap;
  final VoidCallback onToggleOffDay;

  static final Map<String, DateFormat> _formatterCache = {};
  static final Map<String, String> _formattedDateCache = {};

  static String _cachedFormattedDate(String localeName, String logicalDate) {
    final key = '$localeName|$logicalDate';
    final cached = _formattedDateCache[key];
    if (cached != null) return cached;
    if (_formattedDateCache.length > 32) {
      _formattedDateCache.clear();
    }
    final formatter = _formatterCache.putIfAbsent(
      localeName,
      () => DateFormat.yMMMMEEEEd(localeName),
    );
    final formatted = formatter.format(LogicalDate.parseYmdUtc(logicalDate));
    _formattedDateCache[key] = formatted;
    return formatted;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final percent = (progress * 100).round();
    final remainingLeaves = math.max(0, totalLeaves - doneLeaves);

    final localeName = Localizations.localeOf(context).languageCode;
    final formattedDate = _cachedFormattedDate(localeName, logicalDate);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formattedDate,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: tokens.itemSpacing * 0.75),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _MetricPill(
                            icon: Icons.local_fire_department_rounded,
                            color: tokens.streakColor,
                            label: l10n.todayStreakLabel(streakDays),
                          ),
                          if (focusMinutes > 0 || wastedMinutes > 0)
                            _MetricPill(
                              icon: Icons.center_focus_strong_rounded,
                              color: theme.colorScheme.primary,
                              label: l10n.todayNetFocusLabel(netFocusPercent),
                            ),
                          InkWell(
                            borderRadius:
                                BorderRadius.circular(tokens.chipRadius),
                            onTap: isFrozen ? null : onToggleOffDay,
                            child: _MetricPill(
                              icon: isOffDay
                                  ? Icons.beach_access_rounded
                                  : Icons.work_outline_rounded,
                              color: isOffDay
                                  ? theme.colorScheme.secondary
                                  : theme.colorScheme.onSurfaceVariant,
                              label: isOffDay
                                  ? l10n.todayOffDayBadge
                                  : l10n.todayMarkOffDay,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _ProgressRing(
                  progress: progress,
                  percent: percent,
                  label: l10n.todayProgressRingLabel,
                ),
              ],
            ),
            SizedBox(height: tokens.itemSpacing),
            // 4-Stat Summary Bar (Image 2 layout reference with AppDesignTokens)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.cardPadding * 0.75,
                vertical: tokens.cardPadding * 0.65,
              ),
              decoration: BoxDecoration(
                color: tokens.subtleSurface,
                borderRadius: BorderRadius.circular(tokens.chipRadius),
                border: Border.all(color: tokens.borderColor),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final items = [
                    _QuadStatItem(
                      value: '$remainingLeaves',
                      label: l10n.todayStatRemaining,
                      color: theme.colorScheme.secondary,
                    ),
                    _QuadStatItem(
                      value: '$doneLeaves',
                      label: l10n.todayStatCompleted,
                      color: tokens.successColor,
                    ),
                    _QuadStatItem(
                      value: _formatHhMm(focusMinutes),
                      label: l10n.todayStatFocusTime,
                      color: theme.colorScheme.primary,
                    ),
                    _QuadStatItem(
                      value: _formatHhMm(wastedMinutes),
                      label: l10n.todayStatWasteTime,
                      color: tokens.warningAmberColor,
                      onTap: onWastedTimeTap,
                    ),
                  ];

                  if (constraints.maxWidth < 360) {
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: items[0]),
                            Expanded(child: items[1]),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(child: items[2]),
                            Expanded(child: items[3]),
                          ],
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      for (final item in items)
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: item,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatHhMm(int totalMinutes) {
    final safe = totalMinutes < 0 ? 0 : totalMinutes;
    final h = (safe ~/ 60).toString().padLeft(2, '0');
    final m = (safe % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class _QuadStatItem extends StatelessWidget {
  const _QuadStatItem({
    required this.value,
    required this.label,
    required this.color,
    this.onTap,
  });

  final String value;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: content,
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(tokens.chipRadius),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.progress,
    required this.percent,
    required this.label,
  });

  final double progress;
  final int percent;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return Semantics(
      label: '$label: $percent%',
      child: SizedBox(
        width: 82,
        height: 82,
        child: CustomPaint(
          painter: _RingPainter(
            progress: progress,
            trackColor: tokens.ringTrackColor,
            progressColor: theme.colorScheme.primary,
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$percent%',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    Text(
                      label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 10,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 8.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}

`

---

## lib/features/today/widgets/today_sheets.dart
- **Path:** lib/features/today/widgets/today_sheets.dart

`dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/design_directions.dart';
import '../../../core/utils/logical_date.dart';
import '../../../core/utils/waste_reason_helper.dart';
import '../../../data/local/database.dart';
import '../../../l10n/app_localizations.dart';
import '../today_providers.dart';

Future<String?> showAddTaskDialog(
  BuildContext context, {
  required bool isSubtask,
}) async {
  final result = await showDialog<String>(
    context: context,
    builder: (_) => _AddTaskDialog(isSubtask: isSubtask),
  );
  if (result == null || result.isEmpty) return null;
  return result;
}

class _AddTaskDialog extends StatefulWidget {
  const _AddTaskDialog({required this.isSubtask});

  final bool isSubtask;

  @override
  State<_AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<_AddTaskDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(
        widget.isSubtask
            ? l10n.todayAddSubtaskDialogTitle
            : l10n.todayAddTaskDialogTitle,
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          hintText: l10n.todayTaskTitleHint,
        ),
        onSubmitted: (value) => Navigator.of(context).pop(value.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(l10n.addAction),
        ),
      ],
    );
  }
}

Future<String?> showQuickCaptureSheet(BuildContext context) async {
  final result = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _QuickCaptureSheet(),
  );
  if (result == null || result.isEmpty) return null;
  return result;
}

class _QuickCaptureSheet extends StatefulWidget {
  const _QuickCaptureSheet();

  @override
  State<_QuickCaptureSheet> createState() => _QuickCaptureSheetState();
}

class _QuickCaptureSheetState extends State<_QuickCaptureSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return Padding(
      padding: EdgeInsets.all(tokens.pagePadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.todayQuickCaptureTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 3,
            minLines: 2,
            decoration: InputDecoration(
              hintText: l10n.todayQuickCaptureHint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.chipRadius),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.cancelAction),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () =>
                    Navigator.of(context).pop(_controller.text.trim()),
                child: Text(l10n.saveAction),
              ),
            ],
          ),
          const _KeyboardSpacer(),
        ],
      ),
    );
  }
}

class TimeWasteSubmission {
  const TimeWasteSubmission({
    required this.reason,
    required this.minutes,
    this.note,
  });

  final String reason;
  final int minutes;
  final String? note;
}

Future<TimeWasteSubmission?> showTimeWasteSheet(
  BuildContext context, {
  required List<TimeWasteEntry> existingEntries,
  required Future<void> Function(String id) onDeleteEntry,
}) {
  return showModalBottomSheet<TimeWasteSubmission>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _TimeWasteSheet(
      existingEntries: existingEntries,
      onDeleteEntry: onDeleteEntry,
    ),
  );
}

class _TimeWasteSheet extends StatefulWidget {
  const _TimeWasteSheet({
    required this.existingEntries,
    required this.onDeleteEntry,
  });

  final List<TimeWasteEntry> existingEntries;
  final Future<void> Function(String id) onDeleteEntry;

  @override
  State<_TimeWasteSheet> createState() => _TimeWasteSheetState();
}

class _TimeWasteSheetState extends State<_TimeWasteSheet> {
  static const _minutePresets = [5, 10, 15, 30, 45, 60];

  final _noteController = TextEditingController();
  final _customMinutesController = TextEditingController(text: '15');
  String _selectedReasonKey = WasteReasonHelper.presetKeys.first;
  int _selectedMinutes = 15;
  late List<TimeWasteEntry> _entries;

  @override
  void initState() {
    super.initState();
    _entries = List.of(widget.existingEntries);
  }

  @override
  void dispose() {
    _noteController.dispose();
    _customMinutesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return Padding(
      padding: EdgeInsets.all(tokens.pagePadding),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.todayWastedTimeSheetTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.todayWastedTimeReasonLabel,
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final key in WasteReasonHelper.presetKeys)
                  ChoiceChip(
                    selected: _selectedReasonKey == key,
                    label: Text(WasteReasonHelper.localizedLabel(l10n, key)),
                    onSelected: (_) => setState(() => _selectedReasonKey = key),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.todayWastedTimeMinutesLabel,
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final mins in _minutePresets)
                  ChoiceChip(
                    selected: _selectedMinutes == mins,
                    label: Text('$mins'),
                    onSelected: (_) => setState(() {
                      _selectedMinutes = mins;
                      _customMinutesController.text = '$mins';
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _customMinutesController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.timerMinutesInputLabel,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                ),
              ),
              onChanged: (v) {
                final parsed = int.tryParse(v.trim());
                if (parsed != null && parsed >= 1 && parsed <= 1440) {
                  setState(() => _selectedMinutes = parsed);
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                hintText: l10n.todayWastedTimeNoteHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                final typed = int.tryParse(_customMinutesController.text.trim());
                final safeMins = (typed ?? _selectedMinutes).clamp(1, 1440);
                Navigator.of(context).pop(
                  TimeWasteSubmission(
                    reason: _selectedReasonKey,
                    minutes: safeMins,
                    note: _noteController.text,
                  ),
                );
              },
              child: Text(l10n.saveAction),
            ),
            if (_entries.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Text(
                l10n.todayWastedTimeLogListTitle,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              for (final entry in _entries)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${WasteReasonHelper.localizedLabel(l10n, entry.reason)} · ${entry.minutes}m',
                  ),
                  subtitle: entry.note != null ? Text(entry.note!) : null,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () async {
                      await widget.onDeleteEntry(entry.id);
                      if (mounted) {
                        setState(() {
                          _entries.removeWhere((e) => e.id == entry.id);
                        });
                      }
                    },
                  ),
                ),
            ],
            const _KeyboardSpacer(),
          ],
        ),
      ),
    );
  }
}

class CloseDayResult {
  const CloseDayResult({
    required this.productivityScore,
    required this.antiWasteScore,
    required this.highlight,
    required this.isOffDay,
    required this.carryOverToTomorrow,
  });

  final int productivityScore;
  final int antiWasteScore;
  final String highlight;
  final bool isOffDay;
  final bool carryOverToTomorrow;
}

Future<CloseDayResult?> showCloseDaySheet(
  BuildContext context, {
  required int initialProductivity,
  required int initialAntiWaste,
  required String? initialHighlight,
  required bool initialIsOffDay,
  required bool hasUnfinishedTasks,
}) {
  return showModalBottomSheet<CloseDayResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _CloseDaySheet(
      initialProductivity: initialProductivity,
      initialAntiWaste: initialAntiWaste,
      initialHighlight: initialHighlight,
      initialIsOffDay: initialIsOffDay,
      hasUnfinishedTasks: hasUnfinishedTasks,
    ),
  );
}

class _CloseDaySheet extends StatefulWidget {
  const _CloseDaySheet({
    required this.initialProductivity,
    required this.initialAntiWaste,
    required this.initialHighlight,
    required this.initialIsOffDay,
    required this.hasUnfinishedTasks,
  });

  final int initialProductivity;
  final int initialAntiWaste;
  final String? initialHighlight;
  final bool initialIsOffDay;
  final bool hasUnfinishedTasks;

  @override
  State<_CloseDaySheet> createState() => _CloseDaySheetState();
}

class _CloseDaySheetState extends State<_CloseDaySheet> {
  late double _productivity;
  late double _antiWaste;
  late bool _isOffDay;
  late bool _carryOver;
  late final TextEditingController _highlightController;

  @override
  void initState() {
    super.initState();
    _productivity = widget.initialProductivity.toDouble();
    _antiWaste = widget.initialAntiWaste.toDouble();
    _isOffDay = widget.initialIsOffDay;
    _carryOver = widget.hasUnfinishedTasks;
    _highlightController =
        TextEditingController(text: widget.initialHighlight ?? '');
  }

  @override
  void dispose() {
    _highlightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return Padding(
      padding: EdgeInsets.all(tokens.pagePadding),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.closeDayTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.closeDayProductivityPrompt),
                Text(
                  '${_productivity.round()} / 10',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            Slider(
              value: _productivity,
              min: 0,
              max: 10,
              divisions: 10,
              label: '${_productivity.round()}',
              onChanged: (v) => setState(() => _productivity = v),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.closeDayAntiWastePrompt),
                Text(
                  '${_antiWaste.round()} / 10',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: tokens.successColor,
                  ),
                ),
              ],
            ),
            Slider(
              value: _antiWaste,
              min: 0,
              max: 10,
              divisions: 10,
              label: '${_antiWaste.round()}',
              onChanged: (v) => setState(() => _antiWaste = v),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _highlightController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: l10n.closeDayHighlightHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.closeDayOffDaySwitch),
              value: _isOffDay,
              onChanged: (v) => setState(() => _isOffDay = v),
            ),
            if (widget.hasUnfinishedTasks)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.closeDayCarryoverTomorrowSwitch),
                value: _carryOver,
                onChanged: (v) => setState(() => _carryOver = v),
              ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(
                CloseDayResult(
                  productivityScore: _productivity.round(),
                  antiWasteScore: _antiWaste.round(),
                  highlight: _highlightController.text,
                  isOffDay: _isOffDay,
                  carryOverToTomorrow: _carryOver,
                ),
              ),
              icon: const Icon(Icons.nightlight_round_outlined),
              label: Text(l10n.closeDaySaveButton),
            ),
            const _KeyboardSpacer(),
          ],
        ),
      ),
    );
  }
}

Future<bool?> showAbsenceResolutionDialog(
  BuildContext context, {
  required int missedDaysCount,
}) {
  final l10n = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.absenceDialogTitle),
      content: Text(l10n.absenceDialogBody(missedDaysCount)),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.absenceMarkMissedButton),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.absenceMarkOffButton),
        ),
      ],
    ),
  );
}

class TaskEditResult {
  const TaskEditResult({
    required this.title,
    this.projectId,
    required this.estimatedMinutes,
    this.customPomodoroMin,
    required this.priority,
    this.note,
    this.rescheduleDate,
  });

  final String title;
  final String? projectId;
  final int estimatedMinutes;
  final int? customPomodoroMin;
  final int priority;
  final String? note;
  final String? rescheduleDate;
}

Future<TaskEditResult?> showTaskEditorSheet(
  BuildContext context, {
  required TaskItem task,
  required List<Project> projects,
}) {
  return showModalBottomSheet<TaskEditResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _TaskEditorSheet(task: task, projects: projects),
  );
}

class _TaskEditorSheet extends ConsumerStatefulWidget {
  const _TaskEditorSheet({
    required this.task,
    required this.projects,
  });

  final TaskItem task;
  final List<Project> projects;

  @override
  ConsumerState<_TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends ConsumerState<_TaskEditorSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _estCtrl;
  late final TextEditingController _customPomCtrl;
  late final TextEditingController _noteCtrl;
  String? _projectId;
  late int _priority;
  late String _targetDate;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.task.title);
    _estCtrl = TextEditingController(
      text: widget.task.estimatedMinutes > 0
          ? '${widget.task.estimatedMinutes}'
          : '',
    );
    _customPomCtrl = TextEditingController(
      text: widget.task.customPomodoroMin != null
          ? '${widget.task.customPomodoroMin}'
          : '',
    );
    _noteCtrl = TextEditingController(text: widget.task.note ?? '');
    _projectId = widget.task.projectId;
    _priority = widget.task.priority;
    _targetDate = widget.task.date ?? LogicalDate.formatYmd(DateTime.now());
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _estCtrl.dispose();
    _customPomCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final initialUtc = LogicalDate.parseYmdUtc(_targetDate);
    final initial = DateTime(initialUtc.year, initialUtc.month, initialUtc.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _targetDate = LogicalDate.formatYmd(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final cutoffHour =
        ref.watch(userSettingsStreamProvider).value?.dayCutoffHour ?? 4;
    final todayYmd = ref.watch(logicalTodayProvider).value ??
        LogicalDate.computeLogicalDate(DateTime.now(), cutoffHour);
    final tomorrowYmd = LogicalDate.addDays(todayYmd, 1);
    final nextWeekYmd = LogicalDate.addDays(todayYmd, 7);

    return Padding(
      padding: EdgeInsets.all(tokens.pagePadding),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.todayEditTaskTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              decoration: InputDecoration(
                hintText: l10n.todayTaskTitleHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                ),
              ),
            ),
            if (widget.task.parentTaskId == null) ...[
              const SizedBox(height: 12),
              Text(
                '${l10n.todayRescheduleLabel}: $_targetDate',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ChoiceChip(
                    selected: _targetDate == todayYmd,
                    label: Text(l10n.todayRescheduleToday),
                    onSelected: (_) => setState(() => _targetDate = todayYmd),
                  ),
                  ChoiceChip(
                    selected: _targetDate == tomorrowYmd,
                    label: Text(l10n.todayRescheduleTomorrow),
                    onSelected: (_) =>
                        setState(() => _targetDate = tomorrowYmd),
                  ),
                  ChoiceChip(
                    selected: _targetDate == nextWeekYmd,
                    label: Text(l10n.todayRescheduleNextWeek),
                    onSelected: (_) =>
                        setState(() => _targetDate = nextWeekYmd),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.calendar_today_rounded, size: 16),
                    label: Text(l10n.todayReschedulePickDate),
                    onPressed: _pickDate,
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            if (widget.projects.isNotEmpty) ...[
              DropdownButtonFormField<String?>(
                initialValue: widget.projects.any((p) => p.id == _projectId)
                    ? _projectId
                    : null,
                decoration: InputDecoration(
                  labelText: l10n.todayProjectLabel,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(tokens.chipRadius),
                  ),
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.todayNoProject),
                  ),
                  for (final p in widget.projects)
                    DropdownMenuItem<String?>(
                      value: p.id,
                      child: Text(p.name),
                    ),
                ],
                onChanged: (v) => setState(() => _projectId = v),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _estCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.todayEstimatedMinutesLabel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(tokens.chipRadius),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _customPomCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.todayCustomPomodoroLabel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(tokens.chipRadius),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l10n.todayPriorityLabel, style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: [
                ChoiceChip(
                  selected: _priority == 0,
                  label: Text(l10n.todayPriorityNone),
                  onSelected: (_) => setState(() => _priority = 0),
                ),
                ChoiceChip(
                  selected: _priority == 1,
                  label: Text(l10n.todayPriorityLow),
                  onSelected: (_) => setState(() => _priority = 1),
                ),
                ChoiceChip(
                  selected: _priority == 2,
                  label: Text(l10n.todayPriorityMedium),
                  onSelected: (_) => setState(() => _priority = 2),
                ),
                ChoiceChip(
                  selected: _priority == 3,
                  label: Text(l10n.todayPriorityHigh),
                  onSelected: (_) => setState(() => _priority = 3),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteCtrl,
              maxLength: 2000,
              maxLines: 3,
              minLines: 2,
              decoration: InputDecoration(
                hintText: l10n.todayTaskNoteHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                final title = _titleCtrl.text.trim();
                if (title.isEmpty) return;
                final est = int.tryParse(_estCtrl.text.trim()) ?? 0;
                final customPom = int.tryParse(_customPomCtrl.text.trim());
                Navigator.of(context).pop(
                  TaskEditResult(
                    title: title,
                    projectId: _projectId,
                    estimatedMinutes: est.clamp(0, 1440),
                    customPomodoroMin: customPom?.clamp(1, 180),
                    priority: _priority,
                    note: _noteCtrl.text.trim().isEmpty
                        ? null
                        : _noteCtrl.text.trim(),
                    rescheduleDate:
                        _targetDate != widget.task.date ? _targetDate : null,
                  ),
                );
              },
              child: Text(l10n.saveAction),
            ),
            const _KeyboardSpacer(),
          ],
        ),
      ),
    );
  }
}

/// Isolates keyboard `viewInsets.bottom` rebuilds to a leaf widget so the
/// surrounding bottom sheet inputs and selectors never rebuild per keyboard frame.
class _KeyboardSpacer extends StatelessWidget {
  const _KeyboardSpacer();

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: MediaQuery.viewInsetsOf(context).bottom);
  }
}

`

---

## lib/features/today/widgets/weekly_review_sheet.dart
- **Path:** lib/features/today/widgets/weekly_review_sheet.dart

`dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/design_directions.dart';
import '../../../core/utils/logical_date.dart';
import '../../../data/local/database.dart';
import '../../../data/repositories/analytics_repository.dart';
import '../../../data/repositories/today_repository.dart';
import '../../../data/sync/sync_service.dart';
import '../../../l10n/app_localizations.dart';
import '../today_providers.dart';

/// Opens the Friday Weekly Review bottom sheet displaying weekly summary,
/// unresolved leftovers from the previous week, and [WeeklyReviews] storage.
Future<bool> showWeeklyReviewSheet(
  BuildContext context, {
  required String todayDate,
  required String weekStartDate,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _WeeklyReviewSheet(
      todayDate: todayDate,
      weekStartDate: weekStartDate,
    ),
  );
  return saved ?? false;
}

class _WeeklyReviewSheet extends ConsumerStatefulWidget {
  const _WeeklyReviewSheet({
    required this.todayDate,
    required this.weekStartDate,
  });

  final String todayDate;
  final String weekStartDate;

  @override
  ConsumerState<_WeeklyReviewSheet> createState() => _WeeklyReviewSheetState();
}

class _WeeklyReviewSheetState extends ConsumerState<_WeeklyReviewSheet> {
  final _adjustmentCtrl = TextEditingController();
  bool _initializedFromDb = false;
  bool _saving = false;

  @override
  void dispose() {
    _adjustmentCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveReview() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);

    try {
      await ref.read(todayRepositoryProvider).saveWeeklyReview(
            weekStartDate: widget.weekStartDate,
            nextWeekAdjustment: _adjustmentCtrl.text,
          );
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      if (!mounted) return;
      navigator.pop(true);
      messenger
        ?..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l10n.weeklyReviewSavedSnackbar)));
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
    final weekEndDate = LogicalDate.addDays(widget.weekStartDate, 6);
    final reviewAsync =
        ref.watch(weeklyReviewStreamProvider(widget.weekStartDate));
    final review = reviewAsync.value;
    if (!_initializedFromDb && review != null) {
      _initializedFromDb = true;
      _adjustmentCtrl.text = review.nextWeekAdjustment;
    }

    final summary = ref.watch(
      periodAnalyticsProvider((
        startDate: widget.weekStartDate,
        endDate: weekEndDate,
        todayDate: widget.todayDate,
      )),
    ).value;

    final leftovers = ref
            .watch(previousWeekLeftoversStreamProvider(widget.weekStartDate))
            .value ??
        const <TaskWithSubtasks>[];
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.pagePadding,
        tokens.pagePadding,
        tokens.pagePadding,
        tokens.pagePadding + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.auto_graph_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.weeklyReviewBannerTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '${widget.weekStartDate} → $weekEndDate',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (summary != null)
              Card(
                child: Padding(
                  padding: EdgeInsets.all(tokens.cardPadding * 0.85),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      Text(
                        '${l10n.analyticsCumulativeCompletion}: ${summary.cumulativePercent}%',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${l10n.analyticsTotalFocusHours}: ${l10n.analyticsMinutesUnit(summary.totalFocusMinutes)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      Text(
                        '${l10n.analyticsAvgProductivity}: ${summary.avgProductivity?.toStringAsFixed(1) ?? '—'}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            if (leftovers.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                l10n.weeklyReviewLeftoversTitle(leftovers.length),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tokens.warningAmberColor,
                ),
              ),
              const SizedBox(height: 6),
              for (final item in leftovers)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.subtleSurface,
                    borderRadius: BorderRadius.circular(tokens.chipRadius),
                    border: Border.all(color: tokens.borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.task.title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children: [
                          ActionChip(
                            label: Text(l10n.quickAddDestToday),
                            onPressed: () async {
                              await ref
                                  .read(todayRepositoryProvider)
                                  .moveTaskBucket(
                                    taskId: item.task.id,
                                    targetBucket: 'scheduled',
                                    targetDate: widget.todayDate,
                                  );
                            },
                          ),
                          ActionChip(
                            label: Text(l10n.quickAddDestThisWeek),
                            onPressed: () async {
                              await ref
                                  .read(todayRepositoryProvider)
                                  .moveTaskBucket(
                                    taskId: item.task.id,
                                    targetBucket: 'this_week',
                                    targetPlannedWeekStart:
                                        widget.weekStartDate,
                                  );
                            },
                          ),
                          ActionChip(
                            label: Text(l10n.quickAddDestSomeday),
                            onPressed: () async {
                              await ref
                                  .read(todayRepositoryProvider)
                                  .moveTaskBucket(
                                    taskId: item.task.id,
                                    targetBucket: 'someday',
                                  );
                            },
                          ),
                          ActionChip(
                            label: Text(l10n.closureActionDelete),
                            onPressed: () async {
                              await ref
                                  .read(todayRepositoryProvider)
                                  .softDeleteTask(item.task.id);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 12),
            Text(
              l10n.weeklyReviewAdjustmentLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _adjustmentCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _saving ? null : _saveReview,
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.saveAction),
            ),
          ],
        ),
      ),
    );
  }
}

`

---

## lib/l10n/app_ar.arb
- **Path:** lib/l10n/app_ar.arb

`json
{
  "@@locale": "ar",
  "appTitle": "محاسبة النفس",
  "navToday": "اليوم",
  "navChallenges": "التحديات",
  "navAnalytics": "التحليل",
  "navMore": "المزيد",
  "languageShortAr": "AR",
  "languageShortEn": "EN",
  "languageToggleTooltip": "تبديل اللغة (عربي / إنجليزي)",
  "themeModeToggleTooltip": "تبديل الوضع الفاتح / الداكن",
  "designLabBannerTitle": "مختبر التصميم (Design Lab)",
  "designLabBannerSubtitle": "اختر من 8 اتجاهات بصرية على شاشة اليوم باللغتين والوضعين الفاتح والداكن",
  "designLabSelectDirection": "الاتجاه التصميمي",
  "designLabLightMode": "فاتح",
  "designLabDarkMode": "داكن",
  "designLabFontLabel": "الخط",
  "designLabDensityLabel": "الكثافة",
  "designLabRadiusLabel": "الزوايا",
  "designLabStyleLabel": "الطابع",
  "designLabPreviewOnlyNotice": "معاينة المرحلة 1 — بيانات تجريبية لاختيار التصميم",
  "designLabOpenSettings": "الإعدادات والأساس",
  "designLabHidePanel": "طي شريط المختبر",
  "designLabShowPanel": "عرض شريط المختبر",

  "dir1Name": "١. السكينة الورقية",
  "dir1Tagline": "دافئ · هادئ · ورق ومِداد",
  "dir2Name": "٢. واحة التركيز",
  "dir2Tagline": "أخضر زمردي · متزن · مريح للعين",
  "dir3Name": "٣. الأفق الحاد",
  "dir3Tagline": "هندسي · أزرق صافي · عالي الوضوح",
  "dir4Name": "٤. الليل الحِبري",
  "dir4Tagline": "تباين عميق · لمسات كهرمانية · مركّز",
  "dir5Name": "٥. النبض الرياضي",
  "dir5Tagline": "حيوي · مؤشرات جريئة · طاقة إنجاز",
  "dir6Name": "٦. الطين والحجر",
  "dir6Tagline": "ترابي ناعم · بطاقات مستديرة · عضوي",
  "dir7Name": "٧. الدفتر المدمج",
  "dir7Tagline": "كثافة عالية · سطور واضحة · عملي للديسكتوب",
  "dir8Name": "٨. الزمرد والذهب",
  "dir8Tagline": "كلاسيكي حديث · تدرج هادئ · وقور",

  "todayHeaderDateSample": "الجمعة، ١١ ديسمبر ٢٠٢٦",
  "todayHeaderHijriSample": "١ رجب ١٤٤٨ هـ",
  "todayStreakLabel": "{count} يوم متواصل",
  "@todayStreakLabel": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "todayProgressRingLabel": "نسبة الإنجاز",
  "todayTasksSummary": "{done} من {total} مهام",
  "@todayTasksSummary": {
    "placeholders": {
      "done": { "type": "int" },
      "total": { "type": "int" }
    }
  },
  "todayQuickScoresTitle": "مؤشرات اليوم",
  "todayProductivityLabel": "الإنتاجية",
  "todayAntiWasteLabel": "حفظ الوقت",
  "todayHighlightLabel": "أحسن حاجة النهارده",
  "todayHighlightSample": "أنهيت تلخيص فصل الخوارزميات دون فتح تليجرام أثناء الجلسة.",
  "todayTasksSectionTitle": "مهام اليوم",
  "todayAddTaskButton": "مهمة جديدة",
  "todayWastedTimeButton": "ضيّعت وقت",
  "todayCloseDayButton": "إغلاق اليوم",
  "todayStartPomodoro": "ابدأ بومودورو",
  "todayRecurringBadge": "متكررة",
  "todayCarriedOverBadge": "مرحّلة من أمس",
  "todaySubtasksProgress": "{done}/{total} فرعية",
  "@todaySubtasksProgress": {
    "placeholders": {
      "done": { "type": "int" },
      "total": { "type": "int" }
    }
  },

  "sampleTask1Title": "أذكار الصباح وورد القرآن",
  "sampleTask2Title": "مذاكرة مادة الشبكات — الفصل الرابع",
  "sampleTask2Sub1": "قراءة الملخص وحل أسئلة الفهم",
  "sampleTask2Sub2": "تطبيق عملي على بروتوكول TCP",
  "sampleTask2Sub3": "مراجعة البطاقات السريعة",
  "sampleTask3Title": "مراجعة مسألة برمجية من أمس",
  "sampleTask4Title": "ترتيب خطة الغد قبل النوم",

  "todayNotesTitle": "ملاحظات اليوم المرقّمة",
  "todayInsertTimeButton": "إدراج الوقت",
  "todayAutoSavedLabel": "محفوظ تلقائياً",
  "todayNotesHint": "اكتب ملاحظاتك هنا... يتم الترقيم تلقائياً مع كل سطر جديد (مثال: 1. ...)",
  "sampleNotesContent": "1. [09:10 AM] بدأت جلسة المذاكرة الأولى بصفاء ذهن.\n2. [11:25 AM] لاحظت تشتتاً سريعاً نحو #تليجرام وتم تداركه بعد 10 دقائق.\n3. [04:15 PM] إغلاق إشعارات الهاتف ضاعف التركيز.",

  "todayTimeWasteSummary": "الوقت المهدر اليوم: {minutes} دقيقة",
  "@todayTimeWasteSummary": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "todayTimeWasteSampleReason": "تليجرام · 15 د",

  "todayOffDayBadge": "يوم إجازة",
  "todayMarkOffDay": "تحويل ليوم إجازة",
  "todayResumeNormalDay": "العودة ليوم عادي",
  "todayOffDayBanner": "اليوم مسجّل كإجازة — لا يكسر الأيام المتواصلة ويُستثنى من النسب.",
  "todayEmptyTasksTitle": "ما عندك مهام اليوم بعد",
  "todayEmptyTasksSubtitle": "أضف أول مهمة ليومك أو أنشئ مهام متكررة تظهر تلقائياً.",
  "todayCarryoverBannerTitle": "لديك {count} مهام غير منجزة من يوم {date}",
  "@todayCarryoverBannerTitle": {
    "placeholders": {
      "count": { "type": "int" },
      "date": { "type": "String" }
    }
  },
  "todayCarryoverButton": "ترحيل لليوم",
  "todayCarryoverDone": "تم ترحيل {count} مهام إلى {date}",
  "@todayCarryoverDone": {
    "placeholders": {
      "count": { "type": "int" },
      "date": { "type": "String" }
    }
  },
  "todayCarryoverSingleAction": "ترحيل للغد",
  "todayCarryoverSingleDone": "تم ترحيل المهمة إلى الغد",
  "todayCarryoverAlreadyExists": "المهمة مرحّلة بالفعل لهذا اليوم",
  "todayDeleteTaskTooltip": "حذف المهمة",
  "todayAddSubtaskTooltip": "إضافة مهمة فرعية",
  "todayTaskDeleted": "تم حذف المهمة",
  "todayAddTaskDialogTitle": "مهمة جديدة لليوم",
  "todayAddSubtaskDialogTitle": "مهمة فرعية جديدة",
  "todayTaskTitleHint": "مثال: مراجعة الفصل الخامس...",
  "saveAction": "حفظ",
  "cancelAction": "إلغاء",
  "addAction": "إضافة",

  "todayQuickCaptureButton": "كتابة سريعة",
  "todayQuickCaptureTitle": "التقاط ملاحظة سريعة",
  "todayQuickCaptureHint": "تُضاف فوراً كسطر مرقّم في نهاية ملاحظات اليوم...",
  "todayQuickCaptureSaved": "تمت إضافة السطر إلى ملاحظات اليوم",
  "todayNotesSavingLabel": "جارٍ الحفظ...",
  "todayNotesTagsTitle": "الوسوم المستخرجة:",
  "todayNotRatedYet": "غير مقيّم",

  "todayWastedTimeSheetTitle": "تسجيل تضييع وقت",
  "todayWastedTimeReasonLabel": "السبب",
  "todayWastedTimeMinutesLabel": "المدة (بالدقائق)",
  "todayWastedTimeNoteHint": "ملاحظة سريعة (اختياري)",
  "todayWastedTimeSaved": "تم تسجيل {minutes} دقيقة — تدارك ما تبقى من يومك",
  "@todayWastedTimeSaved": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "todayWastedTimeLogListTitle": "سجل التشتت اليوم",
  "todayWastedTimeDeleted": "تم حذف السجل",
  "wasteReasonTelegram": "تليجرام",
  "wasteReasonWhatsapp": "واتساب",
  "wasteReasonYoutube": "يوتيوب",
  "wasteReasonSocial": "تصفح عشوائي",
  "wasteReasonDaydreaming": "سرحان",
  "wasteReasonOther": "أخرى",

  "closeDayTitle": "إغلاق اليوم والمحاسبة",
  "closeDayProductivityPrompt": "درجة الإنتاجية (0 – 10)",
  "closeDayAntiWastePrompt": "عدم تضييع الوقت (0 – 10)",
  "closeDayHighlightHint": "أحسن حاجة النهارده (اختياري)...",
  "closeDayOffDaySwitch": "احتساب اليوم كإجازة / مرض (Off Day)",
  "closeDayCarryoverTomorrowSwitch": "ترحيل المهام غير المنجزة إلى الغد تلقائياً",
  "closeDaySaveButton": "حفظ وإغلاق اليوم",
  "closeDaySavedSnackbar": "تم حفظ تقييم اليوم بنجاح",

  "absenceDialogTitle": "أهلاً بعودتك",
  "absenceDialogBody": "غبت {days} أيام. تحسبهم إجازة (Off Days) أم تقصير؟",
  "@absenceDialogBody": {
    "placeholders": {
      "days": { "type": "int" }
    }
  },
  "absenceMarkOffButton": "احتسابها إجازة (Off Days)",
  "absenceMarkMissedButton": "احتسابها تقصير",
  "absenceResolvedOff": "تم تسجيل الأيام الفائتة كإجازة",
  "absenceResolvedMissed": "تم تسجيل الأيام الفائتة وتوليد مهامها المتكررة",

  "recurringTitle": "المهام المتكررة",
  "recurringEmptyTitle": "لا توجد مهام متكررة بعد",
  "recurringEmptySubtitle": "أضف مهامك اليومية الثابتة (ورد، أذكار، مراجعة) لتظهر تلقائياً في أيامها المحددة.",
  "recurringAddButton": "مهمة متكررة جديدة",
  "recurringDialogTitle": "إنشاء مهمة متكررة",
  "recurringTitleHint": "عنوان المهمة المتكررة",
  "recurringDaysLabel": "أيام التكرار",
  "recurringSubtasksLabel": "مهام فرعية (مستوى واحد - اختياري)",
  "recurringAddSubtaskHint": "اكتب خطوة فرعية...",
  "recurringAddSubtaskButton": "إضافة خطوة",
  "recurringDeleted": "تم حذف المهمة المتكررة",
  "recurringEveryDayLabel": "يومياً",

  "weekdayShortMon": "إث",
  "weekdayShortTue": "ثل",
  "weekdayShortWed": "أر",
  "weekdayShortThu": "خم",
  "weekdayShortFri": "جم",
  "weekdayShortSat": "سب",
  "weekdayShortSun": "أح",

  "settingsTitle": "الإعدادات",
  "settingsLanguageSection": "اللغة والاتجاه",
  "settingsLanguageArabic": "العربية (RTL)",
  "settingsLanguageEnglish": "English (LTR)",
  "settingsAppearanceSection": "المظهر والثيم",
  "settingsDesignThemeSection": "السمة البصرية (8 اتجاهات)",
  "settingsDayDefaultsSection": "إعدادات اليوم والمحاسبة",
  "settingsDayCutoffLabel": "ساعة بداية اليوم الجديد",
  "settingsDayCutoffHelper": "السجلات المنشأة قبل الساعة {hour}:00 تُحسب لليوم السابق (تطبّق على السجلات الجديدة فقط).",
  "@settingsDayCutoffHelper": {
    "placeholders": {
      "hour": { "type": "int" }
    }
  },
  "settingsRecurringManageButton": "إدارة المهام المتكررة",
  "settingsThemeSystem": "حسب النظام",
  "settingsThemeLight": "الوضع الفاتح",
  "settingsThemeDark": "الوضع الداكن",
  "settingsFoundationSection": "حالة الأساس التقني",
  "settingsDriftStatusTitle": "قاعدة البيانات المحلية (Drift / SQLite)",
  "settingsDriftStatusReady": "جاهزة ومتصلة محلياً — {count} جداول (التوقيتات UTC)",
  "@settingsDriftStatusReady": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "settingsSupabaseStatusTitle": "مزامنة Supabase و RLS",
  "settingsSupabaseStatusPending": "ملف الهجرة (SQL + RLS + Indexes) جاهز في المستودع بانتظار ربط المشروع",
  "settingsAuthTitle": "الحساب والمصادقة (Email + Password)",
  "settingsAuthSubtitle": "تُفعّل في المرحلة 3 بعد ربط Supabase — القراءة والكتابة تعمل محلياً من Drift",
  "placeholderSectionTitle": "قيد البناء في المراحل القادمة",
  "placeholderChallengesBody": "ستُبنى شاشة التحديات (Heatmap + Streak) في المرحلة 4.",
  "placeholderAnalyticsBody": "ستُبنى شاشة التحليل التراكمي (يومي/أسبوعي/شهري) في المرحلة 4.",
  "snackbarLanguageChanged": "تم تغيير اللغة فوراً",
  "snackbarTaskToggled": "تم تحديث حالة المهمة",
  "snackbarDesignPreviewAction": "تم الحفظ محلياً",
  "undoAction": "تراجع",
  "pomodoroPhase2Notice": "مؤقت Pomodoro يُفعّل في المرحلة القادمة (Phase 2 / الخطوة 5)",

  "authSignInTitle": "تسجيل الدخول للمزامنة",
  "authSignUpTitle": "إنشاء حساب جديد",
  "authEmailLabel": "البريد الإلكتروني",
  "authPasswordLabel": "كلمة المرور",
  "authSignInButton": "دخول",
  "authSignUpButton": "إنشاء حساب",
  "authSwitchToSignUp": "ليس لديك حساب؟ أنشئ حساباً",
  "authSwitchToSignIn": "لديك حساب بالفعل؟ سجّل الدخول",
  "authSignOutButton": "تسجيل الخروج",
  "authSignedInAs": "متصل بالحساب: {email}",
  "@authSignedInAs": {
    "placeholders": {
      "email": { "type": "String" }
    }
  },
  "authOfflineGuestMode": "وضع محلي بدون حساب — بياناتك محفوظة على جهازك",
  "authSignInToSyncButton": "تسجيل الدخول / إنشاء حساب",
  "authCheckEmailConfirmation": "تم إنشاء الحساب — تأكد من بريدك الإلكتروني إذا كان التأكيد مفعلاً، أو سجّل الدخول.",

  "syncSectionTitle": "المزامنة السحابية (Supabase)",
  "syncNowButton": "مزامنة الآن",
  "syncingLabel": "جارٍ المزامنة...",
  "syncPendingCount": "تعديلات بانتظار الرفع: {count}",
  "@syncPendingCount": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "syncLastSyncedLabel": "آخر مزامنة: {time}",
  "@syncLastSyncedLabel": {
    "placeholders": {
      "time": { "type": "String" }
    }
  },
  "syncNeverSyncedLabel": "لم تتم المزامنة بعد",
  "syncSuccessSnackbar": "تمت المزامنة بنجاح",
  "syncErrorPrefix": "تعذرت المزامنة: {error}",
  "@syncErrorPrefix": {
    "placeholders": {
      "error": { "type": "String" }
    }
  },
  "settingsWeekStartLabel": "بداية الأسبوع",
  "weekdayFullMon": "الإثنين",
  "weekdayFullTue": "الثلاثاء",
  "weekdayFullWed": "الأربعاء",
  "weekdayFullThu": "الخميس",
  "weekdayFullFri": "الجمعة",
  "weekdayFullSat": "السبت",
  "weekdayFullSun": "الأحد",

  "onboardingStep1Title": "أهلاً بك في محاسبة النفس",
  "onboardingStep1Subtitle": "حاسبوا أنفسكم قبل أن تحاسبوا — أداة يومية هادئة للمهام والملاحظات والمحاسبة.",
  "onboardingContinueOffline": "المتابعة محلياً بدون حساب حالياً",
  "onboardingStep2Title": "ضبط إيقاع يومك وأسبوعك",
  "onboardingStep2Subtitle": "اختر بداية الأسبوع وساعة بداية اليوم الجديد (يمكنك تعديلها لاحقاً من الإعدادات).",
  "onboardingStep3Title": "ابدأ بأول عادة وتحدٍّ (اختياري)",
  "onboardingStep3Subtitle": "أضف مهمة متكررة يومية أو تحدياً لتظهر مباشرة في يومك.",
  "onboardingFirstRecurringHint": "مهمة متكررة يومية (اختياري، مثل: أذكار الصباح)",
  "onboardingFirstChallengeHint": "أول تحدٍّ 30 يوماً (اختياري، مثل: بلا سوشيال أثناء المذاكرة)",
  "onboardingNextButton": "التالي",
  "onboardingBackButton": "السابق",
  "onboardingFinishButton": "ابدأ الآن",

  "challengesEmptyTitle": "لا توجد تحديات بعد",
  "challengesEmptySubtitle": "أنشئ تحدياً بمدة محددة وتابع التزامك يومياً من 0 إلى 10 مع خريطة الألوان والأيام المتواصلة.",
  "challengesAddButton": "تحدٍّ جديد",
  "challengesDialogTitle": "إنشاء تحدٍّ جديد",
  "challengesTitleHint": "مثال: الالتزام بـ 4 ساعات تركيز يومياً",
  "challengesDurationDaysLabel": "مدة التحدي (أيام)",
  "challengesThresholdLabel": "حد احتساب الأيام المتواصلة (0 – 10)",
  "challengesAverageLabel": "المتوسط: {avg}",
  "@challengesAverageLabel": {
    "placeholders": {
      "avg": { "type": "String" }
    }
  },
  "challengesExtendButton": "تمديد (+7 أيام)",
  "challengesExtendedSnackbar": "تم تمديد التحدي 7 أيام إضافية",
  "challengesRateTodayTitle": "تقييم اليوم ({date})",
  "@challengesRateTodayTitle": {
    "placeholders": {
      "date": { "type": "String" }
    }
  },
  "challengesLowScoreReasonHint": "ما السبب وراء انخفاض التقييم اليوم؟ (اختياري)",
  "challengesSaveRatingButton": "حفظ التقييم",
  "challengesRatingSaved": "تم حفظ تقييم التحدي",
  "challengesHeatmapTitle": "خريطة الالتزام اليومي",
  "challengesChartTitle": "تغيّر الدرجة عبر الأيام",
  "challengesDeleted": "تم حذف التحدي",
  "challengesActiveStatus": "نشط",
  "challengesPausedStatus": "متوقف",

  "analyticsPeriodToday": "اليوم",
  "analyticsPeriodWeek": "الأسبوع",
  "analyticsPeriodMonth": "الشهر",
  "analyticsPeriodCustom": "فترة مخصصة",
  "analyticsCumulativeCompletion": "الإنجاز التراكمي",
  "analyticsAvgProductivity": "متوسط الإنتاجية",
  "analyticsAvgAntiWaste": "متوسط حفظ الوقت",
  "analyticsOffDaysExcluded": "أيام الإجازة المستثناة: {count}",
  "@analyticsOffDaysExcluded": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "analyticsDailyChartTitle": "تقدم الأيام في الفترة",
  "analyticsWasteSectionTitle": "تحليل لصوص الوقت",
  "analyticsPeakHourTitle": "أخطر ساعة في يومك",
  "analyticsPeakHourValue": "الساعة {hourLabel} ({minutes} د)",
  "@analyticsPeakHourValue": {
    "placeholders": {
      "hourLabel": { "type": "String" },
      "minutes": { "type": "int" }
    }
  },
  "analyticsNoWasteData": "لا توجد دقائق مهدرة مسجلة في هذه الفترة — أحسنت!",
  "analyticsYearlyHeatmapTitle": "خريطة الإنتاجية (آخر 26 أسبوعاً)",
  "analyticsSelectRangeTooltip": "اختيار نطاق تواريخ",

  "navHub": "البوابة",
  "navSearchTooltip": "بحث",
  "navSettingsTooltip": "الإعدادات",

  "todayStatRemaining": "متبقٍ",
  "todayStatCompleted": "منجز",
  "todayStatFocusTime": "وقت التركيز",
  "todayStatWasteTime": "وقت التضييع",
  "todayNetFocusLabel": "صافي التركيز: {percent}%",
  "@todayNetFocusLabel": {
    "placeholders": {
      "percent": { "type": "int" }
    }
  },
  "todayQuickAddHint": "أضف مهمة لليوم...",
  "todayTasksCountAndEstimate": "المهام ({count}) · {minutes} د مقدّرة",
  "@todayTasksCountAndEstimate": {
    "placeholders": {
      "count": { "type": "int" },
      "minutes": { "type": "int" }
    }
  },
  "todayOverdueSectionTitle": "مهام متأخرة ({count})",
  "@todayOverdueSectionTitle": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "todayHideCompleted": "إخفاء المنجزة ({count})",
  "@todayHideCompleted": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "todayShowCompleted": "عرض المنجزة ({count})",
  "@todayShowCompleted": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "todayFrozenBanner": "هذا اليوم مجمّد — لا يمكن تعديل مهامه أو تواريخها.",
  "todayReopenDayButton": "إعادة فتح اليوم",
  "todayReopenWarningTitle": "إعادة فتح يوم مجمّد",
  "todayReopenWarningBody": "تم إغلاق هذا اليوم سابقاً. إعادة فتحه خلال 48 ساعة ستسمح بتعديل المهام وإعادة حساب إحصائياته فوراً.",
  "todayReopenSuccess": "تمت إعادة فتح اليوم وتحديث الإحصائيات",
  "todayFrozenErrorSnackbar": "اليوم مجمّد — استخدم الترحيل لليوم لإنجاز المهام المتأخرة",
  "todayEditTaskTitle": "تعديل المهمة",
  "todayEstimatedMinutesLabel": "التقدير (د)",
  "todayCustomPomodoroLabel": "بومودورو (د)",
  "todayPriorityLabel": "الأولوية (للترتيب البصري فقط)",
  "todayPriorityNone": "عادية",
  "todayPriorityLow": "منخفضة",
  "todayPriorityMedium": "متوسطة",
  "todayPriorityHigh": "عالية",
  "todayTaskNoteHint": "ملاحظة على المهمة (حتى 2000 حرف)...",
  "todayProjectLabel": "المشروع / المادة",
  "todayNoProject": "بدون مشروع",
  "todayCarrySingleToToday": "ترحيل لليوم",

  "hubTitle": "البوابة",
  "hubSmartListsTitle": "القوائم الذكية",
  "hubSmartToday": "اليوم",
  "hubSmartUpcoming": "القادمة",
  "hubSmartInbox": "صندوق الوارد",
  "hubSmartCompleted": "المكتملة",
  "hubRecurringTitle": "المهام المتكررة",
  "hubProjectsTitle": "المشاريع ومواد المذاكرة",
  "hubAddProjectButton": "مشروع جديد",
  "hubShowArchivedProjects": "عرض المؤرشفة",
  "hubProjectsEmpty": "لا توجد مشاريع بعد — أضف مواد المذاكرة لتتبع ساعاتها.",
  "hubProjectArchiveAction": "أرشفة",
  "hubProjectUnarchiveAction": "إلغاء الأرشفة",
  "hubProjectArchivedBadge": "مؤرشف",
  "hubProjectStats": "{incomplete} متبقية · {estMin} د مقدّرة · {focusMin} د تركيز",
  "@hubProjectStats": {
    "placeholders": {
      "incomplete": { "type": "int" },
      "estMin": { "type": "int" },
      "focusMin": { "type": "int" }
    }
  },
  "hubProjectNameHint": "اسم المشروع أو المادة (مثل: الفارماكولوجي)",
  "hubProjectColorLabel": "اللون",
  "hubProjectIconLabel": "الأيقونة",

  "inboxTitle": "صندوق الوارد (Inbox)",
  "inboxAddHint": "+ أضف فكرة أو مهمة غير مؤرخة...",
  "inboxEmptyTitle": "صندوق الوارد فارغ",
  "inboxEmptySubtitle": "أضف المهام غير المؤرخة هنا ثم جدولها إلى أي يوم عندما يحين وقتها.",
  "inboxScheduleToDayAction": "جدولة إلى يوم",
  "inboxScheduleTodayAction": "جدولة لليوم",
  "inboxScheduledSnackbar": "تمت جدولة المهمة إلى {date} وأرشفتها من الـ Inbox",
  "@inboxScheduledSnackbar": {
    "placeholders": {
      "date": { "type": "String" }
    }
  },
  "upcomingEmpty": "لا توجد مهام قادمة مجدولة.",
  "completedEmpty": "لا توجد مهام مكتملة بعد.",

  "timerScreenTitle": "مؤقت التركيز",
  "timerSelectTaskPrompt": "اختر مهمة...",
  "timerStartFocus": "ابدأ التركيز",
  "timerPause": "إيقاف مؤقت",
  "timerResume": "استئناف",
  "timerFinishSave": "إنهاء وحفظ",
  "timerDiscard": "إلغاء الجلسة",
  "timerModeLabel": "الوضع",
  "timerModeCountdown": "عدّ تنازلي",
  "timerModeStopwatch": "ساعة إيقاف",
  "timerPresetsLabel": "القوالب الجاهزة",
  "timerCustomDurationLabel": "مدة مخصصة ({minutes} دقيقة)",
  "@timerCustomDurationLabel": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "timerManualSessionButton": "إضافة جلسة يدوية",
  "timerManualSessionTitle": "إضافة جلسة تركيز يدوياً",
  "timerManualDurationMinutes": "المدة (بالدقائق)",
  "timerManualDateLabel": "التاريخ",
  "timerManualSaved": "تم حفظ الجلسة اليدوية ({minutes} دقيقة)",
  "@timerManualSaved": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "timerSwitchTaskTitle": "اختيار / تبديل المهمة",
  "timerSwitchTaskNotice": "تبديل المهمة الآن سيحفظ الجزء المنقضي ويبدأ جلسة متتالية للمهمة الجديدة.",
  "timerFinishedTitle": "أحسنت! اكتملت جلسة التركيز",
  "timerStartAnother": "ابدأ جلسة جديدة",
  "timerCloseButton": "إغلاق",
  "timerMinimizeTooltip": "تصغير المؤقت",
  "timerPartialSaveTitle": "حفظ الجلسة الجزئية",
  "timerPartialSaveBody": "تم احتساب {minutes} دقيقة تركيز (لا تُحسب كبومودورو مكتمل). هل توقفك كان بسبب مقاطعة؟",
  "@timerPartialSaveBody": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "timerInterruptionReasonLabel": "سبب المقاطعة (اختياري — يسجل في لصوص الوقت)",
  "timerInterruptionSkip": "حفظ بدون تسجيل تضييع",
  "timerInterruptionSaveWithWaste": "حفظ + تسجيل التضييع",
  "timerRecoveryBanner": "جلسة لم تكتمل ({minutes} دقيقة) — ماذا تريد أن تفعل؟",
  "@timerRecoveryBanner": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "timerRecoverySave": "احفظها بـ {minutes} د",
  "@timerRecoverySave": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "timerRecoveryDiscard": "ألغِها",

  "analyticsFocusSummaryTitle": "ملخص التركيز والمشاريع",
  "analyticsTotalFocusHours": "إجمالي التركيز",
  "analyticsCompletedPomodoros": "{count} بومودورو مكتمل",
  "@analyticsCompletedPomodoros": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "analyticsNetFocusRatio": "صافي التركيز",
  "analyticsProjectDonutTitle": "توزيع وقت المشاريع",
  "analyticsNoFocusData": "لا توجد جلسات تركيز مسجلة في هذه الفترة.",
  "analyticsUnassignedProject": "عام / بدون مشروع",
  "analyticsMinutesUnit": "{minutes} د",
  "@analyticsMinutesUnit": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },

  "syncSchemaOutdatedError": "يرجى تحديث التطبيق — إصدار المخطط على الخادم أحدث من هذا التطبيق.",
  "settingsBackupSectionTitle": "النسخ الاحتياطي والتشخيص",
  "settingsCreateBackupButton": "نسخة احتياطية محلية (JSON + SQLite)",
  "settingsBackupCreated": "تم حفظ النسخة الاحتياطية في: {path}",
  "@settingsBackupCreated": {
    "placeholders": {
      "path": { "type": "String" }
    }
  },
  "settingsDiagnosticsTitle": "تشخيص المزامنة والقاعدة (Diagnostics)",
  "settingsDiagnosticsDbSize": "حجم قاعدة Drift: {size}",
  "@settingsDiagnosticsDbSize": {
    "placeholders": {
      "size": { "type": "String" }
    }
  },
  "settingsDiagnosticsStaleWarning": "تنبيه: مرّت 5 أيام أو أكثر بدون مزامنة!",

  "searchTitle": "بحث في المهام والملاحظات",
  "searchHint": "ابحث في العناوين، الملاحظات، أو #الوسوم...",
  "searchEmptyPrompt": "اكتب كلمة للبحث في مهامك وملاحظاتك وصندوق الوارد.",
  "searchNoResults": "لا توجد نتائج مطابقة.",

  "compactModeTimerTab": "المؤقت",
  "compactModeTasksTab": "المهام",

  "timerSessionSavedSnackbar": "تم حفظ جلسة التركيز",
  "timerDiscardConfirmTitle": "إلغاء جلسة التركيز؟",
  "timerDiscardConfirmBody": "سيتم حذف الوقت المنقضي لهذه الجلسة دون حفظه.",
  "timerManualPickTimeButton": "تغيير وقت البداية",
  "timerMinutesInputLabel": "الدقائق",

  "todayRescheduleLabel": "إعادة جدولة",
  "todayRescheduleToday": "اليوم",
  "todayRescheduleTomorrow": "غداً",
  "todayRescheduleNextWeek": "بعد 7 أيام",
  "todayReschedulePickDate": "اختيار تاريخ",

  "analyticsPeriodWasteSummary": "الوقت المهدر في الفترة: {minutes} دقيقة",
  "@analyticsPeriodWasteSummary": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "analyticsHoursMinutesUnit": "{hours} س {minutes} د",
  "@analyticsHoursMinutesUnit": {
    "placeholders": {
      "hours": { "type": "int" },
      "minutes": { "type": "int" }
    }
  },
  "analyticsLegendCompleted": "الإنجاز",
  "analyticsLegendOffDay": "يوم إجازة",
  "analyticsHeatmapLegendLow": "أقل",
  "analyticsHeatmapLegendHigh": "أكثر",

  "settingsPomodoroSectionTitle": "إعدادات المؤقت (Pomodoro)",
  "settingsPomodoroFocusMin": "مدة التركيز الافتراضية (دقائق)",
  "settingsShortBreakMin": "الاستراحة القصيرة (دقائق)",
  "settingsLongBreakMin": "الاستراحة الطويلة (دقائق)",
  "settingsAutoStartBreak": "بدء الاستراحة تلقائياً",
  "settingsAutoStartPomodoro": "بدء جلسة التركيز تلقائياً",
  "settingsDisableBreaks": "تعطيل الاستراحات",

  "todayMoveOldOverdueButton": "نقل الأقدم من 7 أيام للوارد",
  "todayMoveOldOverdueDone": "تم نقل {count} مهام متأخرة قديمة إلى صندوق الوارد",
  "@todayMoveOldOverdueDone": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "syncBannerSyncNow": "مزامنة الآن",
  "syncTooltipSynced": "تمت المزامنة السحابية",
  "syncTooltipPending": "{count} تغييرات بانتظار المزامنة",
  "@syncTooltipPending": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "syncTooltipSyncing": "جاري المزامنة...",
  "syncTooltipError": "تعذرت المزامنة — اضغط للمحاولة",

  "hubEventsTitle": "الأحداث والمواعيد",
  "hubEventsSubtitle": "المحاضرات والاختبارات والمواعيد الثابتة (لا تدخل في نسبة المهام)",
  "eventsScreenTitle": "الأحداث والمواعيد",
  "eventsAddButton": "حدث جديد",
  "eventsEditTitle": "تعديل الحدث",
  "eventsTitleHint": "العنوان (مثل: محاضرة تشريح)",
  "eventsStartDateLabel": "تاريخ البداية",
  "eventsEndDateLabel": "تاريخ النهاية (اختياري)",
  "eventsNoEndDate": "يوم واحد / مفتوح",
  "eventsStartTimeLabel": "من",
  "eventsEndTimeLabel": "إلى",
  "eventsRepeatDaysLabel": "تكرار أسبوعياً في (اختياري)",
  "eventsNoteHint": "المكان أو ملاحظات (اختياري)",
  "eventsEmptyTitle": "لا توجد أحداث أو مواعيد مجدولة بعد",
  "eventsEmptySubtitle": "تظهر المواعيد الثابتة هنا وفي شريط اليوم دون التأثير على نسبة إنجاز مهامك.",
  "eventsDeleteConfirm": "حذف هذا الحدث؟",
  "todayEventsBarTitle": "مواعيد اليوم ({count})",
  "@todayEventsBarTitle": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },

  "settingsLongBreakInterval": "عدد الجلسات قبل الاستراحة الطويلة",
  "settingsEndingSoonAlert": "تنبيه قرب الانتهاء (دقائق قبل النهاية)",
  "timerPhaseShortBreak": "استراحة قصيرة",
  "timerPhaseLongBreak": "استراحة طويلة",
  "timerStartBreakButton": "ابدأ الاستراحة ({minutes} د)",
  "@timerStartBreakButton": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "timerSkipBreakButton": "تخطي الاستراحة",
  "timerExtendFiveMinButton": "+5 دقائق",
  "timerEndingSoonSnackbar": "أوشكت الجلسة على الانتهاء",

  "timerBackgroundTitle": "خلفية المؤقت",
  "timerBgNone": "افتراضي الثيم",
  "timerBgSereneDawn": "أفق الفجر",
  "timerBgEmeraldMist": "ضباب الغابة",
  "timerBgNightSky": "سماء الليل",
  "timerBgWarmSand": "رمال هادئة",
  "timerBgInkMinimal": "حِبر هادئ",
  "timerBgPickPhoto": "اختيار صورة من الجهاز",
  "timerBgLocalOnlyHint": "تُحفظ محلياً على هذا الجهاز فقط",

  "timerWhiteNoiseTitle": "الضوضاء البيضاء",
  "timerNoiseOff": "إيقاف",
  "timerNoiseRain": "مطر هادئ",
  "timerNoiseWind": "نسيم الغابة",
  "timerNoiseBrown": "طنين التركيز العميق",
  "timerNoiseCafe": "أجواء هادئة",
  "timerNoiseVolumeLabel": "مستوى الصوت",

  "analyticsGanttTitle": "المخطط الزمني الموحد (التركيز والتضييع)",
  "analyticsGanttEmpty": "سجّل جلسات تركيز أو تضييع وقت في هذه الفترة لعرض المخطط الزمني.",
  "analyticsGanttFocusLegend": "تركيز (مُجمّع)",
  "analyticsGanttWasteLegend": "وقت مهدر",
  "analyticsEstimationTitle": "دقة التقدير لكل مشروع",
  "analyticsEstimationEmpty": "أضف تقديراً زمنياً لمهام المشاريع ثم ركّز لقياس دقة التقدير.",
  "analyticsEstimationDetail": "المقدر {est} د · الفعلي {actual} د",
  "@analyticsEstimationDetail": {
    "placeholders": {
      "est": { "type": "int" },
      "actual": { "type": "int" }
    }
  },
  "challengesSuggestedScoreLabel": "اقتراح مبدئي حسب التزام اليوم: {score}/10",
  "@challengesSuggestedScoreLabel": {
    "placeholders": {
      "score": { "type": "int" }
    }
  },
  "challengesApplySuggestion": "اعتماد",
  "settingsExportCsvButton": "تصدير نسخة CSV أسبوعية",
  "settingsCsvExported": "تم حفظ ملف CSV والنسخة الاحتياطية في: {path}",
  "@settingsCsvExported": {
    "placeholders": {
      "path": { "type": "String" }
    }
  },
  "settingsAutoWeeklyBackupNote": "النسخ الاحتياطي الأسبوعي التلقائي مفعّل (JSON + CSV، يحتفظ بآخر 5 نسخ)",
  "migrationBackupFailedTitle": "يلزم نسخ احتياطي قبل التحديث",
  "migrationBackupFailedBody": "تعذّر حفظ نسخة احتياطية محلية قبل ترقية قاعدة البيانات. تم إيقاف فتح القاعدة مؤقتاً لحماية بياناتك.\n\nالتفاصيل: {error}",
  "@migrationBackupFailedBody": {
    "placeholders": {
      "error": { "type": "String" }
    }
  },
  "retryAction": "إعادة المحاولة",

  "navPlanning": "التخطيط",
  "navFocus": "التركيز",
  "navGoals": "الأهداف",
  "todayTopPrioritiesTitle": "أهم ١–٣ مهام",
  "todayTopPriorityPinTooltip": "تثبيت ضمن أهم ٣ مهام",
  "todayTopPriorityUnpinTooltip": "إزالة من أهم ٣ مهام",
  "todayTopPriorityMaxSnackbar": "يمكن تثبيت ٣ مهام كحد أقصى في الأهم اليوم",
  "planningScheduleTab": "الأسبوع والوارد",
  "planningSomedayTab": "لاحقاً",
  "planningRoutinesTab": "المتكررة والمواعيد",
  "planningUnplannedSection": "غير مخطط",
  "planningThisWeekHeader": "هذا الأسبوع",
  "planningThisWeekEmptyCompact": "لا توجد مهام مجدولة لهذا الأسبوع بعد",
  "planningInboxEmptyCompact": "صندوق الوارد فارغ",
  "planningSomedayEmpty": "قائمة لاحقاً فارغة — أضف أفكاراً مؤجلة من الإضافة السريعة",
  "goalsProjectsTab": "المشاريع",
  "goalsChallengesTab": "التحديات",
  "quickAddTypeTask": "مهمة",
  "quickAddTypeEvent": "موعد",
  "quickAddTitleHint": "ما الذي تريد إنجازه؟",
  "quickAddDestToday": "اليوم",
  "quickAddDestTomorrow": "غداً",
  "quickAddDestThisWeek": "هذا الأسبوع",
  "quickAddDestInbox": "الوارد",
  "quickAddDestSomeday": "لاحقاً",
  "quickAddDestPickDate": "تاريخ محدد",
  "quickAddSavedSnackbar": "تم الحفظ بنجاح",
  "quickMoveTooltip": "نقل سريع",
  "quickMovedSnackbar": "تم النقل إلى {dest}",
  "@quickMovedSnackbar": {
    "placeholders": {
      "dest": { "type": "String" }
    }
  },
  "analyticsFocusSummaryGroup": "ملخص التركيز والأداء",
  "analyticsEmptyOverview": "ابدأ بإغلاق يومك أو تسجيل جلسة تركيز لتظهر إحصائيات الفترة",
  "bucketThisWeekLabel": "هذا الأسبوع",
  "bucketSomedayLabel": "لاحقاً",
  "bucketInboxLabel": "الوارد",
  "projectAddSubtaskHint": "إضافة مهمة فرعية",

  "closureStepLabel": "الخطوة {step} من {total}",
  "@closureStepLabel": {
    "placeholders": {
      "step": { "type": "int" },
      "total": { "type": "int" }
    }
  },
  "closureStep1Title": "مراجعة المتبقي",
  "closureStep2Title": "التقييم والتحديات",
  "closureStep3Title": "جهّز بكرة",
  "closureStep4Title": "تأكيد وتجميد اليوم",
  "closureProcrastinationBadge": "تأجلت {count} مرات",
  "@closureProcrastinationBadge": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "closureActionSplit": "تقسيم",
  "closureActionSomeday": "لاحقاً",
  "closureActionDelete": "حذف",
  "closureSplitTitle": "قسّمها إلى مهام فرعية أصغر",
  "closureSplitHint": "اكتب مهمة فرعية في كل سطر...",
  "closurePrepareTomorrowEmpty": "لا توجد مهام مجدولة للغد بعد — أضف مهمة سريعة.",
  "closureChallengesEmpty": "لا توجد تحديات نشطة لتقييمها اليوم.",
  "closureFreezeSummary": "حصيلة اليوم: {done}/{total} منجزة. الإغلاق يجمّد السجل التاريخي لليوم.",
  "@closureFreezeSummary": {
    "placeholders": {
      "done": { "type": "int" },
      "total": { "type": "int" }
    }
  },
  "closureBackButton": "السابق",
  "closureNextButton": "التالي",
  "weeklyReviewBannerTitle": "مراجعة الأسبوع",
  "weeklyReviewBannerSubtitle": "راجع حصيلة أسبوعك وحدّد تعديل الأسبوع القادم",
  "weeklyReviewAdjustmentLabel": "ماذا ستغيّر الأسبوع القادم؟",
  "weeklyReviewLeftoversTitle": "متبقي من الأسبوع الماضي ({count})",
  "@weeklyReviewLeftoversTitle": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "weeklyReviewSavedSnackbar": "تم حفظ المراجعة الأسبوعية",

  "capacityBarLabel": "المخطط {scheduledMin}د / المتاح {availableMin}د",
  "@capacityBarLabel": {
    "placeholders": {
      "scheduledMin": { "type": "int" },
      "availableMin": { "type": "int" }
    }
  },
  "capacityOverbookedBadge": "مكتظ — خفف المهام",
  "capacityOffDayLabel": "يوم راحة — لا يوجد ضغط",
  "capacityUnestimatedBadge": "(+{count} بدون تقدير)",
  "@capacityUnestimatedBadge": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "settingsCapacitySectionTitle": "سعة التركيز اليومية",
  "settingsDailyFocusBudgetLabel": "سقف دقائق التركيز يومياً",
  "settingsEffectiveHoursLabel": "ساعات العمل الفعلية يومياً",
  "settingsDefaultTaskEstimateLabel": "التقدير الافتراضي للمهمة (د)",

  "planningViewLists": "قوائم",
  "planningViewGrid": "شبكة",
  "planningDayTasksHeader": "مهام اليوم ({count})",
  "@planningDayTasksHeader": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "planningGridTapHint": "اضغط على أي ساعة لإضافة موعد"
}

`

---

## lib/l10n/app_en.arb
- **Path:** lib/l10n/app_en.arb

`json
{
  "@@locale": "en",
  "appTitle": "Muhasabat Al-Nafs",
  "navToday": "Today",
  "navChallenges": "Challenges",
  "navAnalytics": "Analytics",
  "navMore": "More",
  "languageShortAr": "AR",
  "languageShortEn": "EN",
  "languageToggleTooltip": "Switch language (Arabic / English)",
  "themeModeToggleTooltip": "Toggle Light / Dark mode",
  "designLabBannerTitle": "Design Lab",
  "designLabBannerSubtitle": "Compare 8 visual directions on the Today screen in both languages and light/dark modes",
  "designLabSelectDirection": "Design Direction",
  "designLabLightMode": "Light",
  "designLabDarkMode": "Dark",
  "designLabFontLabel": "Font",
  "designLabDensityLabel": "Density",
  "designLabRadiusLabel": "Radius",
  "designLabStyleLabel": "Character",
  "designLabPreviewOnlyNotice": "Phase 1 Preview — sample data for choosing your design direction",
  "designLabOpenSettings": "Settings & Foundation",
  "designLabHidePanel": "Collapse Lab Bar",
  "designLabShowPanel": "Show Lab Bar",

  "dir1Name": "1. Paper Serenity",
  "dir1Tagline": "Warm · Calm · Ink & Parchment",
  "dir2Name": "2. Focus Oasis",
  "dir2Tagline": "Emerald Teal · Balanced · Easy on eyes",
  "dir3Name": "3. Crisp Horizon",
  "dir3Tagline": "Geometric · Clean Cobalt · High clarity",
  "dir4Name": "4. Inked Midnight",
  "dir4Tagline": "Deep contrast · Amber accents · Focused",
  "dir5Name": "5. Athletic Pulse",
  "dir5Tagline": "Energetic · Bold metrics · Momentum",
  "dir6Name": "6. Clay & Stone",
  "dir6Tagline": "Soft earth · Rounded cards · Organic",
  "dir7Name": "7. Compact Ledger",
  "dir7Tagline": "High density · Clean rules · Desktop-first",
  "dir8Name": "8. Emerald & Gold",
  "dir8Tagline": "Modern classic · Refined calm · Grounded",

  "todayHeaderDateSample": "Friday, Dec 11, 2026",
  "todayHeaderHijriSample": "1 Rajab 1448 AH",
  "todayStreakLabel": "{count} day streak",
  "@todayStreakLabel": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "todayProgressRingLabel": "Completion",
  "todayTasksSummary": "{done} of {total} tasks",
  "@todayTasksSummary": {
    "placeholders": {
      "done": { "type": "int" },
      "total": { "type": "int" }
    }
  },
  "todayQuickScoresTitle": "Daily Check-in",
  "todayProductivityLabel": "Productivity",
  "todayAntiWasteLabel": "Time Guard",
  "todayHighlightLabel": "Best thing today",
  "todayHighlightSample": "Finished the algorithms summary without opening Telegram during the session.",
  "todayTasksSectionTitle": "Today's Tasks",
  "todayAddTaskButton": "New Task",
  "todayWastedTimeButton": "Wasted Time",
  "todayCloseDayButton": "Close Day",
  "todayStartPomodoro": "Start Pomodoro",
  "todayRecurringBadge": "Recurring",
  "todayCarriedOverBadge": "Carried over",
  "todaySubtasksProgress": "{done}/{total} subtasks",
  "@todaySubtasksProgress": {
    "placeholders": {
      "done": { "type": "int" },
      "total": { "type": "int" }
    }
  },

  "sampleTask1Title": "Morning Adhkar & Quran Wird",
  "sampleTask2Title": "Study Computer Networks — Chapter 4",
  "sampleTask2Sub1": "Read summary and solve review questions",
  "sampleTask2Sub2": "Hands-on TCP flow exercise",
  "sampleTask2Sub3": "Review flash cards",
  "sampleTask3Title": "Review yesterday's coding problem",
  "sampleTask4Title": "Plan tomorrow before sleep",

  "todayNotesTitle": "Today's Numbered Notes",
  "todayInsertTimeButton": "Insert Time",
  "todayAutoSavedLabel": "Auto-saved",
  "todayNotesHint": "Write your notes here... auto-numbered on every new line (e.g. 1. ...)",
  "sampleNotesContent": "1. [09:10 AM] Started the first study block with a clear mind.\n2. [11:25 AM] Noticed a quick drift toward #telegram and recovered after 10 minutes.\n3. [04:15 PM] Muting phone notifications doubled my focus.",

  "todayTimeWasteSummary": "Time lost today: {minutes} min",
  "@todayTimeWasteSummary": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "todayTimeWasteSampleReason": "Telegram · 15m",

  "todayOffDayBadge": "Off Day",
  "todayMarkOffDay": "Mark as Off Day",
  "todayResumeNormalDay": "Switch to Normal Day",
  "todayOffDayBanner": "Today is marked as an Off Day — streak is preserved and excluded from stats.",
  "todayEmptyTasksTitle": "No tasks for today yet",
  "todayEmptyTasksSubtitle": "Add your first task or set up recurring tasks that appear automatically.",
  "todayCarryoverBannerTitle": "You have {count} unfinished tasks from {date}",
  "@todayCarryoverBannerTitle": {
    "placeholders": {
      "count": { "type": "int" },
      "date": { "type": "String" }
    }
  },
  "todayCarryoverButton": "Carry over",
  "todayCarryoverDone": "Carried over {count} tasks to {date}",
  "@todayCarryoverDone": {
    "placeholders": {
      "count": { "type": "int" },
      "date": { "type": "String" }
    }
  },
  "todayCarryoverSingleAction": "Carry to tomorrow",
  "todayCarryoverSingleDone": "Task carried over to tomorrow",
  "todayCarryoverAlreadyExists": "Task is already carried over to that day",
  "todayDeleteTaskTooltip": "Delete task",
  "todayAddSubtaskTooltip": "Add subtask",
  "todayTaskDeleted": "Task deleted",
  "todayAddTaskDialogTitle": "New Task for Today",
  "todayAddSubtaskDialogTitle": "New Subtask",
  "todayTaskTitleHint": "e.g. Review Chapter 5...",
  "saveAction": "Save",
  "cancelAction": "Cancel",
  "addAction": "Add",

  "todayQuickCaptureButton": "Quick Capture",
  "todayQuickCaptureTitle": "Quick Note Capture",
  "todayQuickCaptureHint": "Appended immediately as a numbered line to today's notes...",
  "todayQuickCaptureSaved": "Note line added to today's log",
  "todayNotesSavingLabel": "Saving...",
  "todayNotesTagsTitle": "Extracted tags:",
  "todayNotRatedYet": "Not rated",

  "todayWastedTimeSheetTitle": "Log Time Waste",
  "todayWastedTimeReasonLabel": "Reason",
  "todayWastedTimeMinutesLabel": "Duration (minutes)",
  "todayWastedTimeNoteHint": "Quick note (optional)",
  "todayWastedTimeSaved": "Logged {minutes} min — reclaim the rest of your day",
  "@todayWastedTimeSaved": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "todayWastedTimeLogListTitle": "Today's distractions",
  "todayWastedTimeDeleted": "Entry deleted",
  "wasteReasonTelegram": "Telegram",
  "wasteReasonWhatsapp": "WhatsApp",
  "wasteReasonYoutube": "YouTube",
  "wasteReasonSocial": "Random browsing",
  "wasteReasonDaydreaming": "Daydreaming",
  "wasteReasonOther": "Other",

  "closeDayTitle": "Close Day Check-in",
  "closeDayProductivityPrompt": "Productivity Score (0 – 10)",
  "closeDayAntiWastePrompt": "Anti-Waste Score (0 – 10)",
  "closeDayHighlightHint": "Best thing today (optional)...",
  "closeDayOffDaySwitch": "Mark today as Off Day / Sick day",
  "closeDayCarryoverTomorrowSwitch": "Carry unfinished tasks to tomorrow automatically",
  "closeDaySaveButton": "Save & Close Day",
  "closeDaySavedSnackbar": "Daily check-in saved",

  "absenceDialogTitle": "Welcome Back",
  "absenceDialogBody": "You were away for {days} days. Count them as Off Days or missed days?",
  "@absenceDialogBody": {
    "placeholders": {
      "days": { "type": "int" }
    }
  },
  "absenceMarkOffButton": "Count as Off Days",
  "absenceMarkMissedButton": "Count as Missed",
  "absenceResolvedOff": "Past days marked as Off Days",
  "absenceResolvedMissed": "Past days marked as normal and recurring tasks generated",

  "recurringTitle": "Recurring Tasks",
  "recurringEmptyTitle": "No recurring templates yet",
  "recurringEmptySubtitle": "Add daily habits (Adhkar, Quran, review) to appear automatically on chosen weekdays.",
  "recurringAddButton": "New Recurring Task",
  "recurringDialogTitle": "Create Recurring Task",
  "recurringTitleHint": "Recurring task title",
  "recurringDaysLabel": "Repeat on days",
  "recurringSubtasksLabel": "Subtasks (1 level - optional)",
  "recurringAddSubtaskHint": "Add a subtask step...",
  "recurringAddSubtaskButton": "Add Step",
  "recurringDeleted": "Recurring template deleted",
  "recurringEveryDayLabel": "Every day",

  "weekdayShortMon": "Mon",
  "weekdayShortTue": "Tue",
  "weekdayShortWed": "Wed",
  "weekdayShortThu": "Thu",
  "weekdayShortFri": "Fri",
  "weekdayShortSat": "Sat",
  "weekdayShortSun": "Sun",

  "settingsTitle": "Settings",
  "settingsLanguageSection": "Language & Direction",
  "settingsLanguageArabic": "العربية (RTL)",
  "settingsLanguageEnglish": "English (LTR)",
  "settingsAppearanceSection": "Appearance & Theme",
  "settingsDesignThemeSection": "Visual Theme (8 Directions)",
  "settingsDayDefaultsSection": "Day & Accountability Defaults",
  "settingsDayCutoffLabel": "Logical day cutoff hour",
  "settingsDayCutoffHelper": "Records created before {hour}:00 count toward the previous day (applies to new records only).",
  "@settingsDayCutoffHelper": {
    "placeholders": {
      "hour": { "type": "int" }
    }
  },
  "settingsRecurringManageButton": "Manage Recurring Tasks",
  "settingsThemeSystem": "System default",
  "settingsThemeLight": "Light mode",
  "settingsThemeDark": "Dark mode",
  "settingsFoundationSection": "Technical Foundation Status",
  "settingsDriftStatusTitle": "Local Database (Drift / SQLite)",
  "settingsDriftStatusReady": "Ready locally — {count} tables (UTC timestamps)",
  "@settingsDriftStatusReady": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "settingsSupabaseStatusTitle": "Supabase Sync & RLS",
  "settingsSupabaseStatusPending": "Migration SQL (RLS + Indexes) prepared in repo, awaiting project connection",
  "settingsAuthTitle": "Account & Auth (Email + Password)",
  "settingsAuthSubtitle": "Enabled in Stage 3 once Supabase is connected — reads/writes work locally via Drift",
  "placeholderSectionTitle": "Coming in Upcoming Phases",
  "placeholderChallengesBody": "Challenges (Heatmap + Streak) will be built in Stage 4.",
  "placeholderAnalyticsBody": "Cumulative Analytics (Daily/Weekly/Monthly) will be built in Stage 4.",
  "snackbarLanguageChanged": "Language updated immediately",
  "snackbarTaskToggled": "Task status updated",
  "snackbarDesignPreviewAction": "Saved locally",
  "undoAction": "Undo",
  "pomodoroPhase2Notice": "Pomodoro timer activates in the next focus stage",

  "authSignInTitle": "Sign In to Sync",
  "authSignUpTitle": "Create Account",
  "authEmailLabel": "Email",
  "authPasswordLabel": "Password",
  "authSignInButton": "Sign In",
  "authSignUpButton": "Sign Up",
  "authSwitchToSignUp": "No account yet? Create one",
  "authSwitchToSignIn": "Already have an account? Sign in",
  "authSignOutButton": "Sign Out",
  "authSignedInAs": "Signed in as: {email}",
  "@authSignedInAs": {
    "placeholders": {
      "email": { "type": "String" }
    }
  },
  "authOfflineGuestMode": "Local offline mode — your data is saved on this device",
  "authSignInToSyncButton": "Sign In / Create Account",
  "authCheckEmailConfirmation": "Account created — check your email if confirmation is required, or sign in.",

  "syncSectionTitle": "Cloud Sync (Supabase)",
  "syncNowButton": "Sync Now",
  "syncingLabel": "Syncing...",
  "syncPendingCount": "Pending local changes: {count}",
  "@syncPendingCount": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "syncLastSyncedLabel": "Last synced: {time}",
  "@syncLastSyncedLabel": {
    "placeholders": {
      "time": { "type": "String" }
    }
  },
  "syncNeverSyncedLabel": "Not synced yet",
  "syncSuccessSnackbar": "Sync completed",
  "syncErrorPrefix": "Sync failed: {error}",
  "@syncErrorPrefix": {
    "placeholders": {
      "error": { "type": "String" }
    }
  },
  "settingsWeekStartLabel": "Week starts on",
  "weekdayFullMon": "Monday",
  "weekdayFullTue": "Tuesday",
  "weekdayFullWed": "Wednesday",
  "weekdayFullThu": "Thursday",
  "weekdayFullFri": "Friday",
  "weekdayFullSat": "Saturday",
  "weekdayFullSun": "Sunday",

  "onboardingStep1Title": "Welcome to Muhasabat Al-Nafs",
  "onboardingStep1Subtitle": "Hold yourself gently accountable — a calm daily companion for tasks, notes, and reflection.",
  "onboardingContinueOffline": "Continue offline for now",
  "onboardingStep2Title": "Set Your Day & Week Rhythm",
  "onboardingStep2Subtitle": "Choose your week start day and logical day cutoff hour (changeable anytime in Settings).",
  "onboardingStep3Title": "Start With a Habit & Challenge (Optional)",
  "onboardingStep3Subtitle": "Add a recurring daily task or challenge to kick off your Today view.",
  "onboardingFirstRecurringHint": "Daily recurring task (optional, e.g. Morning Adhkar)",
  "onboardingFirstChallengeHint": "First 30-day challenge (optional, e.g. No social media while studying)",
  "onboardingNextButton": "Next",
  "onboardingBackButton": "Back",
  "onboardingFinishButton": "Get Started",

  "challengesEmptyTitle": "No challenges yet",
  "challengesEmptySubtitle": "Create a time-bound challenge, rate daily commitment 0–10, and track your heatmap & streak.",
  "challengesAddButton": "New Challenge",
  "challengesDialogTitle": "Create Challenge",
  "challengesTitleHint": "e.g. 4 hours of focused study daily",
  "challengesDurationDaysLabel": "Duration (days)",
  "challengesThresholdLabel": "Streak threshold (0 – 10)",
  "challengesAverageLabel": "Average: {avg}",
  "@challengesAverageLabel": {
    "placeholders": {
      "avg": { "type": "String" }
    }
  },
  "challengesExtendButton": "Extend (+7 days)",
  "challengesExtendedSnackbar": "Challenge extended by 7 days",
  "challengesRateTodayTitle": "Rate Today ({date})",
  "@challengesRateTodayTitle": {
    "placeholders": {
      "date": { "type": "String" }
    }
  },
  "challengesLowScoreReasonHint": "What caused a lower score today? (optional)",
  "challengesSaveRatingButton": "Save Rating",
  "challengesRatingSaved": "Challenge rating saved",
  "challengesHeatmapTitle": "Daily Commitment Heatmap",
  "challengesChartTitle": "Score Trend",
  "challengesDeleted": "Challenge deleted",
  "challengesActiveStatus": "Active",
  "challengesPausedStatus": "Paused",

  "analyticsPeriodToday": "Today",
  "analyticsPeriodWeek": "Week",
  "analyticsPeriodMonth": "Month",
  "analyticsPeriodCustom": "Custom",
  "analyticsCumulativeCompletion": "Cumulative Completion",
  "analyticsAvgProductivity": "Avg Productivity",
  "analyticsAvgAntiWaste": "Avg Time Guard",
  "analyticsOffDaysExcluded": "Excluded Off Days: {count}",
  "@analyticsOffDaysExcluded": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "analyticsDailyChartTitle": "Daily Completion in Period",
  "analyticsWasteSectionTitle": "Time Thieves Analysis",
  "analyticsPeakHourTitle": "Peak Distraction Hour",
  "analyticsPeakHourValue": "{hourLabel} ({minutes}m)",
  "@analyticsPeakHourValue": {
    "placeholders": {
      "hourLabel": { "type": "String" },
      "minutes": { "type": "int" }
    }
  },
  "analyticsNoWasteData": "No wasted time logged in this period — great focus!",
  "analyticsYearlyHeatmapTitle": "Productivity Heatmap (Last 26 Weeks)",
  "analyticsSelectRangeTooltip": "Pick date range",

  "navHub": "Hub",
  "navSearchTooltip": "Search",
  "navSettingsTooltip": "Settings",

  "todayStatRemaining": "Remaining",
  "todayStatCompleted": "Completed",
  "todayStatFocusTime": "Focus Time",
  "todayStatWasteTime": "Wasted",
  "todayNetFocusLabel": "Net Focus: {percent}%",
  "@todayNetFocusLabel": {
    "placeholders": {
      "percent": { "type": "int" }
    }
  },
  "todayQuickAddHint": "Add a task...",
  "todayTasksCountAndEstimate": "Tasks ({count}) · {minutes}m est",
  "@todayTasksCountAndEstimate": {
    "placeholders": {
      "count": { "type": "int" },
      "minutes": { "type": "int" }
    }
  },
  "todayOverdueSectionTitle": "Overdue ({count})",
  "@todayOverdueSectionTitle": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "todayHideCompleted": "Hide Completed ({count})",
  "@todayHideCompleted": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "todayShowCompleted": "Show Completed ({count})",
  "@todayShowCompleted": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "todayFrozenBanner": "This day is frozen — its tasks and dates cannot be edited.",
  "todayReopenDayButton": "Reopen Day",
  "todayReopenWarningTitle": "Reopen Frozen Day",
  "todayReopenWarningBody": "This day was closed earlier. Reopening within 48 hours lets you edit tasks and immediately recalculates daily stats.",
  "todayReopenSuccess": "Day reopened and stats recalculated",
  "todayFrozenErrorSnackbar": "Day is frozen — use Carry Over to Today to finish overdue tasks",
  "todayEditTaskTitle": "Edit Task",
  "todayEstimatedMinutesLabel": "Est. (min)",
  "todayCustomPomodoroLabel": "Pomodoro (min)",
  "todayPriorityLabel": "Priority (visual ordering only)",
  "todayPriorityNone": "None",
  "todayPriorityLow": "Low",
  "todayPriorityMedium": "Medium",
  "todayPriorityHigh": "High",
  "todayTaskNoteHint": "Task note (up to 2000 chars)...",
  "todayProjectLabel": "Project / Subject",
  "todayNoProject": "No project",
  "todayCarrySingleToToday": "Carry to Today",

  "hubTitle": "Tasks Hub",
  "hubSmartListsTitle": "Smart Lists",
  "hubSmartToday": "Today",
  "hubSmartUpcoming": "Upcoming",
  "hubSmartInbox": "Inbox",
  "hubSmartCompleted": "Completed",
  "hubRecurringTitle": "Recurring Tasks",
  "hubProjectsTitle": "Projects & Study Subjects",
  "hubAddProjectButton": "New Project",
  "hubShowArchivedProjects": "Show Archived",
  "hubProjectsEmpty": "No projects yet — add study subjects to track focus time.",
  "hubProjectArchiveAction": "Archive",
  "hubProjectUnarchiveAction": "Unarchive",
  "hubProjectArchivedBadge": "Archived",
  "hubProjectStats": "{incomplete} left · {estMin}m est · {focusMin}m focus",
  "@hubProjectStats": {
    "placeholders": {
      "incomplete": { "type": "int" },
      "estMin": { "type": "int" },
      "focusMin": { "type": "int" }
    }
  },
  "hubProjectNameHint": "Project or subject name (e.g. Pharmacology)",
  "hubProjectColorLabel": "Color",
  "hubProjectIconLabel": "Icon",

  "inboxTitle": "Inbox",
  "inboxAddHint": "+ Add an undated task or idea...",
  "inboxEmptyTitle": "Inbox is empty",
  "inboxEmptySubtitle": "Capture undated tasks here and schedule them to a day when ready.",
  "inboxScheduleToDayAction": "Schedule to Day",
  "inboxScheduleTodayAction": "Schedule Today",
  "inboxScheduledSnackbar": "Scheduled to {date} and archived from Inbox",
  "@inboxScheduledSnackbar": {
    "placeholders": {
      "date": { "type": "String" }
    }
  },
  "upcomingEmpty": "No upcoming scheduled tasks.",
  "completedEmpty": "No completed tasks yet.",

  "timerScreenTitle": "Focus Timer",
  "timerSelectTaskPrompt": "Select a task...",
  "timerStartFocus": "Start Focus",
  "timerPause": "Pause",
  "timerResume": "Resume",
  "timerFinishSave": "Finish & Save",
  "timerDiscard": "Discard",
  "timerModeLabel": "Mode",
  "timerModeCountdown": "Countdown",
  "timerModeStopwatch": "Stopwatch",
  "timerPresetsLabel": "Presets",
  "timerCustomDurationLabel": "Custom duration ({minutes} min)",
  "@timerCustomDurationLabel": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "timerManualSessionButton": "Add Manual Session",
  "timerManualSessionTitle": "Log Manual Focus Session",
  "timerManualDurationMinutes": "Duration (minutes)",
  "timerManualDateLabel": "Date",
  "timerManualSaved": "Manual session logged ({minutes} min)",
  "@timerManualSaved": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "timerSwitchTaskTitle": "Select / Switch Task",
  "timerSwitchTaskNotice": "Switching task mid-session saves elapsed time and starts a consecutive session on the new task.",
  "timerFinishedTitle": "Great focus! Session completed",
  "timerStartAnother": "Start Another",
  "timerCloseButton": "Close",
  "timerMinimizeTooltip": "Minimize timer",
  "timerPartialSaveTitle": "Save Partial Session",
  "timerPartialSaveBody": "{minutes} focus min will be logged (not counted as a completed Pomodoro). Was this an interruption?",
  "@timerPartialSaveBody": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "timerInterruptionReasonLabel": "Interruption reason (optional — logs to Time Waste)",
  "timerInterruptionSkip": "Save Focus Only",
  "timerInterruptionSaveWithWaste": "Save + Log Waste",
  "timerRecoveryBanner": "Unfinished session ({minutes} min) — save or discard?",
  "@timerRecoveryBanner": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "timerRecoverySave": "Save {minutes}m",
  "@timerRecoverySave": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "timerRecoveryDiscard": "Discard",

  "analyticsFocusSummaryTitle": "Focus & Projects Summary",
  "analyticsTotalFocusHours": "Total Focus",
  "analyticsCompletedPomodoros": "{count} completed pomodoros",
  "@analyticsCompletedPomodoros": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "analyticsNetFocusRatio": "Net Focus",
  "analyticsProjectDonutTitle": "Project Time Distribution",
  "analyticsNoFocusData": "No focus sessions recorded in this period.",
  "analyticsUnassignedProject": "General / Unassigned",
  "analyticsMinutesUnit": "{minutes}m",
  "@analyticsMinutesUnit": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },

  "syncSchemaOutdatedError": "Please update the app — server schema version is newer than this client.",
  "settingsBackupSectionTitle": "Backup & Diagnostics",
  "settingsCreateBackupButton": "Local Backup (JSON + SQLite)",
  "settingsBackupCreated": "Backup saved to: {path}",
  "@settingsBackupCreated": {
    "placeholders": {
      "path": { "type": "String" }
    }
  },
  "settingsDiagnosticsTitle": "Sync & DB Diagnostics",
  "settingsDiagnosticsDbSize": "Drift DB size: {size}",
  "@settingsDiagnosticsDbSize": {
    "placeholders": {
      "size": { "type": "String" }
    }
  },
  "settingsDiagnosticsStaleWarning": "Warning: 5+ days since last sync!",

  "searchTitle": "Search Tasks & Notes",
  "searchHint": "Search titles, notes, or #tags...",
  "searchEmptyPrompt": "Type to search across tasks, notes, and inbox.",
  "searchNoResults": "No matching results found.",

  "compactModeTimerTab": "Timer",
  "compactModeTasksTab": "Tasks",

  "timerSessionSavedSnackbar": "Focus session saved",
  "timerDiscardConfirmTitle": "Discard focus session?",
  "timerDiscardConfirmBody": "Elapsed time for this session will be discarded without saving.",
  "timerManualPickTimeButton": "Change start time",
  "timerMinutesInputLabel": "Minutes",

  "todayRescheduleLabel": "Reschedule",
  "todayRescheduleToday": "Today",
  "todayRescheduleTomorrow": "Tomorrow",
  "todayRescheduleNextWeek": "In 7 days",
  "todayReschedulePickDate": "Pick date",

  "analyticsPeriodWasteSummary": "Time lost in period: {minutes} min",
  "@analyticsPeriodWasteSummary": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "analyticsHoursMinutesUnit": "{hours}h {minutes}m",
  "@analyticsHoursMinutesUnit": {
    "placeholders": {
      "hours": { "type": "int" },
      "minutes": { "type": "int" }
    }
  },
  "analyticsLegendCompleted": "Completion",
  "analyticsLegendOffDay": "Off Day",
  "analyticsHeatmapLegendLow": "Less",
  "analyticsHeatmapLegendHigh": "More",

  "settingsPomodoroSectionTitle": "Pomodoro Timer Defaults",
  "settingsPomodoroFocusMin": "Default focus duration (min)",
  "settingsShortBreakMin": "Short break (min)",
  "settingsLongBreakMin": "Long break (min)",
  "settingsAutoStartBreak": "Auto-start break",
  "settingsAutoStartPomodoro": "Auto-start focus",
  "settingsDisableBreaks": "Disable breaks",

  "todayMoveOldOverdueButton": "Move >7d to Inbox",
  "todayMoveOldOverdueDone": "Moved {count} old overdue tasks to Inbox",
  "@todayMoveOldOverdueDone": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "syncBannerSyncNow": "Sync now",
  "syncTooltipSynced": "Cloud synced",
  "syncTooltipPending": "{count} changes waiting to sync",
  "@syncTooltipPending": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "syncTooltipSyncing": "Syncing...",
  "syncTooltipError": "Sync error — tap to retry",

  "hubEventsTitle": "Events & Schedule",
  "hubEventsSubtitle": "Lectures, exams & fixed times (excluded from task stats)",
  "eventsScreenTitle": "Events & Schedule",
  "eventsAddButton": "New Event",
  "eventsEditTitle": "Edit Event",
  "eventsTitleHint": "Title (e.g., Anatomy Lecture)",
  "eventsStartDateLabel": "Start date",
  "eventsEndDateLabel": "End date (optional)",
  "eventsNoEndDate": "Single day / Open",
  "eventsStartTimeLabel": "Start",
  "eventsEndTimeLabel": "End",
  "eventsRepeatDaysLabel": "Repeat weekly on (optional)",
  "eventsNoteHint": "Location or notes (optional)",
  "eventsEmptyTitle": "No scheduled events yet",
  "eventsEmptySubtitle": "Fixed appointments appear on your Today bar without lowering task percentages.",
  "eventsDeleteConfirm": "Delete this event?",
  "todayEventsBarTitle": "Today's Schedule ({count})",
  "@todayEventsBarTitle": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },

  "settingsLongBreakInterval": "Sessions before long break",
  "settingsEndingSoonAlert": "Ending-soon alert (min before end)",
  "timerPhaseShortBreak": "Short Break",
  "timerPhaseLongBreak": "Long Break",
  "timerStartBreakButton": "Start Break ({minutes}m)",
  "@timerStartBreakButton": {
    "placeholders": {
      "minutes": { "type": "int" }
    }
  },
  "timerSkipBreakButton": "Skip Break",
  "timerExtendFiveMinButton": "+5 min",
  "timerEndingSoonSnackbar": "Session ending soon",

  "timerBackgroundTitle": "Timer Background",
  "timerBgNone": "Theme Default",
  "timerBgSereneDawn": "Dawn Horizon",
  "timerBgEmeraldMist": "Emerald Forest",
  "timerBgNightSky": "Starry Night",
  "timerBgWarmSand": "Calm Sand",
  "timerBgInkMinimal": "Minimal Ink",
  "timerBgPickPhoto": "Choose from device",
  "timerBgLocalOnlyHint": "Stored locally on this device only",

  "timerWhiteNoiseTitle": "Ambient Sound",
  "timerNoiseOff": "Off",
  "timerNoiseRain": "Gentle Rain",
  "timerNoiseWind": "Forest Wind",
  "timerNoiseBrown": "Deep Focus Hum",
  "timerNoiseCafe": "Warm Ambience",
  "timerNoiseVolumeLabel": "Volume",

  "analyticsGanttTitle": "Daily Focus & Waste Timeline",
  "analyticsGanttEmpty": "Log focus or waste sessions in this period to view timeline.",
  "analyticsGanttFocusLegend": "Focus (merged)",
  "analyticsGanttWasteLegend": "Time lost",
  "analyticsEstimationTitle": "Estimation Accuracy by Project",
  "analyticsEstimationEmpty": "Add estimated minutes to project tasks and focus to measure accuracy.",
  "analyticsEstimationDetail": "Est {est}m · Actual {actual}m",
  "@analyticsEstimationDetail": {
    "placeholders": {
      "est": { "type": "int" },
      "actual": { "type": "int" }
    }
  },
  "challengesSuggestedScoreLabel": "Suggested from today's discipline: {score}/10",
  "@challengesSuggestedScoreLabel": {
    "placeholders": {
      "score": { "type": "int" }
    }
  },
  "challengesApplySuggestion": "Apply",
  "settingsExportCsvButton": "Export Weekly CSV Backup",
  "settingsCsvExported": "CSV & backup saved to: {path}",
  "@settingsCsvExported": {
    "placeholders": {
      "path": { "type": "String" }
    }
  },
  "settingsAutoWeeklyBackupNote": "Automatic weekly local backup active (JSON + CSV, keeps latest 5)",
  "migrationBackupFailedTitle": "Backup Required Before Upgrade",
  "migrationBackupFailedBody": "Could not create a safety backup before upgrading your local database. Opening has been paused to protect your data.\n\nDetails: {error}",
  "@migrationBackupFailedBody": {
    "placeholders": {
      "error": { "type": "String" }
    }
  },
  "retryAction": "Retry",

  "navPlanning": "Planning",
  "navFocus": "Focus",
  "navGoals": "Goals",
  "todayTopPrioritiesTitle": "Top 1–3 Priorities",
  "todayTopPriorityPinTooltip": "Pin to Top Priorities",
  "todayTopPriorityUnpinTooltip": "Remove from Top Priorities",
  "todayTopPriorityMaxSnackbar": "You can pin at most 3 top priorities per day",
  "planningScheduleTab": "Week & Unplanned",
  "planningSomedayTab": "Someday",
  "planningRoutinesTab": "Routines & Events",
  "planningUnplannedSection": "Unplanned",
  "planningThisWeekHeader": "This Week",
  "planningThisWeekEmptyCompact": "No tasks planned for this week yet",
  "planningInboxEmptyCompact": "Inbox is clear",
  "planningSomedayEmpty": "Someday list is empty — add future ideas via Quick-Add",
  "goalsProjectsTab": "Projects",
  "goalsChallengesTab": "Challenges",
  "quickAddTypeTask": "Task",
  "quickAddTypeEvent": "Event",
  "quickAddTitleHint": "What needs to be done?",
  "quickAddDestToday": "Today",
  "quickAddDestTomorrow": "Tomorrow",
  "quickAddDestThisWeek": "This Week",
  "quickAddDestInbox": "Inbox",
  "quickAddDestSomeday": "Someday",
  "quickAddDestPickDate": "Pick Date",
  "quickAddSavedSnackbar": "Saved cleanly",
  "quickMoveTooltip": "Quick Move",
  "quickMovedSnackbar": "Moved to {dest}",
  "@quickMovedSnackbar": {
    "placeholders": {
      "dest": { "type": "String" }
    }
  },
  "analyticsFocusSummaryGroup": "Focus & Performance Summary",
  "analyticsEmptyOverview": "Complete a focus session or close your day to see period insights",
  "bucketThisWeekLabel": "This Week",
  "bucketSomedayLabel": "Someday",
  "bucketInboxLabel": "Inbox",
  "projectAddSubtaskHint": "Add subtask",

  "closureStepLabel": "Step {step} of {total}",
  "@closureStepLabel": {
    "placeholders": {
      "step": { "type": "int" },
      "total": { "type": "int" }
    }
  },
  "closureStep1Title": "Review Remaining",
  "closureStep2Title": "Scores & Challenges",
  "closureStep3Title": "Prepare Tomorrow",
  "closureStep4Title": "Close & Freeze Day",
  "closureProcrastinationBadge": "Deferred {count}x",
  "@closureProcrastinationBadge": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "closureActionSplit": "Split",
  "closureActionSomeday": "Someday",
  "closureActionDelete": "Delete",
  "closureSplitTitle": "Break into smaller subtasks",
  "closureSplitHint": "One subtask per line...",
  "closurePrepareTomorrowEmpty": "No tasks scheduled for tomorrow yet — add one cleanly.",
  "closureChallengesEmpty": "No active challenges to rate today.",
  "closureFreezeSummary": "Today's record: {done}/{total} completed. Freezing locks historical stats.",
  "@closureFreezeSummary": {
    "placeholders": {
      "done": { "type": "int" },
      "total": { "type": "int" }
    }
  },
  "closureBackButton": "Back",
  "closureNextButton": "Next",
  "weeklyReviewBannerTitle": "Weekly Review",
  "weeklyReviewBannerSubtitle": "Reflect on your week & clear previous leftovers",
  "weeklyReviewAdjustmentLabel": "What will you adjust next week?",
  "weeklyReviewLeftoversTitle": "Left over from last week ({count})",
  "@weeklyReviewLeftoversTitle": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "weeklyReviewSavedSnackbar": "Weekly review saved",

  "capacityBarLabel": "{scheduledMin}m scheduled / {availableMin}m available",
  "@capacityBarLabel": {
    "placeholders": {
      "scheduledMin": { "type": "int" },
      "availableMin": { "type": "int" }
    }
  },
  "capacityOverbookedBadge": "Overbooked",
  "capacityOffDayLabel": "Off day — capacity paused",
  "capacityUnestimatedBadge": "(+{count} without estimate)",
  "@capacityUnestimatedBadge": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "settingsCapacitySectionTitle": "Daily Focus Capacity",
  "settingsDailyFocusBudgetLabel": "Daily focus budget (min)",
  "settingsEffectiveHoursLabel": "Effective available hours/day",
  "settingsDefaultTaskEstimateLabel": "Default task estimate (min)",

  "planningViewLists": "Lists",
  "planningViewGrid": "Grid",
  "planningDayTasksHeader": "Tasks ({count})",
  "@planningDayTasksHeader": {
    "placeholders": {
      "count": { "type": "int" }
    }
  },
  "planningGridTapHint": "Tap any hour slot to add an event"
}

`

---

## lib/l10n/app_localizations.dart
- **Path:** lib/l10n/app_localizations.dart

`dart
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'محاسبة النفس'**
  String get appTitle;

  /// No description provided for @navToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get navToday;

  /// No description provided for @navChallenges.
  ///
  /// In ar, this message translates to:
  /// **'التحديات'**
  String get navChallenges;

  /// No description provided for @navAnalytics.
  ///
  /// In ar, this message translates to:
  /// **'التحليل'**
  String get navAnalytics;

  /// No description provided for @navMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get navMore;

  /// No description provided for @languageShortAr.
  ///
  /// In ar, this message translates to:
  /// **'AR'**
  String get languageShortAr;

  /// No description provided for @languageShortEn.
  ///
  /// In ar, this message translates to:
  /// **'EN'**
  String get languageShortEn;

  /// No description provided for @languageToggleTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تبديل اللغة (عربي / إنجليزي)'**
  String get languageToggleTooltip;

  /// No description provided for @themeModeToggleTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تبديل الوضع الفاتح / الداكن'**
  String get themeModeToggleTooltip;

  /// No description provided for @designLabBannerTitle.
  ///
  /// In ar, this message translates to:
  /// **'مختبر التصميم (Design Lab)'**
  String get designLabBannerTitle;

  /// No description provided for @designLabBannerSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر من 8 اتجاهات بصرية على شاشة اليوم باللغتين والوضعين الفاتح والداكن'**
  String get designLabBannerSubtitle;

  /// No description provided for @designLabSelectDirection.
  ///
  /// In ar, this message translates to:
  /// **'الاتجاه التصميمي'**
  String get designLabSelectDirection;

  /// No description provided for @designLabLightMode.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get designLabLightMode;

  /// No description provided for @designLabDarkMode.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get designLabDarkMode;

  /// No description provided for @designLabFontLabel.
  ///
  /// In ar, this message translates to:
  /// **'الخط'**
  String get designLabFontLabel;

  /// No description provided for @designLabDensityLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكثافة'**
  String get designLabDensityLabel;

  /// No description provided for @designLabRadiusLabel.
  ///
  /// In ar, this message translates to:
  /// **'الزوايا'**
  String get designLabRadiusLabel;

  /// No description provided for @designLabStyleLabel.
  ///
  /// In ar, this message translates to:
  /// **'الطابع'**
  String get designLabStyleLabel;

  /// No description provided for @designLabPreviewOnlyNotice.
  ///
  /// In ar, this message translates to:
  /// **'معاينة المرحلة 1 — بيانات تجريبية لاختيار التصميم'**
  String get designLabPreviewOnlyNotice;

  /// No description provided for @designLabOpenSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات والأساس'**
  String get designLabOpenSettings;

  /// No description provided for @designLabHidePanel.
  ///
  /// In ar, this message translates to:
  /// **'طي شريط المختبر'**
  String get designLabHidePanel;

  /// No description provided for @designLabShowPanel.
  ///
  /// In ar, this message translates to:
  /// **'عرض شريط المختبر'**
  String get designLabShowPanel;

  /// No description provided for @dir1Name.
  ///
  /// In ar, this message translates to:
  /// **'١. السكينة الورقية'**
  String get dir1Name;

  /// No description provided for @dir1Tagline.
  ///
  /// In ar, this message translates to:
  /// **'دافئ · هادئ · ورق ومِداد'**
  String get dir1Tagline;

  /// No description provided for @dir2Name.
  ///
  /// In ar, this message translates to:
  /// **'٢. واحة التركيز'**
  String get dir2Name;

  /// No description provided for @dir2Tagline.
  ///
  /// In ar, this message translates to:
  /// **'أخضر زمردي · متزن · مريح للعين'**
  String get dir2Tagline;

  /// No description provided for @dir3Name.
  ///
  /// In ar, this message translates to:
  /// **'٣. الأفق الحاد'**
  String get dir3Name;

  /// No description provided for @dir3Tagline.
  ///
  /// In ar, this message translates to:
  /// **'هندسي · أزرق صافي · عالي الوضوح'**
  String get dir3Tagline;

  /// No description provided for @dir4Name.
  ///
  /// In ar, this message translates to:
  /// **'٤. الليل الحِبري'**
  String get dir4Name;

  /// No description provided for @dir4Tagline.
  ///
  /// In ar, this message translates to:
  /// **'تباين عميق · لمسات كهرمانية · مركّز'**
  String get dir4Tagline;

  /// No description provided for @dir5Name.
  ///
  /// In ar, this message translates to:
  /// **'٥. النبض الرياضي'**
  String get dir5Name;

  /// No description provided for @dir5Tagline.
  ///
  /// In ar, this message translates to:
  /// **'حيوي · مؤشرات جريئة · طاقة إنجاز'**
  String get dir5Tagline;

  /// No description provided for @dir6Name.
  ///
  /// In ar, this message translates to:
  /// **'٦. الطين والحجر'**
  String get dir6Name;

  /// No description provided for @dir6Tagline.
  ///
  /// In ar, this message translates to:
  /// **'ترابي ناعم · بطاقات مستديرة · عضوي'**
  String get dir6Tagline;

  /// No description provided for @dir7Name.
  ///
  /// In ar, this message translates to:
  /// **'٧. الدفتر المدمج'**
  String get dir7Name;

  /// No description provided for @dir7Tagline.
  ///
  /// In ar, this message translates to:
  /// **'كثافة عالية · سطور واضحة · عملي للديسكتوب'**
  String get dir7Tagline;

  /// No description provided for @dir8Name.
  ///
  /// In ar, this message translates to:
  /// **'٨. الزمرد والذهب'**
  String get dir8Name;

  /// No description provided for @dir8Tagline.
  ///
  /// In ar, this message translates to:
  /// **'كلاسيكي حديث · تدرج هادئ · وقور'**
  String get dir8Tagline;

  /// No description provided for @todayHeaderDateSample.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة، ١١ ديسمبر ٢٠٢٦'**
  String get todayHeaderDateSample;

  /// No description provided for @todayHeaderHijriSample.
  ///
  /// In ar, this message translates to:
  /// **'١ رجب ١٤٤٨ هـ'**
  String get todayHeaderHijriSample;

  /// No description provided for @todayStreakLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count} يوم متواصل'**
  String todayStreakLabel(int count);

  /// No description provided for @todayProgressRingLabel.
  ///
  /// In ar, this message translates to:
  /// **'نسبة الإنجاز'**
  String get todayProgressRingLabel;

  /// No description provided for @todayTasksSummary.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} مهام'**
  String todayTasksSummary(int done, int total);

  /// No description provided for @todayQuickScoresTitle.
  ///
  /// In ar, this message translates to:
  /// **'مؤشرات اليوم'**
  String get todayQuickScoresTitle;

  /// No description provided for @todayProductivityLabel.
  ///
  /// In ar, this message translates to:
  /// **'الإنتاجية'**
  String get todayProductivityLabel;

  /// No description provided for @todayAntiWasteLabel.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الوقت'**
  String get todayAntiWasteLabel;

  /// No description provided for @todayHighlightLabel.
  ///
  /// In ar, this message translates to:
  /// **'أحسن حاجة النهارده'**
  String get todayHighlightLabel;

  /// No description provided for @todayHighlightSample.
  ///
  /// In ar, this message translates to:
  /// **'أنهيت تلخيص فصل الخوارزميات دون فتح تليجرام أثناء الجلسة.'**
  String get todayHighlightSample;

  /// No description provided for @todayTasksSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'مهام اليوم'**
  String get todayTasksSectionTitle;

  /// No description provided for @todayAddTaskButton.
  ///
  /// In ar, this message translates to:
  /// **'مهمة جديدة'**
  String get todayAddTaskButton;

  /// No description provided for @todayWastedTimeButton.
  ///
  /// In ar, this message translates to:
  /// **'ضيّعت وقت'**
  String get todayWastedTimeButton;

  /// No description provided for @todayCloseDayButton.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق اليوم'**
  String get todayCloseDayButton;

  /// No description provided for @todayStartPomodoro.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بومودورو'**
  String get todayStartPomodoro;

  /// No description provided for @todayRecurringBadge.
  ///
  /// In ar, this message translates to:
  /// **'متكررة'**
  String get todayRecurringBadge;

  /// No description provided for @todayCarriedOverBadge.
  ///
  /// In ar, this message translates to:
  /// **'مرحّلة من أمس'**
  String get todayCarriedOverBadge;

  /// No description provided for @todaySubtasksProgress.
  ///
  /// In ar, this message translates to:
  /// **'{done}/{total} فرعية'**
  String todaySubtasksProgress(int done, int total);

  /// No description provided for @sampleTask1Title.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الصباح وورد القرآن'**
  String get sampleTask1Title;

  /// No description provided for @sampleTask2Title.
  ///
  /// In ar, this message translates to:
  /// **'مذاكرة مادة الشبكات — الفصل الرابع'**
  String get sampleTask2Title;

  /// No description provided for @sampleTask2Sub1.
  ///
  /// In ar, this message translates to:
  /// **'قراءة الملخص وحل أسئلة الفهم'**
  String get sampleTask2Sub1;

  /// No description provided for @sampleTask2Sub2.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق عملي على بروتوكول TCP'**
  String get sampleTask2Sub2;

  /// No description provided for @sampleTask2Sub3.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة البطاقات السريعة'**
  String get sampleTask2Sub3;

  /// No description provided for @sampleTask3Title.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة مسألة برمجية من أمس'**
  String get sampleTask3Title;

  /// No description provided for @sampleTask4Title.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب خطة الغد قبل النوم'**
  String get sampleTask4Title;

  /// No description provided for @todayNotesTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات اليوم المرقّمة'**
  String get todayNotesTitle;

  /// No description provided for @todayInsertTimeButton.
  ///
  /// In ar, this message translates to:
  /// **'إدراج الوقت'**
  String get todayInsertTimeButton;

  /// No description provided for @todayAutoSavedLabel.
  ///
  /// In ar, this message translates to:
  /// **'محفوظ تلقائياً'**
  String get todayAutoSavedLabel;

  /// No description provided for @todayNotesHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ملاحظاتك هنا... يتم الترقيم تلقائياً مع كل سطر جديد (مثال: 1. ...)'**
  String get todayNotesHint;

  /// No description provided for @sampleNotesContent.
  ///
  /// In ar, this message translates to:
  /// **'1. [09:10 AM] بدأت جلسة المذاكرة الأولى بصفاء ذهن.\n2. [11:25 AM] لاحظت تشتتاً سريعاً نحو #تليجرام وتم تداركه بعد 10 دقائق.\n3. [04:15 PM] إغلاق إشعارات الهاتف ضاعف التركيز.'**
  String get sampleNotesContent;

  /// No description provided for @todayTimeWasteSummary.
  ///
  /// In ar, this message translates to:
  /// **'الوقت المهدر اليوم: {minutes} دقيقة'**
  String todayTimeWasteSummary(int minutes);

  /// No description provided for @todayTimeWasteSampleReason.
  ///
  /// In ar, this message translates to:
  /// **'تليجرام · 15 د'**
  String get todayTimeWasteSampleReason;

  /// No description provided for @todayOffDayBadge.
  ///
  /// In ar, this message translates to:
  /// **'يوم إجازة'**
  String get todayOffDayBadge;

  /// No description provided for @todayMarkOffDay.
  ///
  /// In ar, this message translates to:
  /// **'تحويل ليوم إجازة'**
  String get todayMarkOffDay;

  /// No description provided for @todayResumeNormalDay.
  ///
  /// In ar, this message translates to:
  /// **'العودة ليوم عادي'**
  String get todayResumeNormalDay;

  /// No description provided for @todayOffDayBanner.
  ///
  /// In ar, this message translates to:
  /// **'اليوم مسجّل كإجازة — لا يكسر الأيام المتواصلة ويُستثنى من النسب.'**
  String get todayOffDayBanner;

  /// No description provided for @todayEmptyTasksTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما عندك مهام اليوم بعد'**
  String get todayEmptyTasksTitle;

  /// No description provided for @todayEmptyTasksSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف أول مهمة ليومك أو أنشئ مهام متكررة تظهر تلقائياً.'**
  String get todayEmptyTasksSubtitle;

  /// No description provided for @todayCarryoverBannerTitle.
  ///
  /// In ar, this message translates to:
  /// **'لديك {count} مهام غير منجزة من يوم {date}'**
  String todayCarryoverBannerTitle(int count, String date);

  /// No description provided for @todayCarryoverButton.
  ///
  /// In ar, this message translates to:
  /// **'ترحيل لليوم'**
  String get todayCarryoverButton;

  /// No description provided for @todayCarryoverDone.
  ///
  /// In ar, this message translates to:
  /// **'تم ترحيل {count} مهام إلى {date}'**
  String todayCarryoverDone(int count, String date);

  /// No description provided for @todayCarryoverSingleAction.
  ///
  /// In ar, this message translates to:
  /// **'ترحيل للغد'**
  String get todayCarryoverSingleAction;

  /// No description provided for @todayCarryoverSingleDone.
  ///
  /// In ar, this message translates to:
  /// **'تم ترحيل المهمة إلى الغد'**
  String get todayCarryoverSingleDone;

  /// No description provided for @todayCarryoverAlreadyExists.
  ///
  /// In ar, this message translates to:
  /// **'المهمة مرحّلة بالفعل لهذا اليوم'**
  String get todayCarryoverAlreadyExists;

  /// No description provided for @todayDeleteTaskTooltip.
  ///
  /// In ar, this message translates to:
  /// **'حذف المهمة'**
  String get todayDeleteTaskTooltip;

  /// No description provided for @todayAddSubtaskTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مهمة فرعية'**
  String get todayAddSubtaskTooltip;

  /// No description provided for @todayTaskDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف المهمة'**
  String get todayTaskDeleted;

  /// No description provided for @todayAddTaskDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'مهمة جديدة لليوم'**
  String get todayAddTaskDialogTitle;

  /// No description provided for @todayAddSubtaskDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'مهمة فرعية جديدة'**
  String get todayAddSubtaskDialogTitle;

  /// No description provided for @todayTaskTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: مراجعة الفصل الخامس...'**
  String get todayTaskTitleHint;

  /// No description provided for @saveAction.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get saveAction;

  /// No description provided for @cancelAction.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancelAction;

  /// No description provided for @addAction.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get addAction;

  /// No description provided for @todayQuickCaptureButton.
  ///
  /// In ar, this message translates to:
  /// **'كتابة سريعة'**
  String get todayQuickCaptureButton;

  /// No description provided for @todayQuickCaptureTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقاط ملاحظة سريعة'**
  String get todayQuickCaptureTitle;

  /// No description provided for @todayQuickCaptureHint.
  ///
  /// In ar, this message translates to:
  /// **'تُضاف فوراً كسطر مرقّم في نهاية ملاحظات اليوم...'**
  String get todayQuickCaptureHint;

  /// No description provided for @todayQuickCaptureSaved.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة السطر إلى ملاحظات اليوم'**
  String get todayQuickCaptureSaved;

  /// No description provided for @todayNotesSavingLabel.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الحفظ...'**
  String get todayNotesSavingLabel;

  /// No description provided for @todayNotesTagsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الوسوم المستخرجة:'**
  String get todayNotesTagsTitle;

  /// No description provided for @todayNotRatedYet.
  ///
  /// In ar, this message translates to:
  /// **'غير مقيّم'**
  String get todayNotRatedYet;

  /// No description provided for @todayWastedTimeSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل تضييع وقت'**
  String get todayWastedTimeSheetTitle;

  /// No description provided for @todayWastedTimeReasonLabel.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get todayWastedTimeReasonLabel;

  /// No description provided for @todayWastedTimeMinutesLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدة (بالدقائق)'**
  String get todayWastedTimeMinutesLabel;

  /// No description provided for @todayWastedTimeNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة سريعة (اختياري)'**
  String get todayWastedTimeNoteHint;

  /// No description provided for @todayWastedTimeSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل {minutes} دقيقة — تدارك ما تبقى من يومك'**
  String todayWastedTimeSaved(int minutes);

  /// No description provided for @todayWastedTimeLogListTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجل التشتت اليوم'**
  String get todayWastedTimeLogListTitle;

  /// No description provided for @todayWastedTimeDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف السجل'**
  String get todayWastedTimeDeleted;

  /// No description provided for @wasteReasonTelegram.
  ///
  /// In ar, this message translates to:
  /// **'تليجرام'**
  String get wasteReasonTelegram;

  /// No description provided for @wasteReasonWhatsapp.
  ///
  /// In ar, this message translates to:
  /// **'واتساب'**
  String get wasteReasonWhatsapp;

  /// No description provided for @wasteReasonYoutube.
  ///
  /// In ar, this message translates to:
  /// **'يوتيوب'**
  String get wasteReasonYoutube;

  /// No description provided for @wasteReasonSocial.
  ///
  /// In ar, this message translates to:
  /// **'تصفح عشوائي'**
  String get wasteReasonSocial;

  /// No description provided for @wasteReasonDaydreaming.
  ///
  /// In ar, this message translates to:
  /// **'سرحان'**
  String get wasteReasonDaydreaming;

  /// No description provided for @wasteReasonOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get wasteReasonOther;

  /// No description provided for @closeDayTitle.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق اليوم والمحاسبة'**
  String get closeDayTitle;

  /// No description provided for @closeDayProductivityPrompt.
  ///
  /// In ar, this message translates to:
  /// **'درجة الإنتاجية (0 – 10)'**
  String get closeDayProductivityPrompt;

  /// No description provided for @closeDayAntiWastePrompt.
  ///
  /// In ar, this message translates to:
  /// **'عدم تضييع الوقت (0 – 10)'**
  String get closeDayAntiWastePrompt;

  /// No description provided for @closeDayHighlightHint.
  ///
  /// In ar, this message translates to:
  /// **'أحسن حاجة النهارده (اختياري)...'**
  String get closeDayHighlightHint;

  /// No description provided for @closeDayOffDaySwitch.
  ///
  /// In ar, this message translates to:
  /// **'احتساب اليوم كإجازة / مرض (Off Day)'**
  String get closeDayOffDaySwitch;

  /// No description provided for @closeDayCarryoverTomorrowSwitch.
  ///
  /// In ar, this message translates to:
  /// **'ترحيل المهام غير المنجزة إلى الغد تلقائياً'**
  String get closeDayCarryoverTomorrowSwitch;

  /// No description provided for @closeDaySaveButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ وإغلاق اليوم'**
  String get closeDaySaveButton;

  /// No description provided for @closeDaySavedSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ تقييم اليوم بنجاح'**
  String get closeDaySavedSnackbar;

  /// No description provided for @absenceDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بعودتك'**
  String get absenceDialogTitle;

  /// No description provided for @absenceDialogBody.
  ///
  /// In ar, this message translates to:
  /// **'غبت {days} أيام. تحسبهم إجازة (Off Days) أم تقصير؟'**
  String absenceDialogBody(int days);

  /// No description provided for @absenceMarkOffButton.
  ///
  /// In ar, this message translates to:
  /// **'احتسابها إجازة (Off Days)'**
  String get absenceMarkOffButton;

  /// No description provided for @absenceMarkMissedButton.
  ///
  /// In ar, this message translates to:
  /// **'احتسابها تقصير'**
  String get absenceMarkMissedButton;

  /// No description provided for @absenceResolvedOff.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الأيام الفائتة كإجازة'**
  String get absenceResolvedOff;

  /// No description provided for @absenceResolvedMissed.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الأيام الفائتة وتوليد مهامها المتكررة'**
  String get absenceResolvedMissed;

  /// No description provided for @recurringTitle.
  ///
  /// In ar, this message translates to:
  /// **'المهام المتكررة'**
  String get recurringTitle;

  /// No description provided for @recurringEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مهام متكررة بعد'**
  String get recurringEmptyTitle;

  /// No description provided for @recurringEmptySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف مهامك اليومية الثابتة (ورد، أذكار، مراجعة) لتظهر تلقائياً في أيامها المحددة.'**
  String get recurringEmptySubtitle;

  /// No description provided for @recurringAddButton.
  ///
  /// In ar, this message translates to:
  /// **'مهمة متكررة جديدة'**
  String get recurringAddButton;

  /// No description provided for @recurringDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء مهمة متكررة'**
  String get recurringDialogTitle;

  /// No description provided for @recurringTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'عنوان المهمة المتكررة'**
  String get recurringTitleHint;

  /// No description provided for @recurringDaysLabel.
  ///
  /// In ar, this message translates to:
  /// **'أيام التكرار'**
  String get recurringDaysLabel;

  /// No description provided for @recurringSubtasksLabel.
  ///
  /// In ar, this message translates to:
  /// **'مهام فرعية (مستوى واحد - اختياري)'**
  String get recurringSubtasksLabel;

  /// No description provided for @recurringAddSubtaskHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب خطوة فرعية...'**
  String get recurringAddSubtaskHint;

  /// No description provided for @recurringAddSubtaskButton.
  ///
  /// In ar, this message translates to:
  /// **'إضافة خطوة'**
  String get recurringAddSubtaskButton;

  /// No description provided for @recurringDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف المهمة المتكررة'**
  String get recurringDeleted;

  /// No description provided for @recurringEveryDayLabel.
  ///
  /// In ar, this message translates to:
  /// **'يومياً'**
  String get recurringEveryDayLabel;

  /// No description provided for @weekdayShortMon.
  ///
  /// In ar, this message translates to:
  /// **'إث'**
  String get weekdayShortMon;

  /// No description provided for @weekdayShortTue.
  ///
  /// In ar, this message translates to:
  /// **'ثل'**
  String get weekdayShortTue;

  /// No description provided for @weekdayShortWed.
  ///
  /// In ar, this message translates to:
  /// **'أر'**
  String get weekdayShortWed;

  /// No description provided for @weekdayShortThu.
  ///
  /// In ar, this message translates to:
  /// **'خم'**
  String get weekdayShortThu;

  /// No description provided for @weekdayShortFri.
  ///
  /// In ar, this message translates to:
  /// **'جم'**
  String get weekdayShortFri;

  /// No description provided for @weekdayShortSat.
  ///
  /// In ar, this message translates to:
  /// **'سب'**
  String get weekdayShortSat;

  /// No description provided for @weekdayShortSun.
  ///
  /// In ar, this message translates to:
  /// **'أح'**
  String get weekdayShortSun;

  /// No description provided for @settingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In ar, this message translates to:
  /// **'اللغة والاتجاه'**
  String get settingsLanguageSection;

  /// No description provided for @settingsLanguageArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية (RTL)'**
  String get settingsLanguageArabic;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English (LTR)'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In ar, this message translates to:
  /// **'المظهر والثيم'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsDesignThemeSection.
  ///
  /// In ar, this message translates to:
  /// **'السمة البصرية (8 اتجاهات)'**
  String get settingsDesignThemeSection;

  /// No description provided for @settingsDayDefaultsSection.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات اليوم والمحاسبة'**
  String get settingsDayDefaultsSection;

  /// No description provided for @settingsDayCutoffLabel.
  ///
  /// In ar, this message translates to:
  /// **'ساعة بداية اليوم الجديد'**
  String get settingsDayCutoffLabel;

  /// No description provided for @settingsDayCutoffHelper.
  ///
  /// In ar, this message translates to:
  /// **'السجلات المنشأة قبل الساعة {hour}:00 تُحسب لليوم السابق (تطبّق على السجلات الجديدة فقط).'**
  String settingsDayCutoffHelper(int hour);

  /// No description provided for @settingsRecurringManageButton.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المهام المتكررة'**
  String get settingsRecurringManageButton;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب النظام'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In ar, this message translates to:
  /// **'الوضع الفاتح'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In ar, this message translates to:
  /// **'الوضع الداكن'**
  String get settingsThemeDark;

  /// No description provided for @settingsFoundationSection.
  ///
  /// In ar, this message translates to:
  /// **'حالة الأساس التقني'**
  String get settingsFoundationSection;

  /// No description provided for @settingsDriftStatusTitle.
  ///
  /// In ar, this message translates to:
  /// **'قاعدة البيانات المحلية (Drift / SQLite)'**
  String get settingsDriftStatusTitle;

  /// No description provided for @settingsDriftStatusReady.
  ///
  /// In ar, this message translates to:
  /// **'جاهزة ومتصلة محلياً — {count} جداول (التوقيتات UTC)'**
  String settingsDriftStatusReady(int count);

  /// No description provided for @settingsSupabaseStatusTitle.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة Supabase و RLS'**
  String get settingsSupabaseStatusTitle;

  /// No description provided for @settingsSupabaseStatusPending.
  ///
  /// In ar, this message translates to:
  /// **'ملف الهجرة (SQL + RLS + Indexes) جاهز في المستودع بانتظار ربط المشروع'**
  String get settingsSupabaseStatusPending;

  /// No description provided for @settingsAuthTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحساب والمصادقة (Email + Password)'**
  String get settingsAuthTitle;

  /// No description provided for @settingsAuthSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تُفعّل في المرحلة 3 بعد ربط Supabase — القراءة والكتابة تعمل محلياً من Drift'**
  String get settingsAuthSubtitle;

  /// No description provided for @placeholderSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيد البناء في المراحل القادمة'**
  String get placeholderSectionTitle;

  /// No description provided for @placeholderChallengesBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُبنى شاشة التحديات (Heatmap + Streak) في المرحلة 4.'**
  String get placeholderChallengesBody;

  /// No description provided for @placeholderAnalyticsBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُبنى شاشة التحليل التراكمي (يومي/أسبوعي/شهري) في المرحلة 4.'**
  String get placeholderAnalyticsBody;

  /// No description provided for @snackbarLanguageChanged.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير اللغة فوراً'**
  String get snackbarLanguageChanged;

  /// No description provided for @snackbarTaskToggled.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث حالة المهمة'**
  String get snackbarTaskToggled;

  /// No description provided for @snackbarDesignPreviewAction.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ محلياً'**
  String get snackbarDesignPreviewAction;

  /// No description provided for @undoAction.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get undoAction;

  /// No description provided for @pomodoroPhase2Notice.
  ///
  /// In ar, this message translates to:
  /// **'مؤقت Pomodoro يُفعّل في المرحلة القادمة (Phase 2 / الخطوة 5)'**
  String get pomodoroPhase2Notice;

  /// No description provided for @authSignInTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول للمزامنة'**
  String get authSignInTitle;

  /// No description provided for @authSignUpTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب جديد'**
  String get authSignUpTitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get authPasswordLabel;

  /// No description provided for @authSignInButton.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get authSignInButton;

  /// No description provided for @authSignUpButton.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get authSignUpButton;

  /// No description provided for @authSwitchToSignUp.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟ أنشئ حساباً'**
  String get authSwitchToSignUp;

  /// No description provided for @authSwitchToSignIn.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب بالفعل؟ سجّل الدخول'**
  String get authSwitchToSignIn;

  /// No description provided for @authSignOutButton.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get authSignOutButton;

  /// No description provided for @authSignedInAs.
  ///
  /// In ar, this message translates to:
  /// **'متصل بالحساب: {email}'**
  String authSignedInAs(String email);

  /// No description provided for @authOfflineGuestMode.
  ///
  /// In ar, this message translates to:
  /// **'وضع محلي بدون حساب — بياناتك محفوظة على جهازك'**
  String get authOfflineGuestMode;

  /// No description provided for @authSignInToSyncButton.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول / إنشاء حساب'**
  String get authSignInToSyncButton;

  /// No description provided for @authCheckEmailConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الحساب — تأكد من بريدك الإلكتروني إذا كان التأكيد مفعلاً، أو سجّل الدخول.'**
  String get authCheckEmailConfirmation;

  /// No description provided for @syncSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'المزامنة السحابية (Supabase)'**
  String get syncSectionTitle;

  /// No description provided for @syncNowButton.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة الآن'**
  String get syncNowButton;

  /// No description provided for @syncingLabel.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ المزامنة...'**
  String get syncingLabel;

  /// No description provided for @syncPendingCount.
  ///
  /// In ar, this message translates to:
  /// **'تعديلات بانتظار الرفع: {count}'**
  String syncPendingCount(int count);

  /// No description provided for @syncLastSyncedLabel.
  ///
  /// In ar, this message translates to:
  /// **'آخر مزامنة: {time}'**
  String syncLastSyncedLabel(String time);

  /// No description provided for @syncNeverSyncedLabel.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم المزامنة بعد'**
  String get syncNeverSyncedLabel;

  /// No description provided for @syncSuccessSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'تمت المزامنة بنجاح'**
  String get syncSuccessSnackbar;

  /// No description provided for @syncErrorPrefix.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت المزامنة: {error}'**
  String syncErrorPrefix(String error);

  /// No description provided for @settingsWeekStartLabel.
  ///
  /// In ar, this message translates to:
  /// **'بداية الأسبوع'**
  String get settingsWeekStartLabel;

  /// No description provided for @weekdayFullMon.
  ///
  /// In ar, this message translates to:
  /// **'الإثنين'**
  String get weekdayFullMon;

  /// No description provided for @weekdayFullTue.
  ///
  /// In ar, this message translates to:
  /// **'الثلاثاء'**
  String get weekdayFullTue;

  /// No description provided for @weekdayFullWed.
  ///
  /// In ar, this message translates to:
  /// **'الأربعاء'**
  String get weekdayFullWed;

  /// No description provided for @weekdayFullThu.
  ///
  /// In ar, this message translates to:
  /// **'الخميس'**
  String get weekdayFullThu;

  /// No description provided for @weekdayFullFri.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة'**
  String get weekdayFullFri;

  /// No description provided for @weekdayFullSat.
  ///
  /// In ar, this message translates to:
  /// **'السبت'**
  String get weekdayFullSat;

  /// No description provided for @weekdayFullSun.
  ///
  /// In ar, this message translates to:
  /// **'الأحد'**
  String get weekdayFullSun;

  /// No description provided for @onboardingStep1Title.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك في محاسبة النفس'**
  String get onboardingStep1Title;

  /// No description provided for @onboardingStep1Subtitle.
  ///
  /// In ar, this message translates to:
  /// **'حاسبوا أنفسكم قبل أن تحاسبوا — أداة يومية هادئة للمهام والملاحظات والمحاسبة.'**
  String get onboardingStep1Subtitle;

  /// No description provided for @onboardingContinueOffline.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة محلياً بدون حساب حالياً'**
  String get onboardingContinueOffline;

  /// No description provided for @onboardingStep2Title.
  ///
  /// In ar, this message translates to:
  /// **'ضبط إيقاع يومك وأسبوعك'**
  String get onboardingStep2Title;

  /// No description provided for @onboardingStep2Subtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر بداية الأسبوع وساعة بداية اليوم الجديد (يمكنك تعديلها لاحقاً من الإعدادات).'**
  String get onboardingStep2Subtitle;

  /// No description provided for @onboardingStep3Title.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بأول عادة وتحدٍّ (اختياري)'**
  String get onboardingStep3Title;

  /// No description provided for @onboardingStep3Subtitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف مهمة متكررة يومية أو تحدياً لتظهر مباشرة في يومك.'**
  String get onboardingStep3Subtitle;

  /// No description provided for @onboardingFirstRecurringHint.
  ///
  /// In ar, this message translates to:
  /// **'مهمة متكررة يومية (اختياري، مثل: أذكار الصباح)'**
  String get onboardingFirstRecurringHint;

  /// No description provided for @onboardingFirstChallengeHint.
  ///
  /// In ar, this message translates to:
  /// **'أول تحدٍّ 30 يوماً (اختياري، مثل: بلا سوشيال أثناء المذاكرة)'**
  String get onboardingFirstChallengeHint;

  /// No description provided for @onboardingNextButton.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get onboardingNextButton;

  /// No description provided for @onboardingBackButton.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get onboardingBackButton;

  /// No description provided for @onboardingFinishButton.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get onboardingFinishButton;

  /// No description provided for @challengesEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تحديات بعد'**
  String get challengesEmptyTitle;

  /// No description provided for @challengesEmptySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ تحدياً بمدة محددة وتابع التزامك يومياً من 0 إلى 10 مع خريطة الألوان والأيام المتواصلة.'**
  String get challengesEmptySubtitle;

  /// No description provided for @challengesAddButton.
  ///
  /// In ar, this message translates to:
  /// **'تحدٍّ جديد'**
  String get challengesAddButton;

  /// No description provided for @challengesDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء تحدٍّ جديد'**
  String get challengesDialogTitle;

  /// No description provided for @challengesTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: الالتزام بـ 4 ساعات تركيز يومياً'**
  String get challengesTitleHint;

  /// No description provided for @challengesDurationDaysLabel.
  ///
  /// In ar, this message translates to:
  /// **'مدة التحدي (أيام)'**
  String get challengesDurationDaysLabel;

  /// No description provided for @challengesThresholdLabel.
  ///
  /// In ar, this message translates to:
  /// **'حد احتساب الأيام المتواصلة (0 – 10)'**
  String get challengesThresholdLabel;

  /// No description provided for @challengesAverageLabel.
  ///
  /// In ar, this message translates to:
  /// **'المتوسط: {avg}'**
  String challengesAverageLabel(String avg);

  /// No description provided for @challengesExtendButton.
  ///
  /// In ar, this message translates to:
  /// **'تمديد (+7 أيام)'**
  String get challengesExtendButton;

  /// No description provided for @challengesExtendedSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'تم تمديد التحدي 7 أيام إضافية'**
  String get challengesExtendedSnackbar;

  /// No description provided for @challengesRateTodayTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقييم اليوم ({date})'**
  String challengesRateTodayTitle(String date);

  /// No description provided for @challengesLowScoreReasonHint.
  ///
  /// In ar, this message translates to:
  /// **'ما السبب وراء انخفاض التقييم اليوم؟ (اختياري)'**
  String get challengesLowScoreReasonHint;

  /// No description provided for @challengesSaveRatingButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التقييم'**
  String get challengesSaveRatingButton;

  /// No description provided for @challengesRatingSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ تقييم التحدي'**
  String get challengesRatingSaved;

  /// No description provided for @challengesHeatmapTitle.
  ///
  /// In ar, this message translates to:
  /// **'خريطة الالتزام اليومي'**
  String get challengesHeatmapTitle;

  /// No description provided for @challengesChartTitle.
  ///
  /// In ar, this message translates to:
  /// **'تغيّر الدرجة عبر الأيام'**
  String get challengesChartTitle;

  /// No description provided for @challengesDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف التحدي'**
  String get challengesDeleted;

  /// No description provided for @challengesActiveStatus.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get challengesActiveStatus;

  /// No description provided for @challengesPausedStatus.
  ///
  /// In ar, this message translates to:
  /// **'متوقف'**
  String get challengesPausedStatus;

  /// No description provided for @analyticsPeriodToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get analyticsPeriodToday;

  /// No description provided for @analyticsPeriodWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع'**
  String get analyticsPeriodWeek;

  /// No description provided for @analyticsPeriodMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر'**
  String get analyticsPeriodMonth;

  /// No description provided for @analyticsPeriodCustom.
  ///
  /// In ar, this message translates to:
  /// **'فترة مخصصة'**
  String get analyticsPeriodCustom;

  /// No description provided for @analyticsCumulativeCompletion.
  ///
  /// In ar, this message translates to:
  /// **'الإنجاز التراكمي'**
  String get analyticsCumulativeCompletion;

  /// No description provided for @analyticsAvgProductivity.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الإنتاجية'**
  String get analyticsAvgProductivity;

  /// No description provided for @analyticsAvgAntiWaste.
  ///
  /// In ar, this message translates to:
  /// **'متوسط حفظ الوقت'**
  String get analyticsAvgAntiWaste;

  /// No description provided for @analyticsOffDaysExcluded.
  ///
  /// In ar, this message translates to:
  /// **'أيام الإجازة المستثناة: {count}'**
  String analyticsOffDaysExcluded(int count);

  /// No description provided for @analyticsDailyChartTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقدم الأيام في الفترة'**
  String get analyticsDailyChartTitle;

  /// No description provided for @analyticsWasteSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحليل لصوص الوقت'**
  String get analyticsWasteSectionTitle;

  /// No description provided for @analyticsPeakHourTitle.
  ///
  /// In ar, this message translates to:
  /// **'أخطر ساعة في يومك'**
  String get analyticsPeakHourTitle;

  /// No description provided for @analyticsPeakHourValue.
  ///
  /// In ar, this message translates to:
  /// **'الساعة {hourLabel} ({minutes} د)'**
  String analyticsPeakHourValue(String hourLabel, int minutes);

  /// No description provided for @analyticsNoWasteData.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد دقائق مهدرة مسجلة في هذه الفترة — أحسنت!'**
  String get analyticsNoWasteData;

  /// No description provided for @analyticsYearlyHeatmapTitle.
  ///
  /// In ar, this message translates to:
  /// **'خريطة الإنتاجية (آخر 26 أسبوعاً)'**
  String get analyticsYearlyHeatmapTitle;

  /// No description provided for @analyticsSelectRangeTooltip.
  ///
  /// In ar, this message translates to:
  /// **'اختيار نطاق تواريخ'**
  String get analyticsSelectRangeTooltip;

  /// No description provided for @navHub.
  ///
  /// In ar, this message translates to:
  /// **'البوابة'**
  String get navHub;

  /// No description provided for @navSearchTooltip.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get navSearchTooltip;

  /// No description provided for @navSettingsTooltip.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get navSettingsTooltip;

  /// No description provided for @todayStatRemaining.
  ///
  /// In ar, this message translates to:
  /// **'متبقٍ'**
  String get todayStatRemaining;

  /// No description provided for @todayStatCompleted.
  ///
  /// In ar, this message translates to:
  /// **'منجز'**
  String get todayStatCompleted;

  /// No description provided for @todayStatFocusTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت التركيز'**
  String get todayStatFocusTime;

  /// No description provided for @todayStatWasteTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت التضييع'**
  String get todayStatWasteTime;

  /// No description provided for @todayNetFocusLabel.
  ///
  /// In ar, this message translates to:
  /// **'صافي التركيز: {percent}%'**
  String todayNetFocusLabel(int percent);

  /// No description provided for @todayQuickAddHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف مهمة لليوم...'**
  String get todayQuickAddHint;

  /// No description provided for @todayTasksCountAndEstimate.
  ///
  /// In ar, this message translates to:
  /// **'المهام ({count}) · {minutes} د مقدّرة'**
  String todayTasksCountAndEstimate(int count, int minutes);

  /// No description provided for @todayOverdueSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'مهام متأخرة ({count})'**
  String todayOverdueSectionTitle(int count);

  /// No description provided for @todayHideCompleted.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء المنجزة ({count})'**
  String todayHideCompleted(int count);

  /// No description provided for @todayShowCompleted.
  ///
  /// In ar, this message translates to:
  /// **'عرض المنجزة ({count})'**
  String todayShowCompleted(int count);

  /// No description provided for @todayFrozenBanner.
  ///
  /// In ar, this message translates to:
  /// **'هذا اليوم مجمّد — لا يمكن تعديل مهامه أو تواريخها.'**
  String get todayFrozenBanner;

  /// No description provided for @todayReopenDayButton.
  ///
  /// In ar, this message translates to:
  /// **'إعادة فتح اليوم'**
  String get todayReopenDayButton;

  /// No description provided for @todayReopenWarningTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعادة فتح يوم مجمّد'**
  String get todayReopenWarningTitle;

  /// No description provided for @todayReopenWarningBody.
  ///
  /// In ar, this message translates to:
  /// **'تم إغلاق هذا اليوم سابقاً. إعادة فتحه خلال 48 ساعة ستسمح بتعديل المهام وإعادة حساب إحصائياته فوراً.'**
  String get todayReopenWarningBody;

  /// No description provided for @todayReopenSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تمت إعادة فتح اليوم وتحديث الإحصائيات'**
  String get todayReopenSuccess;

  /// No description provided for @todayFrozenErrorSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'اليوم مجمّد — استخدم الترحيل لليوم لإنجاز المهام المتأخرة'**
  String get todayFrozenErrorSnackbar;

  /// No description provided for @todayEditTaskTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المهمة'**
  String get todayEditTaskTitle;

  /// No description provided for @todayEstimatedMinutesLabel.
  ///
  /// In ar, this message translates to:
  /// **'التقدير (د)'**
  String get todayEstimatedMinutesLabel;

  /// No description provided for @todayCustomPomodoroLabel.
  ///
  /// In ar, this message translates to:
  /// **'بومودورو (د)'**
  String get todayCustomPomodoroLabel;

  /// No description provided for @todayPriorityLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأولوية (للترتيب البصري فقط)'**
  String get todayPriorityLabel;

  /// No description provided for @todayPriorityNone.
  ///
  /// In ar, this message translates to:
  /// **'عادية'**
  String get todayPriorityNone;

  /// No description provided for @todayPriorityLow.
  ///
  /// In ar, this message translates to:
  /// **'منخفضة'**
  String get todayPriorityLow;

  /// No description provided for @todayPriorityMedium.
  ///
  /// In ar, this message translates to:
  /// **'متوسطة'**
  String get todayPriorityMedium;

  /// No description provided for @todayPriorityHigh.
  ///
  /// In ar, this message translates to:
  /// **'عالية'**
  String get todayPriorityHigh;

  /// No description provided for @todayTaskNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة على المهمة (حتى 2000 حرف)...'**
  String get todayTaskNoteHint;

  /// No description provided for @todayProjectLabel.
  ///
  /// In ar, this message translates to:
  /// **'المشروع / المادة'**
  String get todayProjectLabel;

  /// No description provided for @todayNoProject.
  ///
  /// In ar, this message translates to:
  /// **'بدون مشروع'**
  String get todayNoProject;

  /// No description provided for @todayCarrySingleToToday.
  ///
  /// In ar, this message translates to:
  /// **'ترحيل لليوم'**
  String get todayCarrySingleToToday;

  /// No description provided for @hubTitle.
  ///
  /// In ar, this message translates to:
  /// **'البوابة'**
  String get hubTitle;

  /// No description provided for @hubSmartListsTitle.
  ///
  /// In ar, this message translates to:
  /// **'القوائم الذكية'**
  String get hubSmartListsTitle;

  /// No description provided for @hubSmartToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get hubSmartToday;

  /// No description provided for @hubSmartUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'القادمة'**
  String get hubSmartUpcoming;

  /// No description provided for @hubSmartInbox.
  ///
  /// In ar, this message translates to:
  /// **'صندوق الوارد'**
  String get hubSmartInbox;

  /// No description provided for @hubSmartCompleted.
  ///
  /// In ar, this message translates to:
  /// **'المكتملة'**
  String get hubSmartCompleted;

  /// No description provided for @hubRecurringTitle.
  ///
  /// In ar, this message translates to:
  /// **'المهام المتكررة'**
  String get hubRecurringTitle;

  /// No description provided for @hubProjectsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المشاريع ومواد المذاكرة'**
  String get hubProjectsTitle;

  /// No description provided for @hubAddProjectButton.
  ///
  /// In ar, this message translates to:
  /// **'مشروع جديد'**
  String get hubAddProjectButton;

  /// No description provided for @hubShowArchivedProjects.
  ///
  /// In ar, this message translates to:
  /// **'عرض المؤرشفة'**
  String get hubShowArchivedProjects;

  /// No description provided for @hubProjectsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مشاريع بعد — أضف مواد المذاكرة لتتبع ساعاتها.'**
  String get hubProjectsEmpty;

  /// No description provided for @hubProjectArchiveAction.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة'**
  String get hubProjectArchiveAction;

  /// No description provided for @hubProjectUnarchiveAction.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الأرشفة'**
  String get hubProjectUnarchiveAction;

  /// No description provided for @hubProjectArchivedBadge.
  ///
  /// In ar, this message translates to:
  /// **'مؤرشف'**
  String get hubProjectArchivedBadge;

  /// No description provided for @hubProjectStats.
  ///
  /// In ar, this message translates to:
  /// **'{incomplete} متبقية · {estMin} د مقدّرة · {focusMin} د تركيز'**
  String hubProjectStats(int incomplete, int estMin, int focusMin);

  /// No description provided for @hubProjectNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم المشروع أو المادة (مثل: الفارماكولوجي)'**
  String get hubProjectNameHint;

  /// No description provided for @hubProjectColorLabel.
  ///
  /// In ar, this message translates to:
  /// **'اللون'**
  String get hubProjectColorLabel;

  /// No description provided for @hubProjectIconLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأيقونة'**
  String get hubProjectIconLabel;

  /// No description provided for @inboxTitle.
  ///
  /// In ar, this message translates to:
  /// **'صندوق الوارد (Inbox)'**
  String get inboxTitle;

  /// No description provided for @inboxAddHint.
  ///
  /// In ar, this message translates to:
  /// **'+ أضف فكرة أو مهمة غير مؤرخة...'**
  String get inboxAddHint;

  /// No description provided for @inboxEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'صندوق الوارد فارغ'**
  String get inboxEmptyTitle;

  /// No description provided for @inboxEmptySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف المهام غير المؤرخة هنا ثم جدولها إلى أي يوم عندما يحين وقتها.'**
  String get inboxEmptySubtitle;

  /// No description provided for @inboxScheduleToDayAction.
  ///
  /// In ar, this message translates to:
  /// **'جدولة إلى يوم'**
  String get inboxScheduleToDayAction;

  /// No description provided for @inboxScheduleTodayAction.
  ///
  /// In ar, this message translates to:
  /// **'جدولة لليوم'**
  String get inboxScheduleTodayAction;

  /// No description provided for @inboxScheduledSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'تمت جدولة المهمة إلى {date} وأرشفتها من الـ Inbox'**
  String inboxScheduledSnackbar(String date);

  /// No description provided for @upcomingEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مهام قادمة مجدولة.'**
  String get upcomingEmpty;

  /// No description provided for @completedEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مهام مكتملة بعد.'**
  String get completedEmpty;

  /// No description provided for @timerScreenTitle.
  ///
  /// In ar, this message translates to:
  /// **'مؤقت التركيز'**
  String get timerScreenTitle;

  /// No description provided for @timerSelectTaskPrompt.
  ///
  /// In ar, this message translates to:
  /// **'اختر مهمة...'**
  String get timerSelectTaskPrompt;

  /// No description provided for @timerStartFocus.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التركيز'**
  String get timerStartFocus;

  /// No description provided for @timerPause.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get timerPause;

  /// No description provided for @timerResume.
  ///
  /// In ar, this message translates to:
  /// **'استئناف'**
  String get timerResume;

  /// No description provided for @timerFinishSave.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء وحفظ'**
  String get timerFinishSave;

  /// No description provided for @timerDiscard.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الجلسة'**
  String get timerDiscard;

  /// No description provided for @timerModeLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوضع'**
  String get timerModeLabel;

  /// No description provided for @timerModeCountdown.
  ///
  /// In ar, this message translates to:
  /// **'عدّ تنازلي'**
  String get timerModeCountdown;

  /// No description provided for @timerModeStopwatch.
  ///
  /// In ar, this message translates to:
  /// **'ساعة إيقاف'**
  String get timerModeStopwatch;

  /// No description provided for @timerPresetsLabel.
  ///
  /// In ar, this message translates to:
  /// **'القوالب الجاهزة'**
  String get timerPresetsLabel;

  /// No description provided for @timerCustomDurationLabel.
  ///
  /// In ar, this message translates to:
  /// **'مدة مخصصة ({minutes} دقيقة)'**
  String timerCustomDurationLabel(int minutes);

  /// No description provided for @timerManualSessionButton.
  ///
  /// In ar, this message translates to:
  /// **'إضافة جلسة يدوية'**
  String get timerManualSessionButton;

  /// No description provided for @timerManualSessionTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة جلسة تركيز يدوياً'**
  String get timerManualSessionTitle;

  /// No description provided for @timerManualDurationMinutes.
  ///
  /// In ar, this message translates to:
  /// **'المدة (بالدقائق)'**
  String get timerManualDurationMinutes;

  /// No description provided for @timerManualDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get timerManualDateLabel;

  /// No description provided for @timerManualSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الجلسة اليدوية ({minutes} دقيقة)'**
  String timerManualSaved(int minutes);

  /// No description provided for @timerSwitchTaskTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختيار / تبديل المهمة'**
  String get timerSwitchTaskTitle;

  /// No description provided for @timerSwitchTaskNotice.
  ///
  /// In ar, this message translates to:
  /// **'تبديل المهمة الآن سيحفظ الجزء المنقضي ويبدأ جلسة متتالية للمهمة الجديدة.'**
  String get timerSwitchTaskNotice;

  /// No description provided for @timerFinishedTitle.
  ///
  /// In ar, this message translates to:
  /// **'أحسنت! اكتملت جلسة التركيز'**
  String get timerFinishedTitle;

  /// No description provided for @timerStartAnother.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ جلسة جديدة'**
  String get timerStartAnother;

  /// No description provided for @timerCloseButton.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get timerCloseButton;

  /// No description provided for @timerMinimizeTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تصغير المؤقت'**
  String get timerMinimizeTooltip;

  /// No description provided for @timerPartialSaveTitle.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الجلسة الجزئية'**
  String get timerPartialSaveTitle;

  /// No description provided for @timerPartialSaveBody.
  ///
  /// In ar, this message translates to:
  /// **'تم احتساب {minutes} دقيقة تركيز (لا تُحسب كبومودورو مكتمل). هل توقفك كان بسبب مقاطعة؟'**
  String timerPartialSaveBody(int minutes);

  /// No description provided for @timerInterruptionReasonLabel.
  ///
  /// In ar, this message translates to:
  /// **'سبب المقاطعة (اختياري — يسجل في لصوص الوقت)'**
  String get timerInterruptionReasonLabel;

  /// No description provided for @timerInterruptionSkip.
  ///
  /// In ar, this message translates to:
  /// **'حفظ بدون تسجيل تضييع'**
  String get timerInterruptionSkip;

  /// No description provided for @timerInterruptionSaveWithWaste.
  ///
  /// In ar, this message translates to:
  /// **'حفظ + تسجيل التضييع'**
  String get timerInterruptionSaveWithWaste;

  /// No description provided for @timerRecoveryBanner.
  ///
  /// In ar, this message translates to:
  /// **'جلسة لم تكتمل ({minutes} دقيقة) — ماذا تريد أن تفعل؟'**
  String timerRecoveryBanner(int minutes);

  /// No description provided for @timerRecoverySave.
  ///
  /// In ar, this message translates to:
  /// **'احفظها بـ {minutes} د'**
  String timerRecoverySave(int minutes);

  /// No description provided for @timerRecoveryDiscard.
  ///
  /// In ar, this message translates to:
  /// **'ألغِها'**
  String get timerRecoveryDiscard;

  /// No description provided for @analyticsFocusSummaryTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخص التركيز والمشاريع'**
  String get analyticsFocusSummaryTitle;

  /// No description provided for @analyticsTotalFocusHours.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي التركيز'**
  String get analyticsTotalFocusHours;

  /// No description provided for @analyticsCompletedPomodoros.
  ///
  /// In ar, this message translates to:
  /// **'{count} بومودورو مكتمل'**
  String analyticsCompletedPomodoros(int count);

  /// No description provided for @analyticsNetFocusRatio.
  ///
  /// In ar, this message translates to:
  /// **'صافي التركيز'**
  String get analyticsNetFocusRatio;

  /// No description provided for @analyticsProjectDonutTitle.
  ///
  /// In ar, this message translates to:
  /// **'توزيع وقت المشاريع'**
  String get analyticsProjectDonutTitle;

  /// No description provided for @analyticsNoFocusData.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد جلسات تركيز مسجلة في هذه الفترة.'**
  String get analyticsNoFocusData;

  /// No description provided for @analyticsUnassignedProject.
  ///
  /// In ar, this message translates to:
  /// **'عام / بدون مشروع'**
  String get analyticsUnassignedProject;

  /// No description provided for @analyticsMinutesUnit.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} د'**
  String analyticsMinutesUnit(int minutes);

  /// No description provided for @syncSchemaOutdatedError.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تحديث التطبيق — إصدار المخطط على الخادم أحدث من هذا التطبيق.'**
  String get syncSchemaOutdatedError;

  /// No description provided for @settingsBackupSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'النسخ الاحتياطي والتشخيص'**
  String get settingsBackupSectionTitle;

  /// No description provided for @settingsCreateBackupButton.
  ///
  /// In ar, this message translates to:
  /// **'نسخة احتياطية محلية (JSON + SQLite)'**
  String get settingsCreateBackupButton;

  /// No description provided for @settingsBackupCreated.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ النسخة الاحتياطية في: {path}'**
  String settingsBackupCreated(String path);

  /// No description provided for @settingsDiagnosticsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تشخيص المزامنة والقاعدة (Diagnostics)'**
  String get settingsDiagnosticsTitle;

  /// No description provided for @settingsDiagnosticsDbSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم قاعدة Drift: {size}'**
  String settingsDiagnosticsDbSize(String size);

  /// No description provided for @settingsDiagnosticsStaleWarning.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه: مرّت 5 أيام أو أكثر بدون مزامنة!'**
  String get settingsDiagnosticsStaleWarning;

  /// No description provided for @searchTitle.
  ///
  /// In ar, this message translates to:
  /// **'بحث في المهام والملاحظات'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في العناوين، الملاحظات، أو #الوسوم...'**
  String get searchHint;

  /// No description provided for @searchEmptyPrompt.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة للبحث في مهامك وملاحظاتك وصندوق الوارد.'**
  String get searchEmptyPrompt;

  /// No description provided for @searchNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج مطابقة.'**
  String get searchNoResults;

  /// No description provided for @compactModeTimerTab.
  ///
  /// In ar, this message translates to:
  /// **'المؤقت'**
  String get compactModeTimerTab;

  /// No description provided for @compactModeTasksTab.
  ///
  /// In ar, this message translates to:
  /// **'المهام'**
  String get compactModeTasksTab;

  /// No description provided for @timerSessionSavedSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ جلسة التركيز'**
  String get timerSessionSavedSnackbar;

  /// No description provided for @timerDiscardConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء جلسة التركيز؟'**
  String get timerDiscardConfirmTitle;

  /// No description provided for @timerDiscardConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف الوقت المنقضي لهذه الجلسة دون حفظه.'**
  String get timerDiscardConfirmBody;

  /// No description provided for @timerManualPickTimeButton.
  ///
  /// In ar, this message translates to:
  /// **'تغيير وقت البداية'**
  String get timerManualPickTimeButton;

  /// No description provided for @timerMinutesInputLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدقائق'**
  String get timerMinutesInputLabel;

  /// No description provided for @todayRescheduleLabel.
  ///
  /// In ar, this message translates to:
  /// **'إعادة جدولة'**
  String get todayRescheduleLabel;

  /// No description provided for @todayRescheduleToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get todayRescheduleToday;

  /// No description provided for @todayRescheduleTomorrow.
  ///
  /// In ar, this message translates to:
  /// **'غداً'**
  String get todayRescheduleTomorrow;

  /// No description provided for @todayRescheduleNextWeek.
  ///
  /// In ar, this message translates to:
  /// **'بعد 7 أيام'**
  String get todayRescheduleNextWeek;

  /// No description provided for @todayReschedulePickDate.
  ///
  /// In ar, this message translates to:
  /// **'اختيار تاريخ'**
  String get todayReschedulePickDate;

  /// No description provided for @analyticsPeriodWasteSummary.
  ///
  /// In ar, this message translates to:
  /// **'الوقت المهدر في الفترة: {minutes} دقيقة'**
  String analyticsPeriodWasteSummary(int minutes);

  /// No description provided for @analyticsHoursMinutesUnit.
  ///
  /// In ar, this message translates to:
  /// **'{hours} س {minutes} د'**
  String analyticsHoursMinutesUnit(int hours, int minutes);

  /// No description provided for @analyticsLegendCompleted.
  ///
  /// In ar, this message translates to:
  /// **'الإنجاز'**
  String get analyticsLegendCompleted;

  /// No description provided for @analyticsLegendOffDay.
  ///
  /// In ar, this message translates to:
  /// **'يوم إجازة'**
  String get analyticsLegendOffDay;

  /// No description provided for @analyticsHeatmapLegendLow.
  ///
  /// In ar, this message translates to:
  /// **'أقل'**
  String get analyticsHeatmapLegendLow;

  /// No description provided for @analyticsHeatmapLegendHigh.
  ///
  /// In ar, this message translates to:
  /// **'أكثر'**
  String get analyticsHeatmapLegendHigh;

  /// No description provided for @settingsPomodoroSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المؤقت (Pomodoro)'**
  String get settingsPomodoroSectionTitle;

  /// No description provided for @settingsPomodoroFocusMin.
  ///
  /// In ar, this message translates to:
  /// **'مدة التركيز الافتراضية (دقائق)'**
  String get settingsPomodoroFocusMin;

  /// No description provided for @settingsShortBreakMin.
  ///
  /// In ar, this message translates to:
  /// **'الاستراحة القصيرة (دقائق)'**
  String get settingsShortBreakMin;

  /// No description provided for @settingsLongBreakMin.
  ///
  /// In ar, this message translates to:
  /// **'الاستراحة الطويلة (دقائق)'**
  String get settingsLongBreakMin;

  /// No description provided for @settingsAutoStartBreak.
  ///
  /// In ar, this message translates to:
  /// **'بدء الاستراحة تلقائياً'**
  String get settingsAutoStartBreak;

  /// No description provided for @settingsAutoStartPomodoro.
  ///
  /// In ar, this message translates to:
  /// **'بدء جلسة التركيز تلقائياً'**
  String get settingsAutoStartPomodoro;

  /// No description provided for @settingsDisableBreaks.
  ///
  /// In ar, this message translates to:
  /// **'تعطيل الاستراحات'**
  String get settingsDisableBreaks;

  /// No description provided for @todayMoveOldOverdueButton.
  ///
  /// In ar, this message translates to:
  /// **'نقل الأقدم من 7 أيام للوارد'**
  String get todayMoveOldOverdueButton;

  /// No description provided for @todayMoveOldOverdueDone.
  ///
  /// In ar, this message translates to:
  /// **'تم نقل {count} مهام متأخرة قديمة إلى صندوق الوارد'**
  String todayMoveOldOverdueDone(int count);

  /// No description provided for @syncBannerSyncNow.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة الآن'**
  String get syncBannerSyncNow;

  /// No description provided for @syncTooltipSynced.
  ///
  /// In ar, this message translates to:
  /// **'تمت المزامنة السحابية'**
  String get syncTooltipSynced;

  /// No description provided for @syncTooltipPending.
  ///
  /// In ar, this message translates to:
  /// **'{count} تغييرات بانتظار المزامنة'**
  String syncTooltipPending(int count);

  /// No description provided for @syncTooltipSyncing.
  ///
  /// In ar, this message translates to:
  /// **'جاري المزامنة...'**
  String get syncTooltipSyncing;

  /// No description provided for @syncTooltipError.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت المزامنة — اضغط للمحاولة'**
  String get syncTooltipError;

  /// No description provided for @hubEventsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأحداث والمواعيد'**
  String get hubEventsTitle;

  /// No description provided for @hubEventsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'المحاضرات والاختبارات والمواعيد الثابتة (لا تدخل في نسبة المهام)'**
  String get hubEventsSubtitle;

  /// No description provided for @eventsScreenTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأحداث والمواعيد'**
  String get eventsScreenTitle;

  /// No description provided for @eventsAddButton.
  ///
  /// In ar, this message translates to:
  /// **'حدث جديد'**
  String get eventsAddButton;

  /// No description provided for @eventsEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الحدث'**
  String get eventsEditTitle;

  /// No description provided for @eventsTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'العنوان (مثل: محاضرة تشريح)'**
  String get eventsTitleHint;

  /// No description provided for @eventsStartDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ البداية'**
  String get eventsStartDateLabel;

  /// No description provided for @eventsEndDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ النهاية (اختياري)'**
  String get eventsEndDateLabel;

  /// No description provided for @eventsNoEndDate.
  ///
  /// In ar, this message translates to:
  /// **'يوم واحد / مفتوح'**
  String get eventsNoEndDate;

  /// No description provided for @eventsStartTimeLabel.
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get eventsStartTimeLabel;

  /// No description provided for @eventsEndTimeLabel.
  ///
  /// In ar, this message translates to:
  /// **'إلى'**
  String get eventsEndTimeLabel;

  /// No description provided for @eventsRepeatDaysLabel.
  ///
  /// In ar, this message translates to:
  /// **'تكرار أسبوعياً في (اختياري)'**
  String get eventsRepeatDaysLabel;

  /// No description provided for @eventsNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'المكان أو ملاحظات (اختياري)'**
  String get eventsNoteHint;

  /// No description provided for @eventsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أحداث أو مواعيد مجدولة بعد'**
  String get eventsEmptyTitle;

  /// No description provided for @eventsEmptySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تظهر المواعيد الثابتة هنا وفي شريط اليوم دون التأثير على نسبة إنجاز مهامك.'**
  String get eventsEmptySubtitle;

  /// No description provided for @eventsDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف هذا الحدث؟'**
  String get eventsDeleteConfirm;

  /// No description provided for @todayEventsBarTitle.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد اليوم ({count})'**
  String todayEventsBarTitle(int count);

  /// No description provided for @settingsLongBreakInterval.
  ///
  /// In ar, this message translates to:
  /// **'عدد الجلسات قبل الاستراحة الطويلة'**
  String get settingsLongBreakInterval;

  /// No description provided for @settingsEndingSoonAlert.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه قرب الانتهاء (دقائق قبل النهاية)'**
  String get settingsEndingSoonAlert;

  /// No description provided for @timerPhaseShortBreak.
  ///
  /// In ar, this message translates to:
  /// **'استراحة قصيرة'**
  String get timerPhaseShortBreak;

  /// No description provided for @timerPhaseLongBreak.
  ///
  /// In ar, this message translates to:
  /// **'استراحة طويلة'**
  String get timerPhaseLongBreak;

  /// No description provided for @timerStartBreakButton.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الاستراحة ({minutes} د)'**
  String timerStartBreakButton(int minutes);

  /// No description provided for @timerSkipBreakButton.
  ///
  /// In ar, this message translates to:
  /// **'تخطي الاستراحة'**
  String get timerSkipBreakButton;

  /// No description provided for @timerExtendFiveMinButton.
  ///
  /// In ar, this message translates to:
  /// **'+5 دقائق'**
  String get timerExtendFiveMinButton;

  /// No description provided for @timerEndingSoonSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'أوشكت الجلسة على الانتهاء'**
  String get timerEndingSoonSnackbar;

  /// No description provided for @timerBackgroundTitle.
  ///
  /// In ar, this message translates to:
  /// **'خلفية المؤقت'**
  String get timerBackgroundTitle;

  /// No description provided for @timerBgNone.
  ///
  /// In ar, this message translates to:
  /// **'افتراضي الثيم'**
  String get timerBgNone;

  /// No description provided for @timerBgSereneDawn.
  ///
  /// In ar, this message translates to:
  /// **'أفق الفجر'**
  String get timerBgSereneDawn;

  /// No description provided for @timerBgEmeraldMist.
  ///
  /// In ar, this message translates to:
  /// **'ضباب الغابة'**
  String get timerBgEmeraldMist;

  /// No description provided for @timerBgNightSky.
  ///
  /// In ar, this message translates to:
  /// **'سماء الليل'**
  String get timerBgNightSky;

  /// No description provided for @timerBgWarmSand.
  ///
  /// In ar, this message translates to:
  /// **'رمال هادئة'**
  String get timerBgWarmSand;

  /// No description provided for @timerBgInkMinimal.
  ///
  /// In ar, this message translates to:
  /// **'حِبر هادئ'**
  String get timerBgInkMinimal;

  /// No description provided for @timerBgPickPhoto.
  ///
  /// In ar, this message translates to:
  /// **'اختيار صورة من الجهاز'**
  String get timerBgPickPhoto;

  /// No description provided for @timerBgLocalOnlyHint.
  ///
  /// In ar, this message translates to:
  /// **'تُحفظ محلياً على هذا الجهاز فقط'**
  String get timerBgLocalOnlyHint;

  /// No description provided for @timerWhiteNoiseTitle.
  ///
  /// In ar, this message translates to:
  /// **'الضوضاء البيضاء'**
  String get timerWhiteNoiseTitle;

  /// No description provided for @timerNoiseOff.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get timerNoiseOff;

  /// No description provided for @timerNoiseRain.
  ///
  /// In ar, this message translates to:
  /// **'مطر هادئ'**
  String get timerNoiseRain;

  /// No description provided for @timerNoiseWind.
  ///
  /// In ar, this message translates to:
  /// **'نسيم الغابة'**
  String get timerNoiseWind;

  /// No description provided for @timerNoiseBrown.
  ///
  /// In ar, this message translates to:
  /// **'طنين التركيز العميق'**
  String get timerNoiseBrown;

  /// No description provided for @timerNoiseCafe.
  ///
  /// In ar, this message translates to:
  /// **'أجواء هادئة'**
  String get timerNoiseCafe;

  /// No description provided for @timerNoiseVolumeLabel.
  ///
  /// In ar, this message translates to:
  /// **'مستوى الصوت'**
  String get timerNoiseVolumeLabel;

  /// No description provided for @analyticsGanttTitle.
  ///
  /// In ar, this message translates to:
  /// **'المخطط الزمني الموحد (التركيز والتضييع)'**
  String get analyticsGanttTitle;

  /// No description provided for @analyticsGanttEmpty.
  ///
  /// In ar, this message translates to:
  /// **'سجّل جلسات تركيز أو تضييع وقت في هذه الفترة لعرض المخطط الزمني.'**
  String get analyticsGanttEmpty;

  /// No description provided for @analyticsGanttFocusLegend.
  ///
  /// In ar, this message translates to:
  /// **'تركيز (مُجمّع)'**
  String get analyticsGanttFocusLegend;

  /// No description provided for @analyticsGanttWasteLegend.
  ///
  /// In ar, this message translates to:
  /// **'وقت مهدر'**
  String get analyticsGanttWasteLegend;

  /// No description provided for @analyticsEstimationTitle.
  ///
  /// In ar, this message translates to:
  /// **'دقة التقدير لكل مشروع'**
  String get analyticsEstimationTitle;

  /// No description provided for @analyticsEstimationEmpty.
  ///
  /// In ar, this message translates to:
  /// **'أضف تقديراً زمنياً لمهام المشاريع ثم ركّز لقياس دقة التقدير.'**
  String get analyticsEstimationEmpty;

  /// No description provided for @analyticsEstimationDetail.
  ///
  /// In ar, this message translates to:
  /// **'المقدر {est} د · الفعلي {actual} د'**
  String analyticsEstimationDetail(int est, int actual);

  /// No description provided for @challengesSuggestedScoreLabel.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح مبدئي حسب التزام اليوم: {score}/10'**
  String challengesSuggestedScoreLabel(int score);

  /// No description provided for @challengesApplySuggestion.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد'**
  String get challengesApplySuggestion;

  /// No description provided for @settingsExportCsvButton.
  ///
  /// In ar, this message translates to:
  /// **'تصدير نسخة CSV أسبوعية'**
  String get settingsExportCsvButton;

  /// No description provided for @settingsCsvExported.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ ملف CSV والنسخة الاحتياطية في: {path}'**
  String settingsCsvExported(String path);

  /// No description provided for @settingsAutoWeeklyBackupNote.
  ///
  /// In ar, this message translates to:
  /// **'النسخ الاحتياطي الأسبوعي التلقائي مفعّل (JSON + CSV، يحتفظ بآخر 5 نسخ)'**
  String get settingsAutoWeeklyBackupNote;

  /// No description provided for @migrationBackupFailedTitle.
  ///
  /// In ar, this message translates to:
  /// **'يلزم نسخ احتياطي قبل التحديث'**
  String get migrationBackupFailedTitle;

  /// No description provided for @migrationBackupFailedBody.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ نسخة احتياطية محلية قبل ترقية قاعدة البيانات. تم إيقاف فتح القاعدة مؤقتاً لحماية بياناتك.\n\nالتفاصيل: {error}'**
  String migrationBackupFailedBody(String error);

  /// No description provided for @retryAction.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retryAction;

  /// No description provided for @navPlanning.
  ///
  /// In ar, this message translates to:
  /// **'التخطيط'**
  String get navPlanning;

  /// No description provided for @navFocus.
  ///
  /// In ar, this message translates to:
  /// **'التركيز'**
  String get navFocus;

  /// No description provided for @navGoals.
  ///
  /// In ar, this message translates to:
  /// **'الأهداف'**
  String get navGoals;

  /// No description provided for @todayTopPrioritiesTitle.
  ///
  /// In ar, this message translates to:
  /// **'أهم ١–٣ مهام'**
  String get todayTopPrioritiesTitle;

  /// No description provided for @todayTopPriorityPinTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تثبيت ضمن أهم ٣ مهام'**
  String get todayTopPriorityPinTooltip;

  /// No description provided for @todayTopPriorityUnpinTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إزالة من أهم ٣ مهام'**
  String get todayTopPriorityUnpinTooltip;

  /// No description provided for @todayTopPriorityMaxSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'يمكن تثبيت ٣ مهام كحد أقصى في الأهم اليوم'**
  String get todayTopPriorityMaxSnackbar;

  /// No description provided for @planningScheduleTab.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع والوارد'**
  String get planningScheduleTab;

  /// No description provided for @planningSomedayTab.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get planningSomedayTab;

  /// No description provided for @planningRoutinesTab.
  ///
  /// In ar, this message translates to:
  /// **'المتكررة والمواعيد'**
  String get planningRoutinesTab;

  /// No description provided for @planningUnplannedSection.
  ///
  /// In ar, this message translates to:
  /// **'غير مخطط'**
  String get planningUnplannedSection;

  /// No description provided for @planningThisWeekHeader.
  ///
  /// In ar, this message translates to:
  /// **'هذا الأسبوع'**
  String get planningThisWeekHeader;

  /// No description provided for @planningThisWeekEmptyCompact.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مهام مجدولة لهذا الأسبوع بعد'**
  String get planningThisWeekEmptyCompact;

  /// No description provided for @planningInboxEmptyCompact.
  ///
  /// In ar, this message translates to:
  /// **'صندوق الوارد فارغ'**
  String get planningInboxEmptyCompact;

  /// No description provided for @planningSomedayEmpty.
  ///
  /// In ar, this message translates to:
  /// **'قائمة لاحقاً فارغة — أضف أفكاراً مؤجلة من الإضافة السريعة'**
  String get planningSomedayEmpty;

  /// No description provided for @goalsProjectsTab.
  ///
  /// In ar, this message translates to:
  /// **'المشاريع'**
  String get goalsProjectsTab;

  /// No description provided for @goalsChallengesTab.
  ///
  /// In ar, this message translates to:
  /// **'التحديات'**
  String get goalsChallengesTab;

  /// No description provided for @quickAddTypeTask.
  ///
  /// In ar, this message translates to:
  /// **'مهمة'**
  String get quickAddTypeTask;

  /// No description provided for @quickAddTypeEvent.
  ///
  /// In ar, this message translates to:
  /// **'موعد'**
  String get quickAddTypeEvent;

  /// No description provided for @quickAddTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي تريد إنجازه؟'**
  String get quickAddTitleHint;

  /// No description provided for @quickAddDestToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get quickAddDestToday;

  /// No description provided for @quickAddDestTomorrow.
  ///
  /// In ar, this message translates to:
  /// **'غداً'**
  String get quickAddDestTomorrow;

  /// No description provided for @quickAddDestThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'هذا الأسبوع'**
  String get quickAddDestThisWeek;

  /// No description provided for @quickAddDestInbox.
  ///
  /// In ar, this message translates to:
  /// **'الوارد'**
  String get quickAddDestInbox;

  /// No description provided for @quickAddDestSomeday.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get quickAddDestSomeday;

  /// No description provided for @quickAddDestPickDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ محدد'**
  String get quickAddDestPickDate;

  /// No description provided for @quickAddSavedSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ بنجاح'**
  String get quickAddSavedSnackbar;

  /// No description provided for @quickMoveTooltip.
  ///
  /// In ar, this message translates to:
  /// **'نقل سريع'**
  String get quickMoveTooltip;

  /// No description provided for @quickMovedSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'تم النقل إلى {dest}'**
  String quickMovedSnackbar(String dest);

  /// No description provided for @analyticsFocusSummaryGroup.
  ///
  /// In ar, this message translates to:
  /// **'ملخص التركيز والأداء'**
  String get analyticsFocusSummaryGroup;

  /// No description provided for @analyticsEmptyOverview.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بإغلاق يومك أو تسجيل جلسة تركيز لتظهر إحصائيات الفترة'**
  String get analyticsEmptyOverview;

  /// No description provided for @bucketThisWeekLabel.
  ///
  /// In ar, this message translates to:
  /// **'هذا الأسبوع'**
  String get bucketThisWeekLabel;

  /// No description provided for @bucketSomedayLabel.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get bucketSomedayLabel;

  /// No description provided for @bucketInboxLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوارد'**
  String get bucketInboxLabel;

  /// No description provided for @projectAddSubtaskHint.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مهمة فرعية'**
  String get projectAddSubtaskHint;

  /// No description provided for @closureStepLabel.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {step} من {total}'**
  String closureStepLabel(int step, int total);

  /// No description provided for @closureStep1Title.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة المتبقي'**
  String get closureStep1Title;

  /// No description provided for @closureStep2Title.
  ///
  /// In ar, this message translates to:
  /// **'التقييم والتحديات'**
  String get closureStep2Title;

  /// No description provided for @closureStep3Title.
  ///
  /// In ar, this message translates to:
  /// **'جهّز بكرة'**
  String get closureStep3Title;

  /// No description provided for @closureStep4Title.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد وتجميد اليوم'**
  String get closureStep4Title;

  /// No description provided for @closureProcrastinationBadge.
  ///
  /// In ar, this message translates to:
  /// **'تأجلت {count} مرات'**
  String closureProcrastinationBadge(int count);

  /// No description provided for @closureActionSplit.
  ///
  /// In ar, this message translates to:
  /// **'تقسيم'**
  String get closureActionSplit;

  /// No description provided for @closureActionSomeday.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get closureActionSomeday;

  /// No description provided for @closureActionDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get closureActionDelete;

  /// No description provided for @closureSplitTitle.
  ///
  /// In ar, this message translates to:
  /// **'قسّمها إلى مهام فرعية أصغر'**
  String get closureSplitTitle;

  /// No description provided for @closureSplitHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب مهمة فرعية في كل سطر...'**
  String get closureSplitHint;

  /// No description provided for @closurePrepareTomorrowEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مهام مجدولة للغد بعد — أضف مهمة سريعة.'**
  String get closurePrepareTomorrowEmpty;

  /// No description provided for @closureChallengesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تحديات نشطة لتقييمها اليوم.'**
  String get closureChallengesEmpty;

  /// No description provided for @closureFreezeSummary.
  ///
  /// In ar, this message translates to:
  /// **'حصيلة اليوم: {done}/{total} منجزة. الإغلاق يجمّد السجل التاريخي لليوم.'**
  String closureFreezeSummary(int done, int total);

  /// No description provided for @closureBackButton.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get closureBackButton;

  /// No description provided for @closureNextButton.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get closureNextButton;

  /// No description provided for @weeklyReviewBannerTitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الأسبوع'**
  String get weeklyReviewBannerTitle;

  /// No description provided for @weeklyReviewBannerSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'راجع حصيلة أسبوعك وحدّد تعديل الأسبوع القادم'**
  String get weeklyReviewBannerSubtitle;

  /// No description provided for @weeklyReviewAdjustmentLabel.
  ///
  /// In ar, this message translates to:
  /// **'ماذا ستغيّر الأسبوع القادم؟'**
  String get weeklyReviewAdjustmentLabel;

  /// No description provided for @weeklyReviewLeftoversTitle.
  ///
  /// In ar, this message translates to:
  /// **'متبقي من الأسبوع الماضي ({count})'**
  String weeklyReviewLeftoversTitle(int count);

  /// No description provided for @weeklyReviewSavedSnackbar.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ المراجعة الأسبوعية'**
  String get weeklyReviewSavedSnackbar;

  /// No description provided for @capacityBarLabel.
  ///
  /// In ar, this message translates to:
  /// **'المخطط {scheduledMin}د / المتاح {availableMin}د'**
  String capacityBarLabel(int scheduledMin, int availableMin);

  /// No description provided for @capacityOverbookedBadge.
  ///
  /// In ar, this message translates to:
  /// **'مكتظ — خفف المهام'**
  String get capacityOverbookedBadge;

  /// No description provided for @capacityOffDayLabel.
  ///
  /// In ar, this message translates to:
  /// **'يوم راحة — لا يوجد ضغط'**
  String get capacityOffDayLabel;

  /// No description provided for @capacityUnestimatedBadge.
  ///
  /// In ar, this message translates to:
  /// **'(+{count} بدون تقدير)'**
  String capacityUnestimatedBadge(int count);

  /// No description provided for @settingsCapacitySectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'سعة التركيز اليومية'**
  String get settingsCapacitySectionTitle;

  /// No description provided for @settingsDailyFocusBudgetLabel.
  ///
  /// In ar, this message translates to:
  /// **'سقف دقائق التركيز يومياً'**
  String get settingsDailyFocusBudgetLabel;

  /// No description provided for @settingsEffectiveHoursLabel.
  ///
  /// In ar, this message translates to:
  /// **'ساعات العمل الفعلية يومياً'**
  String get settingsEffectiveHoursLabel;

  /// No description provided for @settingsDefaultTaskEstimateLabel.
  ///
  /// In ar, this message translates to:
  /// **'التقدير الافتراضي للمهمة (د)'**
  String get settingsDefaultTaskEstimateLabel;

  /// No description provided for @planningViewLists.
  ///
  /// In ar, this message translates to:
  /// **'قوائم'**
  String get planningViewLists;

  /// No description provided for @planningViewGrid.
  ///
  /// In ar, this message translates to:
  /// **'شبكة'**
  String get planningViewGrid;

  /// No description provided for @planningDayTasksHeader.
  ///
  /// In ar, this message translates to:
  /// **'مهام اليوم ({count})'**
  String planningDayTasksHeader(int count);

  /// No description provided for @planningGridTapHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على أي ساعة لإضافة موعد'**
  String get planningGridTapHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

`

---

## lib/l10n/app_localizations_ar.dart
- **Path:** lib/l10n/app_localizations_ar.dart

`dart
// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'محاسبة النفس';

  @override
  String get navToday => 'اليوم';

  @override
  String get navChallenges => 'التحديات';

  @override
  String get navAnalytics => 'التحليل';

  @override
  String get navMore => 'المزيد';

  @override
  String get languageShortAr => 'AR';

  @override
  String get languageShortEn => 'EN';

  @override
  String get languageToggleTooltip => 'تبديل اللغة (عربي / إنجليزي)';

  @override
  String get themeModeToggleTooltip => 'تبديل الوضع الفاتح / الداكن';

  @override
  String get designLabBannerTitle => 'مختبر التصميم (Design Lab)';

  @override
  String get designLabBannerSubtitle =>
      'اختر من 8 اتجاهات بصرية على شاشة اليوم باللغتين والوضعين الفاتح والداكن';

  @override
  String get designLabSelectDirection => 'الاتجاه التصميمي';

  @override
  String get designLabLightMode => 'فاتح';

  @override
  String get designLabDarkMode => 'داكن';

  @override
  String get designLabFontLabel => 'الخط';

  @override
  String get designLabDensityLabel => 'الكثافة';

  @override
  String get designLabRadiusLabel => 'الزوايا';

  @override
  String get designLabStyleLabel => 'الطابع';

  @override
  String get designLabPreviewOnlyNotice =>
      'معاينة المرحلة 1 — بيانات تجريبية لاختيار التصميم';

  @override
  String get designLabOpenSettings => 'الإعدادات والأساس';

  @override
  String get designLabHidePanel => 'طي شريط المختبر';

  @override
  String get designLabShowPanel => 'عرض شريط المختبر';

  @override
  String get dir1Name => '١. السكينة الورقية';

  @override
  String get dir1Tagline => 'دافئ · هادئ · ورق ومِداد';

  @override
  String get dir2Name => '٢. واحة التركيز';

  @override
  String get dir2Tagline => 'أخضر زمردي · متزن · مريح للعين';

  @override
  String get dir3Name => '٣. الأفق الحاد';

  @override
  String get dir3Tagline => 'هندسي · أزرق صافي · عالي الوضوح';

  @override
  String get dir4Name => '٤. الليل الحِبري';

  @override
  String get dir4Tagline => 'تباين عميق · لمسات كهرمانية · مركّز';

  @override
  String get dir5Name => '٥. النبض الرياضي';

  @override
  String get dir5Tagline => 'حيوي · مؤشرات جريئة · طاقة إنجاز';

  @override
  String get dir6Name => '٦. الطين والحجر';

  @override
  String get dir6Tagline => 'ترابي ناعم · بطاقات مستديرة · عضوي';

  @override
  String get dir7Name => '٧. الدفتر المدمج';

  @override
  String get dir7Tagline => 'كثافة عالية · سطور واضحة · عملي للديسكتوب';

  @override
  String get dir8Name => '٨. الزمرد والذهب';

  @override
  String get dir8Tagline => 'كلاسيكي حديث · تدرج هادئ · وقور';

  @override
  String get todayHeaderDateSample => 'الجمعة، ١١ ديسمبر ٢٠٢٦';

  @override
  String get todayHeaderHijriSample => '١ رجب ١٤٤٨ هـ';

  @override
  String todayStreakLabel(int count) {
    return '$count يوم متواصل';
  }

  @override
  String get todayProgressRingLabel => 'نسبة الإنجاز';

  @override
  String todayTasksSummary(int done, int total) {
    return '$done من $total مهام';
  }

  @override
  String get todayQuickScoresTitle => 'مؤشرات اليوم';

  @override
  String get todayProductivityLabel => 'الإنتاجية';

  @override
  String get todayAntiWasteLabel => 'حفظ الوقت';

  @override
  String get todayHighlightLabel => 'أحسن حاجة النهارده';

  @override
  String get todayHighlightSample =>
      'أنهيت تلخيص فصل الخوارزميات دون فتح تليجرام أثناء الجلسة.';

  @override
  String get todayTasksSectionTitle => 'مهام اليوم';

  @override
  String get todayAddTaskButton => 'مهمة جديدة';

  @override
  String get todayWastedTimeButton => 'ضيّعت وقت';

  @override
  String get todayCloseDayButton => 'إغلاق اليوم';

  @override
  String get todayStartPomodoro => 'ابدأ بومودورو';

  @override
  String get todayRecurringBadge => 'متكررة';

  @override
  String get todayCarriedOverBadge => 'مرحّلة من أمس';

  @override
  String todaySubtasksProgress(int done, int total) {
    return '$done/$total فرعية';
  }

  @override
  String get sampleTask1Title => 'أذكار الصباح وورد القرآن';

  @override
  String get sampleTask2Title => 'مذاكرة مادة الشبكات — الفصل الرابع';

  @override
  String get sampleTask2Sub1 => 'قراءة الملخص وحل أسئلة الفهم';

  @override
  String get sampleTask2Sub2 => 'تطبيق عملي على بروتوكول TCP';

  @override
  String get sampleTask2Sub3 => 'مراجعة البطاقات السريعة';

  @override
  String get sampleTask3Title => 'مراجعة مسألة برمجية من أمس';

  @override
  String get sampleTask4Title => 'ترتيب خطة الغد قبل النوم';

  @override
  String get todayNotesTitle => 'ملاحظات اليوم المرقّمة';

  @override
  String get todayInsertTimeButton => 'إدراج الوقت';

  @override
  String get todayAutoSavedLabel => 'محفوظ تلقائياً';

  @override
  String get todayNotesHint =>
      'اكتب ملاحظاتك هنا... يتم الترقيم تلقائياً مع كل سطر جديد (مثال: 1. ...)';

  @override
  String get sampleNotesContent =>
      '1. [09:10 AM] بدأت جلسة المذاكرة الأولى بصفاء ذهن.\n2. [11:25 AM] لاحظت تشتتاً سريعاً نحو #تليجرام وتم تداركه بعد 10 دقائق.\n3. [04:15 PM] إغلاق إشعارات الهاتف ضاعف التركيز.';

  @override
  String todayTimeWasteSummary(int minutes) {
    return 'الوقت المهدر اليوم: $minutes دقيقة';
  }

  @override
  String get todayTimeWasteSampleReason => 'تليجرام · 15 د';

  @override
  String get todayOffDayBadge => 'يوم إجازة';

  @override
  String get todayMarkOffDay => 'تحويل ليوم إجازة';

  @override
  String get todayResumeNormalDay => 'العودة ليوم عادي';

  @override
  String get todayOffDayBanner =>
      'اليوم مسجّل كإجازة — لا يكسر الأيام المتواصلة ويُستثنى من النسب.';

  @override
  String get todayEmptyTasksTitle => 'ما عندك مهام اليوم بعد';

  @override
  String get todayEmptyTasksSubtitle =>
      'أضف أول مهمة ليومك أو أنشئ مهام متكررة تظهر تلقائياً.';

  @override
  String todayCarryoverBannerTitle(int count, String date) {
    return 'لديك $count مهام غير منجزة من يوم $date';
  }

  @override
  String get todayCarryoverButton => 'ترحيل لليوم';

  @override
  String todayCarryoverDone(int count, String date) {
    return 'تم ترحيل $count مهام إلى $date';
  }

  @override
  String get todayCarryoverSingleAction => 'ترحيل للغد';

  @override
  String get todayCarryoverSingleDone => 'تم ترحيل المهمة إلى الغد';

  @override
  String get todayCarryoverAlreadyExists => 'المهمة مرحّلة بالفعل لهذا اليوم';

  @override
  String get todayDeleteTaskTooltip => 'حذف المهمة';

  @override
  String get todayAddSubtaskTooltip => 'إضافة مهمة فرعية';

  @override
  String get todayTaskDeleted => 'تم حذف المهمة';

  @override
  String get todayAddTaskDialogTitle => 'مهمة جديدة لليوم';

  @override
  String get todayAddSubtaskDialogTitle => 'مهمة فرعية جديدة';

  @override
  String get todayTaskTitleHint => 'مثال: مراجعة الفصل الخامس...';

  @override
  String get saveAction => 'حفظ';

  @override
  String get cancelAction => 'إلغاء';

  @override
  String get addAction => 'إضافة';

  @override
  String get todayQuickCaptureButton => 'كتابة سريعة';

  @override
  String get todayQuickCaptureTitle => 'التقاط ملاحظة سريعة';

  @override
  String get todayQuickCaptureHint =>
      'تُضاف فوراً كسطر مرقّم في نهاية ملاحظات اليوم...';

  @override
  String get todayQuickCaptureSaved => 'تمت إضافة السطر إلى ملاحظات اليوم';

  @override
  String get todayNotesSavingLabel => 'جارٍ الحفظ...';

  @override
  String get todayNotesTagsTitle => 'الوسوم المستخرجة:';

  @override
  String get todayNotRatedYet => 'غير مقيّم';

  @override
  String get todayWastedTimeSheetTitle => 'تسجيل تضييع وقت';

  @override
  String get todayWastedTimeReasonLabel => 'السبب';

  @override
  String get todayWastedTimeMinutesLabel => 'المدة (بالدقائق)';

  @override
  String get todayWastedTimeNoteHint => 'ملاحظة سريعة (اختياري)';

  @override
  String todayWastedTimeSaved(int minutes) {
    return 'تم تسجيل $minutes دقيقة — تدارك ما تبقى من يومك';
  }

  @override
  String get todayWastedTimeLogListTitle => 'سجل التشتت اليوم';

  @override
  String get todayWastedTimeDeleted => 'تم حذف السجل';

  @override
  String get wasteReasonTelegram => 'تليجرام';

  @override
  String get wasteReasonWhatsapp => 'واتساب';

  @override
  String get wasteReasonYoutube => 'يوتيوب';

  @override
  String get wasteReasonSocial => 'تصفح عشوائي';

  @override
  String get wasteReasonDaydreaming => 'سرحان';

  @override
  String get wasteReasonOther => 'أخرى';

  @override
  String get closeDayTitle => 'إغلاق اليوم والمحاسبة';

  @override
  String get closeDayProductivityPrompt => 'درجة الإنتاجية (0 – 10)';

  @override
  String get closeDayAntiWastePrompt => 'عدم تضييع الوقت (0 – 10)';

  @override
  String get closeDayHighlightHint => 'أحسن حاجة النهارده (اختياري)...';

  @override
  String get closeDayOffDaySwitch => 'احتساب اليوم كإجازة / مرض (Off Day)';

  @override
  String get closeDayCarryoverTomorrowSwitch =>
      'ترحيل المهام غير المنجزة إلى الغد تلقائياً';

  @override
  String get closeDaySaveButton => 'حفظ وإغلاق اليوم';

  @override
  String get closeDaySavedSnackbar => 'تم حفظ تقييم اليوم بنجاح';

  @override
  String get absenceDialogTitle => 'أهلاً بعودتك';

  @override
  String absenceDialogBody(int days) {
    return 'غبت $days أيام. تحسبهم إجازة (Off Days) أم تقصير؟';
  }

  @override
  String get absenceMarkOffButton => 'احتسابها إجازة (Off Days)';

  @override
  String get absenceMarkMissedButton => 'احتسابها تقصير';

  @override
  String get absenceResolvedOff => 'تم تسجيل الأيام الفائتة كإجازة';

  @override
  String get absenceResolvedMissed =>
      'تم تسجيل الأيام الفائتة وتوليد مهامها المتكررة';

  @override
  String get recurringTitle => 'المهام المتكررة';

  @override
  String get recurringEmptyTitle => 'لا توجد مهام متكررة بعد';

  @override
  String get recurringEmptySubtitle =>
      'أضف مهامك اليومية الثابتة (ورد، أذكار، مراجعة) لتظهر تلقائياً في أيامها المحددة.';

  @override
  String get recurringAddButton => 'مهمة متكررة جديدة';

  @override
  String get recurringDialogTitle => 'إنشاء مهمة متكررة';

  @override
  String get recurringTitleHint => 'عنوان المهمة المتكررة';

  @override
  String get recurringDaysLabel => 'أيام التكرار';

  @override
  String get recurringSubtasksLabel => 'مهام فرعية (مستوى واحد - اختياري)';

  @override
  String get recurringAddSubtaskHint => 'اكتب خطوة فرعية...';

  @override
  String get recurringAddSubtaskButton => 'إضافة خطوة';

  @override
  String get recurringDeleted => 'تم حذف المهمة المتكررة';

  @override
  String get recurringEveryDayLabel => 'يومياً';

  @override
  String get weekdayShortMon => 'إث';

  @override
  String get weekdayShortTue => 'ثل';

  @override
  String get weekdayShortWed => 'أر';

  @override
  String get weekdayShortThu => 'خم';

  @override
  String get weekdayShortFri => 'جم';

  @override
  String get weekdayShortSat => 'سب';

  @override
  String get weekdayShortSun => 'أح';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguageSection => 'اللغة والاتجاه';

  @override
  String get settingsLanguageArabic => 'العربية (RTL)';

  @override
  String get settingsLanguageEnglish => 'English (LTR)';

  @override
  String get settingsAppearanceSection => 'المظهر والثيم';

  @override
  String get settingsDesignThemeSection => 'السمة البصرية (8 اتجاهات)';

  @override
  String get settingsDayDefaultsSection => 'إعدادات اليوم والمحاسبة';

  @override
  String get settingsDayCutoffLabel => 'ساعة بداية اليوم الجديد';

  @override
  String settingsDayCutoffHelper(int hour) {
    return 'السجلات المنشأة قبل الساعة $hour:00 تُحسب لليوم السابق (تطبّق على السجلات الجديدة فقط).';
  }

  @override
  String get settingsRecurringManageButton => 'إدارة المهام المتكررة';

  @override
  String get settingsThemeSystem => 'حسب النظام';

  @override
  String get settingsThemeLight => 'الوضع الفاتح';

  @override
  String get settingsThemeDark => 'الوضع الداكن';

  @override
  String get settingsFoundationSection => 'حالة الأساس التقني';

  @override
  String get settingsDriftStatusTitle =>
      'قاعدة البيانات المحلية (Drift / SQLite)';

  @override
  String settingsDriftStatusReady(int count) {
    return 'جاهزة ومتصلة محلياً — $count جداول (التوقيتات UTC)';
  }

  @override
  String get settingsSupabaseStatusTitle => 'مزامنة Supabase و RLS';

  @override
  String get settingsSupabaseStatusPending =>
      'ملف الهجرة (SQL + RLS + Indexes) جاهز في المستودع بانتظار ربط المشروع';

  @override
  String get settingsAuthTitle => 'الحساب والمصادقة (Email + Password)';

  @override
  String get settingsAuthSubtitle =>
      'تُفعّل في المرحلة 3 بعد ربط Supabase — القراءة والكتابة تعمل محلياً من Drift';

  @override
  String get placeholderSectionTitle => 'قيد البناء في المراحل القادمة';

  @override
  String get placeholderChallengesBody =>
      'ستُبنى شاشة التحديات (Heatmap + Streak) في المرحلة 4.';

  @override
  String get placeholderAnalyticsBody =>
      'ستُبنى شاشة التحليل التراكمي (يومي/أسبوعي/شهري) في المرحلة 4.';

  @override
  String get snackbarLanguageChanged => 'تم تغيير اللغة فوراً';

  @override
  String get snackbarTaskToggled => 'تم تحديث حالة المهمة';

  @override
  String get snackbarDesignPreviewAction => 'تم الحفظ محلياً';

  @override
  String get undoAction => 'تراجع';

  @override
  String get pomodoroPhase2Notice =>
      'مؤقت Pomodoro يُفعّل في المرحلة القادمة (Phase 2 / الخطوة 5)';

  @override
  String get authSignInTitle => 'تسجيل الدخول للمزامنة';

  @override
  String get authSignUpTitle => 'إنشاء حساب جديد';

  @override
  String get authEmailLabel => 'البريد الإلكتروني';

  @override
  String get authPasswordLabel => 'كلمة المرور';

  @override
  String get authSignInButton => 'دخول';

  @override
  String get authSignUpButton => 'إنشاء حساب';

  @override
  String get authSwitchToSignUp => 'ليس لديك حساب؟ أنشئ حساباً';

  @override
  String get authSwitchToSignIn => 'لديك حساب بالفعل؟ سجّل الدخول';

  @override
  String get authSignOutButton => 'تسجيل الخروج';

  @override
  String authSignedInAs(String email) {
    return 'متصل بالحساب: $email';
  }

  @override
  String get authOfflineGuestMode =>
      'وضع محلي بدون حساب — بياناتك محفوظة على جهازك';

  @override
  String get authSignInToSyncButton => 'تسجيل الدخول / إنشاء حساب';

  @override
  String get authCheckEmailConfirmation =>
      'تم إنشاء الحساب — تأكد من بريدك الإلكتروني إذا كان التأكيد مفعلاً، أو سجّل الدخول.';

  @override
  String get syncSectionTitle => 'المزامنة السحابية (Supabase)';

  @override
  String get syncNowButton => 'مزامنة الآن';

  @override
  String get syncingLabel => 'جارٍ المزامنة...';

  @override
  String syncPendingCount(int count) {
    return 'تعديلات بانتظار الرفع: $count';
  }

  @override
  String syncLastSyncedLabel(String time) {
    return 'آخر مزامنة: $time';
  }

  @override
  String get syncNeverSyncedLabel => 'لم تتم المزامنة بعد';

  @override
  String get syncSuccessSnackbar => 'تمت المزامنة بنجاح';

  @override
  String syncErrorPrefix(String error) {
    return 'تعذرت المزامنة: $error';
  }

  @override
  String get settingsWeekStartLabel => 'بداية الأسبوع';

  @override
  String get weekdayFullMon => 'الإثنين';

  @override
  String get weekdayFullTue => 'الثلاثاء';

  @override
  String get weekdayFullWed => 'الأربعاء';

  @override
  String get weekdayFullThu => 'الخميس';

  @override
  String get weekdayFullFri => 'الجمعة';

  @override
  String get weekdayFullSat => 'السبت';

  @override
  String get weekdayFullSun => 'الأحد';

  @override
  String get onboardingStep1Title => 'أهلاً بك في محاسبة النفس';

  @override
  String get onboardingStep1Subtitle =>
      'حاسبوا أنفسكم قبل أن تحاسبوا — أداة يومية هادئة للمهام والملاحظات والمحاسبة.';

  @override
  String get onboardingContinueOffline => 'المتابعة محلياً بدون حساب حالياً';

  @override
  String get onboardingStep2Title => 'ضبط إيقاع يومك وأسبوعك';

  @override
  String get onboardingStep2Subtitle =>
      'اختر بداية الأسبوع وساعة بداية اليوم الجديد (يمكنك تعديلها لاحقاً من الإعدادات).';

  @override
  String get onboardingStep3Title => 'ابدأ بأول عادة وتحدٍّ (اختياري)';

  @override
  String get onboardingStep3Subtitle =>
      'أضف مهمة متكررة يومية أو تحدياً لتظهر مباشرة في يومك.';

  @override
  String get onboardingFirstRecurringHint =>
      'مهمة متكررة يومية (اختياري، مثل: أذكار الصباح)';

  @override
  String get onboardingFirstChallengeHint =>
      'أول تحدٍّ 30 يوماً (اختياري، مثل: بلا سوشيال أثناء المذاكرة)';

  @override
  String get onboardingNextButton => 'التالي';

  @override
  String get onboardingBackButton => 'السابق';

  @override
  String get onboardingFinishButton => 'ابدأ الآن';

  @override
  String get challengesEmptyTitle => 'لا توجد تحديات بعد';

  @override
  String get challengesEmptySubtitle =>
      'أنشئ تحدياً بمدة محددة وتابع التزامك يومياً من 0 إلى 10 مع خريطة الألوان والأيام المتواصلة.';

  @override
  String get challengesAddButton => 'تحدٍّ جديد';

  @override
  String get challengesDialogTitle => 'إنشاء تحدٍّ جديد';

  @override
  String get challengesTitleHint => 'مثال: الالتزام بـ 4 ساعات تركيز يومياً';

  @override
  String get challengesDurationDaysLabel => 'مدة التحدي (أيام)';

  @override
  String get challengesThresholdLabel => 'حد احتساب الأيام المتواصلة (0 – 10)';

  @override
  String challengesAverageLabel(String avg) {
    return 'المتوسط: $avg';
  }

  @override
  String get challengesExtendButton => 'تمديد (+7 أيام)';

  @override
  String get challengesExtendedSnackbar => 'تم تمديد التحدي 7 أيام إضافية';

  @override
  String challengesRateTodayTitle(String date) {
    return 'تقييم اليوم ($date)';
  }

  @override
  String get challengesLowScoreReasonHint =>
      'ما السبب وراء انخفاض التقييم اليوم؟ (اختياري)';

  @override
  String get challengesSaveRatingButton => 'حفظ التقييم';

  @override
  String get challengesRatingSaved => 'تم حفظ تقييم التحدي';

  @override
  String get challengesHeatmapTitle => 'خريطة الالتزام اليومي';

  @override
  String get challengesChartTitle => 'تغيّر الدرجة عبر الأيام';

  @override
  String get challengesDeleted => 'تم حذف التحدي';

  @override
  String get challengesActiveStatus => 'نشط';

  @override
  String get challengesPausedStatus => 'متوقف';

  @override
  String get analyticsPeriodToday => 'اليوم';

  @override
  String get analyticsPeriodWeek => 'الأسبوع';

  @override
  String get analyticsPeriodMonth => 'الشهر';

  @override
  String get analyticsPeriodCustom => 'فترة مخصصة';

  @override
  String get analyticsCumulativeCompletion => 'الإنجاز التراكمي';

  @override
  String get analyticsAvgProductivity => 'متوسط الإنتاجية';

  @override
  String get analyticsAvgAntiWaste => 'متوسط حفظ الوقت';

  @override
  String analyticsOffDaysExcluded(int count) {
    return 'أيام الإجازة المستثناة: $count';
  }

  @override
  String get analyticsDailyChartTitle => 'تقدم الأيام في الفترة';

  @override
  String get analyticsWasteSectionTitle => 'تحليل لصوص الوقت';

  @override
  String get analyticsPeakHourTitle => 'أخطر ساعة في يومك';

  @override
  String analyticsPeakHourValue(String hourLabel, int minutes) {
    return 'الساعة $hourLabel ($minutes د)';
  }

  @override
  String get analyticsNoWasteData =>
      'لا توجد دقائق مهدرة مسجلة في هذه الفترة — أحسنت!';

  @override
  String get analyticsYearlyHeatmapTitle => 'خريطة الإنتاجية (آخر 26 أسبوعاً)';

  @override
  String get analyticsSelectRangeTooltip => 'اختيار نطاق تواريخ';

  @override
  String get navHub => 'البوابة';

  @override
  String get navSearchTooltip => 'بحث';

  @override
  String get navSettingsTooltip => 'الإعدادات';

  @override
  String get todayStatRemaining => 'متبقٍ';

  @override
  String get todayStatCompleted => 'منجز';

  @override
  String get todayStatFocusTime => 'وقت التركيز';

  @override
  String get todayStatWasteTime => 'وقت التضييع';

  @override
  String todayNetFocusLabel(int percent) {
    return 'صافي التركيز: $percent%';
  }

  @override
  String get todayQuickAddHint => 'أضف مهمة لليوم...';

  @override
  String todayTasksCountAndEstimate(int count, int minutes) {
    return 'المهام ($count) · $minutes د مقدّرة';
  }

  @override
  String todayOverdueSectionTitle(int count) {
    return 'مهام متأخرة ($count)';
  }

  @override
  String todayHideCompleted(int count) {
    return 'إخفاء المنجزة ($count)';
  }

  @override
  String todayShowCompleted(int count) {
    return 'عرض المنجزة ($count)';
  }

  @override
  String get todayFrozenBanner =>
      'هذا اليوم مجمّد — لا يمكن تعديل مهامه أو تواريخها.';

  @override
  String get todayReopenDayButton => 'إعادة فتح اليوم';

  @override
  String get todayReopenWarningTitle => 'إعادة فتح يوم مجمّد';

  @override
  String get todayReopenWarningBody =>
      'تم إغلاق هذا اليوم سابقاً. إعادة فتحه خلال 48 ساعة ستسمح بتعديل المهام وإعادة حساب إحصائياته فوراً.';

  @override
  String get todayReopenSuccess => 'تمت إعادة فتح اليوم وتحديث الإحصائيات';

  @override
  String get todayFrozenErrorSnackbar =>
      'اليوم مجمّد — استخدم الترحيل لليوم لإنجاز المهام المتأخرة';

  @override
  String get todayEditTaskTitle => 'تعديل المهمة';

  @override
  String get todayEstimatedMinutesLabel => 'التقدير (د)';

  @override
  String get todayCustomPomodoroLabel => 'بومودورو (د)';

  @override
  String get todayPriorityLabel => 'الأولوية (للترتيب البصري فقط)';

  @override
  String get todayPriorityNone => 'عادية';

  @override
  String get todayPriorityLow => 'منخفضة';

  @override
  String get todayPriorityMedium => 'متوسطة';

  @override
  String get todayPriorityHigh => 'عالية';

  @override
  String get todayTaskNoteHint => 'ملاحظة على المهمة (حتى 2000 حرف)...';

  @override
  String get todayProjectLabel => 'المشروع / المادة';

  @override
  String get todayNoProject => 'بدون مشروع';

  @override
  String get todayCarrySingleToToday => 'ترحيل لليوم';

  @override
  String get hubTitle => 'البوابة';

  @override
  String get hubSmartListsTitle => 'القوائم الذكية';

  @override
  String get hubSmartToday => 'اليوم';

  @override
  String get hubSmartUpcoming => 'القادمة';

  @override
  String get hubSmartInbox => 'صندوق الوارد';

  @override
  String get hubSmartCompleted => 'المكتملة';

  @override
  String get hubRecurringTitle => 'المهام المتكررة';

  @override
  String get hubProjectsTitle => 'المشاريع ومواد المذاكرة';

  @override
  String get hubAddProjectButton => 'مشروع جديد';

  @override
  String get hubShowArchivedProjects => 'عرض المؤرشفة';

  @override
  String get hubProjectsEmpty =>
      'لا توجد مشاريع بعد — أضف مواد المذاكرة لتتبع ساعاتها.';

  @override
  String get hubProjectArchiveAction => 'أرشفة';

  @override
  String get hubProjectUnarchiveAction => 'إلغاء الأرشفة';

  @override
  String get hubProjectArchivedBadge => 'مؤرشف';

  @override
  String hubProjectStats(int incomplete, int estMin, int focusMin) {
    return '$incomplete متبقية · $estMin د مقدّرة · $focusMin د تركيز';
  }

  @override
  String get hubProjectNameHint => 'اسم المشروع أو المادة (مثل: الفارماكولوجي)';

  @override
  String get hubProjectColorLabel => 'اللون';

  @override
  String get hubProjectIconLabel => 'الأيقونة';

  @override
  String get inboxTitle => 'صندوق الوارد (Inbox)';

  @override
  String get inboxAddHint => '+ أضف فكرة أو مهمة غير مؤرخة...';

  @override
  String get inboxEmptyTitle => 'صندوق الوارد فارغ';

  @override
  String get inboxEmptySubtitle =>
      'أضف المهام غير المؤرخة هنا ثم جدولها إلى أي يوم عندما يحين وقتها.';

  @override
  String get inboxScheduleToDayAction => 'جدولة إلى يوم';

  @override
  String get inboxScheduleTodayAction => 'جدولة لليوم';

  @override
  String inboxScheduledSnackbar(String date) {
    return 'تمت جدولة المهمة إلى $date وأرشفتها من الـ Inbox';
  }

  @override
  String get upcomingEmpty => 'لا توجد مهام قادمة مجدولة.';

  @override
  String get completedEmpty => 'لا توجد مهام مكتملة بعد.';

  @override
  String get timerScreenTitle => 'مؤقت التركيز';

  @override
  String get timerSelectTaskPrompt => 'اختر مهمة...';

  @override
  String get timerStartFocus => 'ابدأ التركيز';

  @override
  String get timerPause => 'إيقاف مؤقت';

  @override
  String get timerResume => 'استئناف';

  @override
  String get timerFinishSave => 'إنهاء وحفظ';

  @override
  String get timerDiscard => 'إلغاء الجلسة';

  @override
  String get timerModeLabel => 'الوضع';

  @override
  String get timerModeCountdown => 'عدّ تنازلي';

  @override
  String get timerModeStopwatch => 'ساعة إيقاف';

  @override
  String get timerPresetsLabel => 'القوالب الجاهزة';

  @override
  String timerCustomDurationLabel(int minutes) {
    return 'مدة مخصصة ($minutes دقيقة)';
  }

  @override
  String get timerManualSessionButton => 'إضافة جلسة يدوية';

  @override
  String get timerManualSessionTitle => 'إضافة جلسة تركيز يدوياً';

  @override
  String get timerManualDurationMinutes => 'المدة (بالدقائق)';

  @override
  String get timerManualDateLabel => 'التاريخ';

  @override
  String timerManualSaved(int minutes) {
    return 'تم حفظ الجلسة اليدوية ($minutes دقيقة)';
  }

  @override
  String get timerSwitchTaskTitle => 'اختيار / تبديل المهمة';

  @override
  String get timerSwitchTaskNotice =>
      'تبديل المهمة الآن سيحفظ الجزء المنقضي ويبدأ جلسة متتالية للمهمة الجديدة.';

  @override
  String get timerFinishedTitle => 'أحسنت! اكتملت جلسة التركيز';

  @override
  String get timerStartAnother => 'ابدأ جلسة جديدة';

  @override
  String get timerCloseButton => 'إغلاق';

  @override
  String get timerMinimizeTooltip => 'تصغير المؤقت';

  @override
  String get timerPartialSaveTitle => 'حفظ الجلسة الجزئية';

  @override
  String timerPartialSaveBody(int minutes) {
    return 'تم احتساب $minutes دقيقة تركيز (لا تُحسب كبومودورو مكتمل). هل توقفك كان بسبب مقاطعة؟';
  }

  @override
  String get timerInterruptionReasonLabel =>
      'سبب المقاطعة (اختياري — يسجل في لصوص الوقت)';

  @override
  String get timerInterruptionSkip => 'حفظ بدون تسجيل تضييع';

  @override
  String get timerInterruptionSaveWithWaste => 'حفظ + تسجيل التضييع';

  @override
  String timerRecoveryBanner(int minutes) {
    return 'جلسة لم تكتمل ($minutes دقيقة) — ماذا تريد أن تفعل؟';
  }

  @override
  String timerRecoverySave(int minutes) {
    return 'احفظها بـ $minutes د';
  }

  @override
  String get timerRecoveryDiscard => 'ألغِها';

  @override
  String get analyticsFocusSummaryTitle => 'ملخص التركيز والمشاريع';

  @override
  String get analyticsTotalFocusHours => 'إجمالي التركيز';

  @override
  String analyticsCompletedPomodoros(int count) {
    return '$count بومودورو مكتمل';
  }

  @override
  String get analyticsNetFocusRatio => 'صافي التركيز';

  @override
  String get analyticsProjectDonutTitle => 'توزيع وقت المشاريع';

  @override
  String get analyticsNoFocusData => 'لا توجد جلسات تركيز مسجلة في هذه الفترة.';

  @override
  String get analyticsUnassignedProject => 'عام / بدون مشروع';

  @override
  String analyticsMinutesUnit(int minutes) {
    return '$minutes د';
  }

  @override
  String get syncSchemaOutdatedError =>
      'يرجى تحديث التطبيق — إصدار المخطط على الخادم أحدث من هذا التطبيق.';

  @override
  String get settingsBackupSectionTitle => 'النسخ الاحتياطي والتشخيص';

  @override
  String get settingsCreateBackupButton =>
      'نسخة احتياطية محلية (JSON + SQLite)';

  @override
  String settingsBackupCreated(String path) {
    return 'تم حفظ النسخة الاحتياطية في: $path';
  }

  @override
  String get settingsDiagnosticsTitle =>
      'تشخيص المزامنة والقاعدة (Diagnostics)';

  @override
  String settingsDiagnosticsDbSize(String size) {
    return 'حجم قاعدة Drift: $size';
  }

  @override
  String get settingsDiagnosticsStaleWarning =>
      'تنبيه: مرّت 5 أيام أو أكثر بدون مزامنة!';

  @override
  String get searchTitle => 'بحث في المهام والملاحظات';

  @override
  String get searchHint => 'ابحث في العناوين، الملاحظات، أو #الوسوم...';

  @override
  String get searchEmptyPrompt =>
      'اكتب كلمة للبحث في مهامك وملاحظاتك وصندوق الوارد.';

  @override
  String get searchNoResults => 'لا توجد نتائج مطابقة.';

  @override
  String get compactModeTimerTab => 'المؤقت';

  @override
  String get compactModeTasksTab => 'المهام';

  @override
  String get timerSessionSavedSnackbar => 'تم حفظ جلسة التركيز';

  @override
  String get timerDiscardConfirmTitle => 'إلغاء جلسة التركيز؟';

  @override
  String get timerDiscardConfirmBody =>
      'سيتم حذف الوقت المنقضي لهذه الجلسة دون حفظه.';

  @override
  String get timerManualPickTimeButton => 'تغيير وقت البداية';

  @override
  String get timerMinutesInputLabel => 'الدقائق';

  @override
  String get todayRescheduleLabel => 'إعادة جدولة';

  @override
  String get todayRescheduleToday => 'اليوم';

  @override
  String get todayRescheduleTomorrow => 'غداً';

  @override
  String get todayRescheduleNextWeek => 'بعد 7 أيام';

  @override
  String get todayReschedulePickDate => 'اختيار تاريخ';

  @override
  String analyticsPeriodWasteSummary(int minutes) {
    return 'الوقت المهدر في الفترة: $minutes دقيقة';
  }

  @override
  String analyticsHoursMinutesUnit(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String get analyticsLegendCompleted => 'الإنجاز';

  @override
  String get analyticsLegendOffDay => 'يوم إجازة';

  @override
  String get analyticsHeatmapLegendLow => 'أقل';

  @override
  String get analyticsHeatmapLegendHigh => 'أكثر';

  @override
  String get settingsPomodoroSectionTitle => 'إعدادات المؤقت (Pomodoro)';

  @override
  String get settingsPomodoroFocusMin => 'مدة التركيز الافتراضية (دقائق)';

  @override
  String get settingsShortBreakMin => 'الاستراحة القصيرة (دقائق)';

  @override
  String get settingsLongBreakMin => 'الاستراحة الطويلة (دقائق)';

  @override
  String get settingsAutoStartBreak => 'بدء الاستراحة تلقائياً';

  @override
  String get settingsAutoStartPomodoro => 'بدء جلسة التركيز تلقائياً';

  @override
  String get settingsDisableBreaks => 'تعطيل الاستراحات';

  @override
  String get todayMoveOldOverdueButton => 'نقل الأقدم من 7 أيام للوارد';

  @override
  String todayMoveOldOverdueDone(int count) {
    return 'تم نقل $count مهام متأخرة قديمة إلى صندوق الوارد';
  }

  @override
  String get syncBannerSyncNow => 'مزامنة الآن';

  @override
  String get syncTooltipSynced => 'تمت المزامنة السحابية';

  @override
  String syncTooltipPending(int count) {
    return '$count تغييرات بانتظار المزامنة';
  }

  @override
  String get syncTooltipSyncing => 'جاري المزامنة...';

  @override
  String get syncTooltipError => 'تعذرت المزامنة — اضغط للمحاولة';

  @override
  String get hubEventsTitle => 'الأحداث والمواعيد';

  @override
  String get hubEventsSubtitle =>
      'المحاضرات والاختبارات والمواعيد الثابتة (لا تدخل في نسبة المهام)';

  @override
  String get eventsScreenTitle => 'الأحداث والمواعيد';

  @override
  String get eventsAddButton => 'حدث جديد';

  @override
  String get eventsEditTitle => 'تعديل الحدث';

  @override
  String get eventsTitleHint => 'العنوان (مثل: محاضرة تشريح)';

  @override
  String get eventsStartDateLabel => 'تاريخ البداية';

  @override
  String get eventsEndDateLabel => 'تاريخ النهاية (اختياري)';

  @override
  String get eventsNoEndDate => 'يوم واحد / مفتوح';

  @override
  String get eventsStartTimeLabel => 'من';

  @override
  String get eventsEndTimeLabel => 'إلى';

  @override
  String get eventsRepeatDaysLabel => 'تكرار أسبوعياً في (اختياري)';

  @override
  String get eventsNoteHint => 'المكان أو ملاحظات (اختياري)';

  @override
  String get eventsEmptyTitle => 'لا توجد أحداث أو مواعيد مجدولة بعد';

  @override
  String get eventsEmptySubtitle =>
      'تظهر المواعيد الثابتة هنا وفي شريط اليوم دون التأثير على نسبة إنجاز مهامك.';

  @override
  String get eventsDeleteConfirm => 'حذف هذا الحدث؟';

  @override
  String todayEventsBarTitle(int count) {
    return 'مواعيد اليوم ($count)';
  }

  @override
  String get settingsLongBreakInterval => 'عدد الجلسات قبل الاستراحة الطويلة';

  @override
  String get settingsEndingSoonAlert =>
      'تنبيه قرب الانتهاء (دقائق قبل النهاية)';

  @override
  String get timerPhaseShortBreak => 'استراحة قصيرة';

  @override
  String get timerPhaseLongBreak => 'استراحة طويلة';

  @override
  String timerStartBreakButton(int minutes) {
    return 'ابدأ الاستراحة ($minutes د)';
  }

  @override
  String get timerSkipBreakButton => 'تخطي الاستراحة';

  @override
  String get timerExtendFiveMinButton => '+5 دقائق';

  @override
  String get timerEndingSoonSnackbar => 'أوشكت الجلسة على الانتهاء';

  @override
  String get timerBackgroundTitle => 'خلفية المؤقت';

  @override
  String get timerBgNone => 'افتراضي الثيم';

  @override
  String get timerBgSereneDawn => 'أفق الفجر';

  @override
  String get timerBgEmeraldMist => 'ضباب الغابة';

  @override
  String get timerBgNightSky => 'سماء الليل';

  @override
  String get timerBgWarmSand => 'رمال هادئة';

  @override
  String get timerBgInkMinimal => 'حِبر هادئ';

  @override
  String get timerBgPickPhoto => 'اختيار صورة من الجهاز';

  @override
  String get timerBgLocalOnlyHint => 'تُحفظ محلياً على هذا الجهاز فقط';

  @override
  String get timerWhiteNoiseTitle => 'الضوضاء البيضاء';

  @override
  String get timerNoiseOff => 'إيقاف';

  @override
  String get timerNoiseRain => 'مطر هادئ';

  @override
  String get timerNoiseWind => 'نسيم الغابة';

  @override
  String get timerNoiseBrown => 'طنين التركيز العميق';

  @override
  String get timerNoiseCafe => 'أجواء هادئة';

  @override
  String get timerNoiseVolumeLabel => 'مستوى الصوت';

  @override
  String get analyticsGanttTitle => 'المخطط الزمني الموحد (التركيز والتضييع)';

  @override
  String get analyticsGanttEmpty =>
      'سجّل جلسات تركيز أو تضييع وقت في هذه الفترة لعرض المخطط الزمني.';

  @override
  String get analyticsGanttFocusLegend => 'تركيز (مُجمّع)';

  @override
  String get analyticsGanttWasteLegend => 'وقت مهدر';

  @override
  String get analyticsEstimationTitle => 'دقة التقدير لكل مشروع';

  @override
  String get analyticsEstimationEmpty =>
      'أضف تقديراً زمنياً لمهام المشاريع ثم ركّز لقياس دقة التقدير.';

  @override
  String analyticsEstimationDetail(int est, int actual) {
    return 'المقدر $est د · الفعلي $actual د';
  }

  @override
  String challengesSuggestedScoreLabel(int score) {
    return 'اقتراح مبدئي حسب التزام اليوم: $score/10';
  }

  @override
  String get challengesApplySuggestion => 'اعتماد';

  @override
  String get settingsExportCsvButton => 'تصدير نسخة CSV أسبوعية';

  @override
  String settingsCsvExported(String path) {
    return 'تم حفظ ملف CSV والنسخة الاحتياطية في: $path';
  }

  @override
  String get settingsAutoWeeklyBackupNote =>
      'النسخ الاحتياطي الأسبوعي التلقائي مفعّل (JSON + CSV، يحتفظ بآخر 5 نسخ)';

  @override
  String get migrationBackupFailedTitle => 'يلزم نسخ احتياطي قبل التحديث';

  @override
  String migrationBackupFailedBody(String error) {
    return 'تعذّر حفظ نسخة احتياطية محلية قبل ترقية قاعدة البيانات. تم إيقاف فتح القاعدة مؤقتاً لحماية بياناتك.\n\nالتفاصيل: $error';
  }

  @override
  String get retryAction => 'إعادة المحاولة';

  @override
  String get navPlanning => 'التخطيط';

  @override
  String get navFocus => 'التركيز';

  @override
  String get navGoals => 'الأهداف';

  @override
  String get todayTopPrioritiesTitle => 'أهم ١–٣ مهام';

  @override
  String get todayTopPriorityPinTooltip => 'تثبيت ضمن أهم ٣ مهام';

  @override
  String get todayTopPriorityUnpinTooltip => 'إزالة من أهم ٣ مهام';

  @override
  String get todayTopPriorityMaxSnackbar =>
      'يمكن تثبيت ٣ مهام كحد أقصى في الأهم اليوم';

  @override
  String get planningScheduleTab => 'الأسبوع والوارد';

  @override
  String get planningSomedayTab => 'لاحقاً';

  @override
  String get planningRoutinesTab => 'المتكررة والمواعيد';

  @override
  String get planningUnplannedSection => 'غير مخطط';

  @override
  String get planningThisWeekHeader => 'هذا الأسبوع';

  @override
  String get planningThisWeekEmptyCompact =>
      'لا توجد مهام مجدولة لهذا الأسبوع بعد';

  @override
  String get planningInboxEmptyCompact => 'صندوق الوارد فارغ';

  @override
  String get planningSomedayEmpty =>
      'قائمة لاحقاً فارغة — أضف أفكاراً مؤجلة من الإضافة السريعة';

  @override
  String get goalsProjectsTab => 'المشاريع';

  @override
  String get goalsChallengesTab => 'التحديات';

  @override
  String get quickAddTypeTask => 'مهمة';

  @override
  String get quickAddTypeEvent => 'موعد';

  @override
  String get quickAddTitleHint => 'ما الذي تريد إنجازه؟';

  @override
  String get quickAddDestToday => 'اليوم';

  @override
  String get quickAddDestTomorrow => 'غداً';

  @override
  String get quickAddDestThisWeek => 'هذا الأسبوع';

  @override
  String get quickAddDestInbox => 'الوارد';

  @override
  String get quickAddDestSomeday => 'لاحقاً';

  @override
  String get quickAddDestPickDate => 'تاريخ محدد';

  @override
  String get quickAddSavedSnackbar => 'تم الحفظ بنجاح';

  @override
  String get quickMoveTooltip => 'نقل سريع';

  @override
  String quickMovedSnackbar(String dest) {
    return 'تم النقل إلى $dest';
  }

  @override
  String get analyticsFocusSummaryGroup => 'ملخص التركيز والأداء';

  @override
  String get analyticsEmptyOverview =>
      'ابدأ بإغلاق يومك أو تسجيل جلسة تركيز لتظهر إحصائيات الفترة';

  @override
  String get bucketThisWeekLabel => 'هذا الأسبوع';

  @override
  String get bucketSomedayLabel => 'لاحقاً';

  @override
  String get bucketInboxLabel => 'الوارد';

  @override
  String get projectAddSubtaskHint => 'إضافة مهمة فرعية';

  @override
  String closureStepLabel(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get closureStep1Title => 'مراجعة المتبقي';

  @override
  String get closureStep2Title => 'التقييم والتحديات';

  @override
  String get closureStep3Title => 'جهّز بكرة';

  @override
  String get closureStep4Title => 'تأكيد وتجميد اليوم';

  @override
  String closureProcrastinationBadge(int count) {
    return 'تأجلت $count مرات';
  }

  @override
  String get closureActionSplit => 'تقسيم';

  @override
  String get closureActionSomeday => 'لاحقاً';

  @override
  String get closureActionDelete => 'حذف';

  @override
  String get closureSplitTitle => 'قسّمها إلى مهام فرعية أصغر';

  @override
  String get closureSplitHint => 'اكتب مهمة فرعية في كل سطر...';

  @override
  String get closurePrepareTomorrowEmpty =>
      'لا توجد مهام مجدولة للغد بعد — أضف مهمة سريعة.';

  @override
  String get closureChallengesEmpty => 'لا توجد تحديات نشطة لتقييمها اليوم.';

  @override
  String closureFreezeSummary(int done, int total) {
    return 'حصيلة اليوم: $done/$total منجزة. الإغلاق يجمّد السجل التاريخي لليوم.';
  }

  @override
  String get closureBackButton => 'السابق';

  @override
  String get closureNextButton => 'التالي';

  @override
  String get weeklyReviewBannerTitle => 'مراجعة الأسبوع';

  @override
  String get weeklyReviewBannerSubtitle =>
      'راجع حصيلة أسبوعك وحدّد تعديل الأسبوع القادم';

  @override
  String get weeklyReviewAdjustmentLabel => 'ماذا ستغيّر الأسبوع القادم؟';

  @override
  String weeklyReviewLeftoversTitle(int count) {
    return 'متبقي من الأسبوع الماضي ($count)';
  }

  @override
  String get weeklyReviewSavedSnackbar => 'تم حفظ المراجعة الأسبوعية';

  @override
  String capacityBarLabel(int scheduledMin, int availableMin) {
    return 'المخطط $scheduledMinد / المتاح $availableMinد';
  }

  @override
  String get capacityOverbookedBadge => 'مكتظ — خفف المهام';

  @override
  String get capacityOffDayLabel => 'يوم راحة — لا يوجد ضغط';

  @override
  String capacityUnestimatedBadge(int count) {
    return '(+$count بدون تقدير)';
  }

  @override
  String get settingsCapacitySectionTitle => 'سعة التركيز اليومية';

  @override
  String get settingsDailyFocusBudgetLabel => 'سقف دقائق التركيز يومياً';

  @override
  String get settingsEffectiveHoursLabel => 'ساعات العمل الفعلية يومياً';

  @override
  String get settingsDefaultTaskEstimateLabel => 'التقدير الافتراضي للمهمة (د)';

  @override
  String get planningViewLists => 'قوائم';

  @override
  String get planningViewGrid => 'شبكة';

  @override
  String planningDayTasksHeader(int count) {
    return 'مهام اليوم ($count)';
  }

  @override
  String get planningGridTapHint => 'اضغط على أي ساعة لإضافة موعد';
}

`

---

## lib/l10n/app_localizations_en.dart
- **Path:** lib/l10n/app_localizations_en.dart

`dart
// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Muhasabat Al-Nafs';

  @override
  String get navToday => 'Today';

  @override
  String get navChallenges => 'Challenges';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navMore => 'More';

  @override
  String get languageShortAr => 'AR';

  @override
  String get languageShortEn => 'EN';

  @override
  String get languageToggleTooltip => 'Switch language (Arabic / English)';

  @override
  String get themeModeToggleTooltip => 'Toggle Light / Dark mode';

  @override
  String get designLabBannerTitle => 'Design Lab';

  @override
  String get designLabBannerSubtitle =>
      'Compare 8 visual directions on the Today screen in both languages and light/dark modes';

  @override
  String get designLabSelectDirection => 'Design Direction';

  @override
  String get designLabLightMode => 'Light';

  @override
  String get designLabDarkMode => 'Dark';

  @override
  String get designLabFontLabel => 'Font';

  @override
  String get designLabDensityLabel => 'Density';

  @override
  String get designLabRadiusLabel => 'Radius';

  @override
  String get designLabStyleLabel => 'Character';

  @override
  String get designLabPreviewOnlyNotice =>
      'Phase 1 Preview — sample data for choosing your design direction';

  @override
  String get designLabOpenSettings => 'Settings & Foundation';

  @override
  String get designLabHidePanel => 'Collapse Lab Bar';

  @override
  String get designLabShowPanel => 'Show Lab Bar';

  @override
  String get dir1Name => '1. Paper Serenity';

  @override
  String get dir1Tagline => 'Warm · Calm · Ink & Parchment';

  @override
  String get dir2Name => '2. Focus Oasis';

  @override
  String get dir2Tagline => 'Emerald Teal · Balanced · Easy on eyes';

  @override
  String get dir3Name => '3. Crisp Horizon';

  @override
  String get dir3Tagline => 'Geometric · Clean Cobalt · High clarity';

  @override
  String get dir4Name => '4. Inked Midnight';

  @override
  String get dir4Tagline => 'Deep contrast · Amber accents · Focused';

  @override
  String get dir5Name => '5. Athletic Pulse';

  @override
  String get dir5Tagline => 'Energetic · Bold metrics · Momentum';

  @override
  String get dir6Name => '6. Clay & Stone';

  @override
  String get dir6Tagline => 'Soft earth · Rounded cards · Organic';

  @override
  String get dir7Name => '7. Compact Ledger';

  @override
  String get dir7Tagline => 'High density · Clean rules · Desktop-first';

  @override
  String get dir8Name => '8. Emerald & Gold';

  @override
  String get dir8Tagline => 'Modern classic · Refined calm · Grounded';

  @override
  String get todayHeaderDateSample => 'Friday, Dec 11, 2026';

  @override
  String get todayHeaderHijriSample => '1 Rajab 1448 AH';

  @override
  String todayStreakLabel(int count) {
    return '$count day streak';
  }

  @override
  String get todayProgressRingLabel => 'Completion';

  @override
  String todayTasksSummary(int done, int total) {
    return '$done of $total tasks';
  }

  @override
  String get todayQuickScoresTitle => 'Daily Check-in';

  @override
  String get todayProductivityLabel => 'Productivity';

  @override
  String get todayAntiWasteLabel => 'Time Guard';

  @override
  String get todayHighlightLabel => 'Best thing today';

  @override
  String get todayHighlightSample =>
      'Finished the algorithms summary without opening Telegram during the session.';

  @override
  String get todayTasksSectionTitle => 'Today\'s Tasks';

  @override
  String get todayAddTaskButton => 'New Task';

  @override
  String get todayWastedTimeButton => 'Wasted Time';

  @override
  String get todayCloseDayButton => 'Close Day';

  @override
  String get todayStartPomodoro => 'Start Pomodoro';

  @override
  String get todayRecurringBadge => 'Recurring';

  @override
  String get todayCarriedOverBadge => 'Carried over';

  @override
  String todaySubtasksProgress(int done, int total) {
    return '$done/$total subtasks';
  }

  @override
  String get sampleTask1Title => 'Morning Adhkar & Quran Wird';

  @override
  String get sampleTask2Title => 'Study Computer Networks — Chapter 4';

  @override
  String get sampleTask2Sub1 => 'Read summary and solve review questions';

  @override
  String get sampleTask2Sub2 => 'Hands-on TCP flow exercise';

  @override
  String get sampleTask2Sub3 => 'Review flash cards';

  @override
  String get sampleTask3Title => 'Review yesterday\'s coding problem';

  @override
  String get sampleTask4Title => 'Plan tomorrow before sleep';

  @override
  String get todayNotesTitle => 'Today\'s Numbered Notes';

  @override
  String get todayInsertTimeButton => 'Insert Time';

  @override
  String get todayAutoSavedLabel => 'Auto-saved';

  @override
  String get todayNotesHint =>
      'Write your notes here... auto-numbered on every new line (e.g. 1. ...)';

  @override
  String get sampleNotesContent =>
      '1. [09:10 AM] Started the first study block with a clear mind.\n2. [11:25 AM] Noticed a quick drift toward #telegram and recovered after 10 minutes.\n3. [04:15 PM] Muting phone notifications doubled my focus.';

  @override
  String todayTimeWasteSummary(int minutes) {
    return 'Time lost today: $minutes min';
  }

  @override
  String get todayTimeWasteSampleReason => 'Telegram · 15m';

  @override
  String get todayOffDayBadge => 'Off Day';

  @override
  String get todayMarkOffDay => 'Mark as Off Day';

  @override
  String get todayResumeNormalDay => 'Switch to Normal Day';

  @override
  String get todayOffDayBanner =>
      'Today is marked as an Off Day — streak is preserved and excluded from stats.';

  @override
  String get todayEmptyTasksTitle => 'No tasks for today yet';

  @override
  String get todayEmptyTasksSubtitle =>
      'Add your first task or set up recurring tasks that appear automatically.';

  @override
  String todayCarryoverBannerTitle(int count, String date) {
    return 'You have $count unfinished tasks from $date';
  }

  @override
  String get todayCarryoverButton => 'Carry over';

  @override
  String todayCarryoverDone(int count, String date) {
    return 'Carried over $count tasks to $date';
  }

  @override
  String get todayCarryoverSingleAction => 'Carry to tomorrow';

  @override
  String get todayCarryoverSingleDone => 'Task carried over to tomorrow';

  @override
  String get todayCarryoverAlreadyExists =>
      'Task is already carried over to that day';

  @override
  String get todayDeleteTaskTooltip => 'Delete task';

  @override
  String get todayAddSubtaskTooltip => 'Add subtask';

  @override
  String get todayTaskDeleted => 'Task deleted';

  @override
  String get todayAddTaskDialogTitle => 'New Task for Today';

  @override
  String get todayAddSubtaskDialogTitle => 'New Subtask';

  @override
  String get todayTaskTitleHint => 'e.g. Review Chapter 5...';

  @override
  String get saveAction => 'Save';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get addAction => 'Add';

  @override
  String get todayQuickCaptureButton => 'Quick Capture';

  @override
  String get todayQuickCaptureTitle => 'Quick Note Capture';

  @override
  String get todayQuickCaptureHint =>
      'Appended immediately as a numbered line to today\'s notes...';

  @override
  String get todayQuickCaptureSaved => 'Note line added to today\'s log';

  @override
  String get todayNotesSavingLabel => 'Saving...';

  @override
  String get todayNotesTagsTitle => 'Extracted tags:';

  @override
  String get todayNotRatedYet => 'Not rated';

  @override
  String get todayWastedTimeSheetTitle => 'Log Time Waste';

  @override
  String get todayWastedTimeReasonLabel => 'Reason';

  @override
  String get todayWastedTimeMinutesLabel => 'Duration (minutes)';

  @override
  String get todayWastedTimeNoteHint => 'Quick note (optional)';

  @override
  String todayWastedTimeSaved(int minutes) {
    return 'Logged $minutes min — reclaim the rest of your day';
  }

  @override
  String get todayWastedTimeLogListTitle => 'Today\'s distractions';

  @override
  String get todayWastedTimeDeleted => 'Entry deleted';

  @override
  String get wasteReasonTelegram => 'Telegram';

  @override
  String get wasteReasonWhatsapp => 'WhatsApp';

  @override
  String get wasteReasonYoutube => 'YouTube';

  @override
  String get wasteReasonSocial => 'Random browsing';

  @override
  String get wasteReasonDaydreaming => 'Daydreaming';

  @override
  String get wasteReasonOther => 'Other';

  @override
  String get closeDayTitle => 'Close Day Check-in';

  @override
  String get closeDayProductivityPrompt => 'Productivity Score (0 – 10)';

  @override
  String get closeDayAntiWastePrompt => 'Anti-Waste Score (0 – 10)';

  @override
  String get closeDayHighlightHint => 'Best thing today (optional)...';

  @override
  String get closeDayOffDaySwitch => 'Mark today as Off Day / Sick day';

  @override
  String get closeDayCarryoverTomorrowSwitch =>
      'Carry unfinished tasks to tomorrow automatically';

  @override
  String get closeDaySaveButton => 'Save & Close Day';

  @override
  String get closeDaySavedSnackbar => 'Daily check-in saved';

  @override
  String get absenceDialogTitle => 'Welcome Back';

  @override
  String absenceDialogBody(int days) {
    return 'You were away for $days days. Count them as Off Days or missed days?';
  }

  @override
  String get absenceMarkOffButton => 'Count as Off Days';

  @override
  String get absenceMarkMissedButton => 'Count as Missed';

  @override
  String get absenceResolvedOff => 'Past days marked as Off Days';

  @override
  String get absenceResolvedMissed =>
      'Past days marked as normal and recurring tasks generated';

  @override
  String get recurringTitle => 'Recurring Tasks';

  @override
  String get recurringEmptyTitle => 'No recurring templates yet';

  @override
  String get recurringEmptySubtitle =>
      'Add daily habits (Adhkar, Quran, review) to appear automatically on chosen weekdays.';

  @override
  String get recurringAddButton => 'New Recurring Task';

  @override
  String get recurringDialogTitle => 'Create Recurring Task';

  @override
  String get recurringTitleHint => 'Recurring task title';

  @override
  String get recurringDaysLabel => 'Repeat on days';

  @override
  String get recurringSubtasksLabel => 'Subtasks (1 level - optional)';

  @override
  String get recurringAddSubtaskHint => 'Add a subtask step...';

  @override
  String get recurringAddSubtaskButton => 'Add Step';

  @override
  String get recurringDeleted => 'Recurring template deleted';

  @override
  String get recurringEveryDayLabel => 'Every day';

  @override
  String get weekdayShortMon => 'Mon';

  @override
  String get weekdayShortTue => 'Tue';

  @override
  String get weekdayShortWed => 'Wed';

  @override
  String get weekdayShortThu => 'Thu';

  @override
  String get weekdayShortFri => 'Fri';

  @override
  String get weekdayShortSat => 'Sat';

  @override
  String get weekdayShortSun => 'Sun';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguageSection => 'Language & Direction';

  @override
  String get settingsLanguageArabic => 'العربية (RTL)';

  @override
  String get settingsLanguageEnglish => 'English (LTR)';

  @override
  String get settingsAppearanceSection => 'Appearance & Theme';

  @override
  String get settingsDesignThemeSection => 'Visual Theme (8 Directions)';

  @override
  String get settingsDayDefaultsSection => 'Day & Accountability Defaults';

  @override
  String get settingsDayCutoffLabel => 'Logical day cutoff hour';

  @override
  String settingsDayCutoffHelper(int hour) {
    return 'Records created before $hour:00 count toward the previous day (applies to new records only).';
  }

  @override
  String get settingsRecurringManageButton => 'Manage Recurring Tasks';

  @override
  String get settingsThemeSystem => 'System default';

  @override
  String get settingsThemeLight => 'Light mode';

  @override
  String get settingsThemeDark => 'Dark mode';

  @override
  String get settingsFoundationSection => 'Technical Foundation Status';

  @override
  String get settingsDriftStatusTitle => 'Local Database (Drift / SQLite)';

  @override
  String settingsDriftStatusReady(int count) {
    return 'Ready locally — $count tables (UTC timestamps)';
  }

  @override
  String get settingsSupabaseStatusTitle => 'Supabase Sync & RLS';

  @override
  String get settingsSupabaseStatusPending =>
      'Migration SQL (RLS + Indexes) prepared in repo, awaiting project connection';

  @override
  String get settingsAuthTitle => 'Account & Auth (Email + Password)';

  @override
  String get settingsAuthSubtitle =>
      'Enabled in Stage 3 once Supabase is connected — reads/writes work locally via Drift';

  @override
  String get placeholderSectionTitle => 'Coming in Upcoming Phases';

  @override
  String get placeholderChallengesBody =>
      'Challenges (Heatmap + Streak) will be built in Stage 4.';

  @override
  String get placeholderAnalyticsBody =>
      'Cumulative Analytics (Daily/Weekly/Monthly) will be built in Stage 4.';

  @override
  String get snackbarLanguageChanged => 'Language updated immediately';

  @override
  String get snackbarTaskToggled => 'Task status updated';

  @override
  String get snackbarDesignPreviewAction => 'Saved locally';

  @override
  String get undoAction => 'Undo';

  @override
  String get pomodoroPhase2Notice =>
      'Pomodoro timer activates in the next focus stage';

  @override
  String get authSignInTitle => 'Sign In to Sync';

  @override
  String get authSignUpTitle => 'Create Account';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authSignInButton => 'Sign In';

  @override
  String get authSignUpButton => 'Sign Up';

  @override
  String get authSwitchToSignUp => 'No account yet? Create one';

  @override
  String get authSwitchToSignIn => 'Already have an account? Sign in';

  @override
  String get authSignOutButton => 'Sign Out';

  @override
  String authSignedInAs(String email) {
    return 'Signed in as: $email';
  }

  @override
  String get authOfflineGuestMode =>
      'Local offline mode — your data is saved on this device';

  @override
  String get authSignInToSyncButton => 'Sign In / Create Account';

  @override
  String get authCheckEmailConfirmation =>
      'Account created — check your email if confirmation is required, or sign in.';

  @override
  String get syncSectionTitle => 'Cloud Sync (Supabase)';

  @override
  String get syncNowButton => 'Sync Now';

  @override
  String get syncingLabel => 'Syncing...';

  @override
  String syncPendingCount(int count) {
    return 'Pending local changes: $count';
  }

  @override
  String syncLastSyncedLabel(String time) {
    return 'Last synced: $time';
  }

  @override
  String get syncNeverSyncedLabel => 'Not synced yet';

  @override
  String get syncSuccessSnackbar => 'Sync completed';

  @override
  String syncErrorPrefix(String error) {
    return 'Sync failed: $error';
  }

  @override
  String get settingsWeekStartLabel => 'Week starts on';

  @override
  String get weekdayFullMon => 'Monday';

  @override
  String get weekdayFullTue => 'Tuesday';

  @override
  String get weekdayFullWed => 'Wednesday';

  @override
  String get weekdayFullThu => 'Thursday';

  @override
  String get weekdayFullFri => 'Friday';

  @override
  String get weekdayFullSat => 'Saturday';

  @override
  String get weekdayFullSun => 'Sunday';

  @override
  String get onboardingStep1Title => 'Welcome to Muhasabat Al-Nafs';

  @override
  String get onboardingStep1Subtitle =>
      'Hold yourself gently accountable — a calm daily companion for tasks, notes, and reflection.';

  @override
  String get onboardingContinueOffline => 'Continue offline for now';

  @override
  String get onboardingStep2Title => 'Set Your Day & Week Rhythm';

  @override
  String get onboardingStep2Subtitle =>
      'Choose your week start day and logical day cutoff hour (changeable anytime in Settings).';

  @override
  String get onboardingStep3Title =>
      'Start With a Habit & Challenge (Optional)';

  @override
  String get onboardingStep3Subtitle =>
      'Add a recurring daily task or challenge to kick off your Today view.';

  @override
  String get onboardingFirstRecurringHint =>
      'Daily recurring task (optional, e.g. Morning Adhkar)';

  @override
  String get onboardingFirstChallengeHint =>
      'First 30-day challenge (optional, e.g. No social media while studying)';

  @override
  String get onboardingNextButton => 'Next';

  @override
  String get onboardingBackButton => 'Back';

  @override
  String get onboardingFinishButton => 'Get Started';

  @override
  String get challengesEmptyTitle => 'No challenges yet';

  @override
  String get challengesEmptySubtitle =>
      'Create a time-bound challenge, rate daily commitment 0–10, and track your heatmap & streak.';

  @override
  String get challengesAddButton => 'New Challenge';

  @override
  String get challengesDialogTitle => 'Create Challenge';

  @override
  String get challengesTitleHint => 'e.g. 4 hours of focused study daily';

  @override
  String get challengesDurationDaysLabel => 'Duration (days)';

  @override
  String get challengesThresholdLabel => 'Streak threshold (0 – 10)';

  @override
  String challengesAverageLabel(String avg) {
    return 'Average: $avg';
  }

  @override
  String get challengesExtendButton => 'Extend (+7 days)';

  @override
  String get challengesExtendedSnackbar => 'Challenge extended by 7 days';

  @override
  String challengesRateTodayTitle(String date) {
    return 'Rate Today ($date)';
  }

  @override
  String get challengesLowScoreReasonHint =>
      'What caused a lower score today? (optional)';

  @override
  String get challengesSaveRatingButton => 'Save Rating';

  @override
  String get challengesRatingSaved => 'Challenge rating saved';

  @override
  String get challengesHeatmapTitle => 'Daily Commitment Heatmap';

  @override
  String get challengesChartTitle => 'Score Trend';

  @override
  String get challengesDeleted => 'Challenge deleted';

  @override
  String get challengesActiveStatus => 'Active';

  @override
  String get challengesPausedStatus => 'Paused';

  @override
  String get analyticsPeriodToday => 'Today';

  @override
  String get analyticsPeriodWeek => 'Week';

  @override
  String get analyticsPeriodMonth => 'Month';

  @override
  String get analyticsPeriodCustom => 'Custom';

  @override
  String get analyticsCumulativeCompletion => 'Cumulative Completion';

  @override
  String get analyticsAvgProductivity => 'Avg Productivity';

  @override
  String get analyticsAvgAntiWaste => 'Avg Time Guard';

  @override
  String analyticsOffDaysExcluded(int count) {
    return 'Excluded Off Days: $count';
  }

  @override
  String get analyticsDailyChartTitle => 'Daily Completion in Period';

  @override
  String get analyticsWasteSectionTitle => 'Time Thieves Analysis';

  @override
  String get analyticsPeakHourTitle => 'Peak Distraction Hour';

  @override
  String analyticsPeakHourValue(String hourLabel, int minutes) {
    return '$hourLabel (${minutes}m)';
  }

  @override
  String get analyticsNoWasteData =>
      'No wasted time logged in this period — great focus!';

  @override
  String get analyticsYearlyHeatmapTitle =>
      'Productivity Heatmap (Last 26 Weeks)';

  @override
  String get analyticsSelectRangeTooltip => 'Pick date range';

  @override
  String get navHub => 'Hub';

  @override
  String get navSearchTooltip => 'Search';

  @override
  String get navSettingsTooltip => 'Settings';

  @override
  String get todayStatRemaining => 'Remaining';

  @override
  String get todayStatCompleted => 'Completed';

  @override
  String get todayStatFocusTime => 'Focus Time';

  @override
  String get todayStatWasteTime => 'Wasted';

  @override
  String todayNetFocusLabel(int percent) {
    return 'Net Focus: $percent%';
  }

  @override
  String get todayQuickAddHint => 'Add a task...';

  @override
  String todayTasksCountAndEstimate(int count, int minutes) {
    return 'Tasks ($count) · ${minutes}m est';
  }

  @override
  String todayOverdueSectionTitle(int count) {
    return 'Overdue ($count)';
  }

  @override
  String todayHideCompleted(int count) {
    return 'Hide Completed ($count)';
  }

  @override
  String todayShowCompleted(int count) {
    return 'Show Completed ($count)';
  }

  @override
  String get todayFrozenBanner =>
      'This day is frozen — its tasks and dates cannot be edited.';

  @override
  String get todayReopenDayButton => 'Reopen Day';

  @override
  String get todayReopenWarningTitle => 'Reopen Frozen Day';

  @override
  String get todayReopenWarningBody =>
      'This day was closed earlier. Reopening within 48 hours lets you edit tasks and immediately recalculates daily stats.';

  @override
  String get todayReopenSuccess => 'Day reopened and stats recalculated';

  @override
  String get todayFrozenErrorSnackbar =>
      'Day is frozen — use Carry Over to Today to finish overdue tasks';

  @override
  String get todayEditTaskTitle => 'Edit Task';

  @override
  String get todayEstimatedMinutesLabel => 'Est. (min)';

  @override
  String get todayCustomPomodoroLabel => 'Pomodoro (min)';

  @override
  String get todayPriorityLabel => 'Priority (visual ordering only)';

  @override
  String get todayPriorityNone => 'None';

  @override
  String get todayPriorityLow => 'Low';

  @override
  String get todayPriorityMedium => 'Medium';

  @override
  String get todayPriorityHigh => 'High';

  @override
  String get todayTaskNoteHint => 'Task note (up to 2000 chars)...';

  @override
  String get todayProjectLabel => 'Project / Subject';

  @override
  String get todayNoProject => 'No project';

  @override
  String get todayCarrySingleToToday => 'Carry to Today';

  @override
  String get hubTitle => 'Tasks Hub';

  @override
  String get hubSmartListsTitle => 'Smart Lists';

  @override
  String get hubSmartToday => 'Today';

  @override
  String get hubSmartUpcoming => 'Upcoming';

  @override
  String get hubSmartInbox => 'Inbox';

  @override
  String get hubSmartCompleted => 'Completed';

  @override
  String get hubRecurringTitle => 'Recurring Tasks';

  @override
  String get hubProjectsTitle => 'Projects & Study Subjects';

  @override
  String get hubAddProjectButton => 'New Project';

  @override
  String get hubShowArchivedProjects => 'Show Archived';

  @override
  String get hubProjectsEmpty =>
      'No projects yet — add study subjects to track focus time.';

  @override
  String get hubProjectArchiveAction => 'Archive';

  @override
  String get hubProjectUnarchiveAction => 'Unarchive';

  @override
  String get hubProjectArchivedBadge => 'Archived';

  @override
  String hubProjectStats(int incomplete, int estMin, int focusMin) {
    return '$incomplete left · ${estMin}m est · ${focusMin}m focus';
  }

  @override
  String get hubProjectNameHint =>
      'Project or subject name (e.g. Pharmacology)';

  @override
  String get hubProjectColorLabel => 'Color';

  @override
  String get hubProjectIconLabel => 'Icon';

  @override
  String get inboxTitle => 'Inbox';

  @override
  String get inboxAddHint => '+ Add an undated task or idea...';

  @override
  String get inboxEmptyTitle => 'Inbox is empty';

  @override
  String get inboxEmptySubtitle =>
      'Capture undated tasks here and schedule them to a day when ready.';

  @override
  String get inboxScheduleToDayAction => 'Schedule to Day';

  @override
  String get inboxScheduleTodayAction => 'Schedule Today';

  @override
  String inboxScheduledSnackbar(String date) {
    return 'Scheduled to $date and archived from Inbox';
  }

  @override
  String get upcomingEmpty => 'No upcoming scheduled tasks.';

  @override
  String get completedEmpty => 'No completed tasks yet.';

  @override
  String get timerScreenTitle => 'Focus Timer';

  @override
  String get timerSelectTaskPrompt => 'Select a task...';

  @override
  String get timerStartFocus => 'Start Focus';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerResume => 'Resume';

  @override
  String get timerFinishSave => 'Finish & Save';

  @override
  String get timerDiscard => 'Discard';

  @override
  String get timerModeLabel => 'Mode';

  @override
  String get timerModeCountdown => 'Countdown';

  @override
  String get timerModeStopwatch => 'Stopwatch';

  @override
  String get timerPresetsLabel => 'Presets';

  @override
  String timerCustomDurationLabel(int minutes) {
    return 'Custom duration ($minutes min)';
  }

  @override
  String get timerManualSessionButton => 'Add Manual Session';

  @override
  String get timerManualSessionTitle => 'Log Manual Focus Session';

  @override
  String get timerManualDurationMinutes => 'Duration (minutes)';

  @override
  String get timerManualDateLabel => 'Date';

  @override
  String timerManualSaved(int minutes) {
    return 'Manual session logged ($minutes min)';
  }

  @override
  String get timerSwitchTaskTitle => 'Select / Switch Task';

  @override
  String get timerSwitchTaskNotice =>
      'Switching task mid-session saves elapsed time and starts a consecutive session on the new task.';

  @override
  String get timerFinishedTitle => 'Great focus! Session completed';

  @override
  String get timerStartAnother => 'Start Another';

  @override
  String get timerCloseButton => 'Close';

  @override
  String get timerMinimizeTooltip => 'Minimize timer';

  @override
  String get timerPartialSaveTitle => 'Save Partial Session';

  @override
  String timerPartialSaveBody(int minutes) {
    return '$minutes focus min will be logged (not counted as a completed Pomodoro). Was this an interruption?';
  }

  @override
  String get timerInterruptionReasonLabel =>
      'Interruption reason (optional — logs to Time Waste)';

  @override
  String get timerInterruptionSkip => 'Save Focus Only';

  @override
  String get timerInterruptionSaveWithWaste => 'Save + Log Waste';

  @override
  String timerRecoveryBanner(int minutes) {
    return 'Unfinished session ($minutes min) — save or discard?';
  }

  @override
  String timerRecoverySave(int minutes) {
    return 'Save ${minutes}m';
  }

  @override
  String get timerRecoveryDiscard => 'Discard';

  @override
  String get analyticsFocusSummaryTitle => 'Focus & Projects Summary';

  @override
  String get analyticsTotalFocusHours => 'Total Focus';

  @override
  String analyticsCompletedPomodoros(int count) {
    return '$count completed pomodoros';
  }

  @override
  String get analyticsNetFocusRatio => 'Net Focus';

  @override
  String get analyticsProjectDonutTitle => 'Project Time Distribution';

  @override
  String get analyticsNoFocusData =>
      'No focus sessions recorded in this period.';

  @override
  String get analyticsUnassignedProject => 'General / Unassigned';

  @override
  String analyticsMinutesUnit(int minutes) {
    return '${minutes}m';
  }

  @override
  String get syncSchemaOutdatedError =>
      'Please update the app — server schema version is newer than this client.';

  @override
  String get settingsBackupSectionTitle => 'Backup & Diagnostics';

  @override
  String get settingsCreateBackupButton => 'Local Backup (JSON + SQLite)';

  @override
  String settingsBackupCreated(String path) {
    return 'Backup saved to: $path';
  }

  @override
  String get settingsDiagnosticsTitle => 'Sync & DB Diagnostics';

  @override
  String settingsDiagnosticsDbSize(String size) {
    return 'Drift DB size: $size';
  }

  @override
  String get settingsDiagnosticsStaleWarning =>
      'Warning: 5+ days since last sync!';

  @override
  String get searchTitle => 'Search Tasks & Notes';

  @override
  String get searchHint => 'Search titles, notes, or #tags...';

  @override
  String get searchEmptyPrompt =>
      'Type to search across tasks, notes, and inbox.';

  @override
  String get searchNoResults => 'No matching results found.';

  @override
  String get compactModeTimerTab => 'Timer';

  @override
  String get compactModeTasksTab => 'Tasks';

  @override
  String get timerSessionSavedSnackbar => 'Focus session saved';

  @override
  String get timerDiscardConfirmTitle => 'Discard focus session?';

  @override
  String get timerDiscardConfirmBody =>
      'Elapsed time for this session will be discarded without saving.';

  @override
  String get timerManualPickTimeButton => 'Change start time';

  @override
  String get timerMinutesInputLabel => 'Minutes';

  @override
  String get todayRescheduleLabel => 'Reschedule';

  @override
  String get todayRescheduleToday => 'Today';

  @override
  String get todayRescheduleTomorrow => 'Tomorrow';

  @override
  String get todayRescheduleNextWeek => 'In 7 days';

  @override
  String get todayReschedulePickDate => 'Pick date';

  @override
  String analyticsPeriodWasteSummary(int minutes) {
    return 'Time lost in period: $minutes min';
  }

  @override
  String analyticsHoursMinutesUnit(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get analyticsLegendCompleted => 'Completion';

  @override
  String get analyticsLegendOffDay => 'Off Day';

  @override
  String get analyticsHeatmapLegendLow => 'Less';

  @override
  String get analyticsHeatmapLegendHigh => 'More';

  @override
  String get settingsPomodoroSectionTitle => 'Pomodoro Timer Defaults';

  @override
  String get settingsPomodoroFocusMin => 'Default focus duration (min)';

  @override
  String get settingsShortBreakMin => 'Short break (min)';

  @override
  String get settingsLongBreakMin => 'Long break (min)';

  @override
  String get settingsAutoStartBreak => 'Auto-start break';

  @override
  String get settingsAutoStartPomodoro => 'Auto-start focus';

  @override
  String get settingsDisableBreaks => 'Disable breaks';

  @override
  String get todayMoveOldOverdueButton => 'Move >7d to Inbox';

  @override
  String todayMoveOldOverdueDone(int count) {
    return 'Moved $count old overdue tasks to Inbox';
  }

  @override
  String get syncBannerSyncNow => 'Sync now';

  @override
  String get syncTooltipSynced => 'Cloud synced';

  @override
  String syncTooltipPending(int count) {
    return '$count changes waiting to sync';
  }

  @override
  String get syncTooltipSyncing => 'Syncing...';

  @override
  String get syncTooltipError => 'Sync error — tap to retry';

  @override
  String get hubEventsTitle => 'Events & Schedule';

  @override
  String get hubEventsSubtitle =>
      'Lectures, exams & fixed times (excluded from task stats)';

  @override
  String get eventsScreenTitle => 'Events & Schedule';

  @override
  String get eventsAddButton => 'New Event';

  @override
  String get eventsEditTitle => 'Edit Event';

  @override
  String get eventsTitleHint => 'Title (e.g., Anatomy Lecture)';

  @override
  String get eventsStartDateLabel => 'Start date';

  @override
  String get eventsEndDateLabel => 'End date (optional)';

  @override
  String get eventsNoEndDate => 'Single day / Open';

  @override
  String get eventsStartTimeLabel => 'Start';

  @override
  String get eventsEndTimeLabel => 'End';

  @override
  String get eventsRepeatDaysLabel => 'Repeat weekly on (optional)';

  @override
  String get eventsNoteHint => 'Location or notes (optional)';

  @override
  String get eventsEmptyTitle => 'No scheduled events yet';

  @override
  String get eventsEmptySubtitle =>
      'Fixed appointments appear on your Today bar without lowering task percentages.';

  @override
  String get eventsDeleteConfirm => 'Delete this event?';

  @override
  String todayEventsBarTitle(int count) {
    return 'Today\'s Schedule ($count)';
  }

  @override
  String get settingsLongBreakInterval => 'Sessions before long break';

  @override
  String get settingsEndingSoonAlert => 'Ending-soon alert (min before end)';

  @override
  String get timerPhaseShortBreak => 'Short Break';

  @override
  String get timerPhaseLongBreak => 'Long Break';

  @override
  String timerStartBreakButton(int minutes) {
    return 'Start Break (${minutes}m)';
  }

  @override
  String get timerSkipBreakButton => 'Skip Break';

  @override
  String get timerExtendFiveMinButton => '+5 min';

  @override
  String get timerEndingSoonSnackbar => 'Session ending soon';

  @override
  String get timerBackgroundTitle => 'Timer Background';

  @override
  String get timerBgNone => 'Theme Default';

  @override
  String get timerBgSereneDawn => 'Dawn Horizon';

  @override
  String get timerBgEmeraldMist => 'Emerald Forest';

  @override
  String get timerBgNightSky => 'Starry Night';

  @override
  String get timerBgWarmSand => 'Calm Sand';

  @override
  String get timerBgInkMinimal => 'Minimal Ink';

  @override
  String get timerBgPickPhoto => 'Choose from device';

  @override
  String get timerBgLocalOnlyHint => 'Stored locally on this device only';

  @override
  String get timerWhiteNoiseTitle => 'Ambient Sound';

  @override
  String get timerNoiseOff => 'Off';

  @override
  String get timerNoiseRain => 'Gentle Rain';

  @override
  String get timerNoiseWind => 'Forest Wind';

  @override
  String get timerNoiseBrown => 'Deep Focus Hum';

  @override
  String get timerNoiseCafe => 'Warm Ambience';

  @override
  String get timerNoiseVolumeLabel => 'Volume';

  @override
  String get analyticsGanttTitle => 'Daily Focus & Waste Timeline';

  @override
  String get analyticsGanttEmpty =>
      'Log focus or waste sessions in this period to view timeline.';

  @override
  String get analyticsGanttFocusLegend => 'Focus (merged)';

  @override
  String get analyticsGanttWasteLegend => 'Time lost';

  @override
  String get analyticsEstimationTitle => 'Estimation Accuracy by Project';

  @override
  String get analyticsEstimationEmpty =>
      'Add estimated minutes to project tasks and focus to measure accuracy.';

  @override
  String analyticsEstimationDetail(int est, int actual) {
    return 'Est ${est}m · Actual ${actual}m';
  }

  @override
  String challengesSuggestedScoreLabel(int score) {
    return 'Suggested from today\'s discipline: $score/10';
  }

  @override
  String get challengesApplySuggestion => 'Apply';

  @override
  String get settingsExportCsvButton => 'Export Weekly CSV Backup';

  @override
  String settingsCsvExported(String path) {
    return 'CSV & backup saved to: $path';
  }

  @override
  String get settingsAutoWeeklyBackupNote =>
      'Automatic weekly local backup active (JSON + CSV, keeps latest 5)';

  @override
  String get migrationBackupFailedTitle => 'Backup Required Before Upgrade';

  @override
  String migrationBackupFailedBody(String error) {
    return 'Could not create a safety backup before upgrading your local database. Opening has been paused to protect your data.\n\nDetails: $error';
  }

  @override
  String get retryAction => 'Retry';

  @override
  String get navPlanning => 'Planning';

  @override
  String get navFocus => 'Focus';

  @override
  String get navGoals => 'Goals';

  @override
  String get todayTopPrioritiesTitle => 'Top 1–3 Priorities';

  @override
  String get todayTopPriorityPinTooltip => 'Pin to Top Priorities';

  @override
  String get todayTopPriorityUnpinTooltip => 'Remove from Top Priorities';

  @override
  String get todayTopPriorityMaxSnackbar =>
      'You can pin at most 3 top priorities per day';

  @override
  String get planningScheduleTab => 'Week & Unplanned';

  @override
  String get planningSomedayTab => 'Someday';

  @override
  String get planningRoutinesTab => 'Routines & Events';

  @override
  String get planningUnplannedSection => 'Unplanned';

  @override
  String get planningThisWeekHeader => 'This Week';

  @override
  String get planningThisWeekEmptyCompact =>
      'No tasks planned for this week yet';

  @override
  String get planningInboxEmptyCompact => 'Inbox is clear';

  @override
  String get planningSomedayEmpty =>
      'Someday list is empty — add future ideas via Quick-Add';

  @override
  String get goalsProjectsTab => 'Projects';

  @override
  String get goalsChallengesTab => 'Challenges';

  @override
  String get quickAddTypeTask => 'Task';

  @override
  String get quickAddTypeEvent => 'Event';

  @override
  String get quickAddTitleHint => 'What needs to be done?';

  @override
  String get quickAddDestToday => 'Today';

  @override
  String get quickAddDestTomorrow => 'Tomorrow';

  @override
  String get quickAddDestThisWeek => 'This Week';

  @override
  String get quickAddDestInbox => 'Inbox';

  @override
  String get quickAddDestSomeday => 'Someday';

  @override
  String get quickAddDestPickDate => 'Pick Date';

  @override
  String get quickAddSavedSnackbar => 'Saved cleanly';

  @override
  String get quickMoveTooltip => 'Quick Move';

  @override
  String quickMovedSnackbar(String dest) {
    return 'Moved to $dest';
  }

  @override
  String get analyticsFocusSummaryGroup => 'Focus & Performance Summary';

  @override
  String get analyticsEmptyOverview =>
      'Complete a focus session or close your day to see period insights';

  @override
  String get bucketThisWeekLabel => 'This Week';

  @override
  String get bucketSomedayLabel => 'Someday';

  @override
  String get bucketInboxLabel => 'Inbox';

  @override
  String get projectAddSubtaskHint => 'Add subtask';

  @override
  String closureStepLabel(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get closureStep1Title => 'Review Remaining';

  @override
  String get closureStep2Title => 'Scores & Challenges';

  @override
  String get closureStep3Title => 'Prepare Tomorrow';

  @override
  String get closureStep4Title => 'Close & Freeze Day';

  @override
  String closureProcrastinationBadge(int count) {
    return 'Deferred ${count}x';
  }

  @override
  String get closureActionSplit => 'Split';

  @override
  String get closureActionSomeday => 'Someday';

  @override
  String get closureActionDelete => 'Delete';

  @override
  String get closureSplitTitle => 'Break into smaller subtasks';

  @override
  String get closureSplitHint => 'One subtask per line...';

  @override
  String get closurePrepareTomorrowEmpty =>
      'No tasks scheduled for tomorrow yet — add one cleanly.';

  @override
  String get closureChallengesEmpty => 'No active challenges to rate today.';

  @override
  String closureFreezeSummary(int done, int total) {
    return 'Today\'s record: $done/$total completed. Freezing locks historical stats.';
  }

  @override
  String get closureBackButton => 'Back';

  @override
  String get closureNextButton => 'Next';

  @override
  String get weeklyReviewBannerTitle => 'Weekly Review';

  @override
  String get weeklyReviewBannerSubtitle =>
      'Reflect on your week & clear previous leftovers';

  @override
  String get weeklyReviewAdjustmentLabel => 'What will you adjust next week?';

  @override
  String weeklyReviewLeftoversTitle(int count) {
    return 'Left over from last week ($count)';
  }

  @override
  String get weeklyReviewSavedSnackbar => 'Weekly review saved';

  @override
  String capacityBarLabel(int scheduledMin, int availableMin) {
    return '${scheduledMin}m scheduled / ${availableMin}m available';
  }

  @override
  String get capacityOverbookedBadge => 'Overbooked';

  @override
  String get capacityOffDayLabel => 'Off day — capacity paused';

  @override
  String capacityUnestimatedBadge(int count) {
    return '(+$count without estimate)';
  }

  @override
  String get settingsCapacitySectionTitle => 'Daily Focus Capacity';

  @override
  String get settingsDailyFocusBudgetLabel => 'Daily focus budget (min)';

  @override
  String get settingsEffectiveHoursLabel => 'Effective available hours/day';

  @override
  String get settingsDefaultTaskEstimateLabel => 'Default task estimate (min)';

  @override
  String get planningViewLists => 'Lists';

  @override
  String get planningViewGrid => 'Grid';

  @override
  String planningDayTasksHeader(int count) {
    return 'Tasks ($count)';
  }

  @override
  String get planningGridTapHint => 'Tap any hour slot to add an event';
}

`

---

