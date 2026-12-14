import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/design_directions.dart';
import '../../../core/utils/logical_date.dart';
import '../../../core/utils/waste_reason_helper.dart';
import '../../../data/local/database.dart';
import '../../../l10n/app_localizations.dart';
import '../../shared/keyboard_spacer.dart';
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
      content: DelayedFocusField(
        delay: const Duration(milliseconds: 220),
        builder: (_, focusNode) => TextField(
          controller: _controller,
          focusNode: focusNode,
          autofocus: false,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            hintText: l10n.todayTaskTitleHint,
          ),
          onSubmitted: (value) => Navigator.of(context).pop(value.trim()),
        ),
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
          DelayedFocusField(
            delay: const Duration(milliseconds: 280),
            builder: (_, focusNode) => TextField(
              controller: _controller,
              focusNode: focusNode,
              autofocus: false,
              maxLines: 3,
              minLines: 2,
              decoration: InputDecoration(
                hintText: l10n.todayQuickCaptureHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                ),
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
  String? _targetDate;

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
    _targetDate = widget.task.date;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _estCtrl.dispose();
    _customPomCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(String fallbackDate) async {
    final initialUtc = LogicalDate.parseYmdUtc(_targetDate ?? fallbackDate);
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
                '${l10n.todayRescheduleLabel}: ${_targetDate ?? '—'}',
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
                    onPressed: () => _pickDate(todayYmd),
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
