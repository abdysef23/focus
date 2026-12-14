import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/theme/design_directions.dart';
import '../../core/theme/project_visuals.dart';
import '../../core/utils/logical_date.dart';
import '../../data/repositories/calendar_events_repository.dart';
import '../../data/repositories/projects_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../today/today_providers.dart';
import 'keyboard_spacer.dart';

enum QuickAddKind { task, event }

enum QuickAddDestination { today, tomorrow, thisWeek, inbox, someday, pickDate }

/// Opens the unified Quick-Add sheet for both Tasks (`scheduled`, `this_week`,
/// `inbox`, `someday`) and Calendar Events (`calendar_events`).
///
/// Follows Progressive Disclosure: only `[Task | Event]`, title, and smart
/// destination chips are shown initially; estimate/project/priority/note expand
/// on icon tap, while time/recurrence fields appear only for Events.
Future<bool> showUnifiedQuickAddSheet(
  BuildContext context,
  WidgetRef ref, {
  required String todayDate,
  int weekStartDay = 6,
  QuickAddKind initialKind = QuickAddKind.task,
  QuickAddDestination initialDestination = QuickAddDestination.today,
  String? initialCustomDate,
  String? initialProjectId,
  String initialStartTime = '09:00',
  String initialEndTime = '10:00',
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _UnifiedQuickAddSheet(
      todayDate: todayDate,
      weekStartDay: weekStartDay,
      initialKind: initialKind,
      initialDestination: initialDestination,
      initialCustomDate: initialCustomDate,
      initialProjectId: initialProjectId,
      initialStartTime: initialStartTime,
      initialEndTime: initialEndTime,
    ),
  );
  return saved ?? false;
}

class _UnifiedQuickAddSheet extends ConsumerStatefulWidget {
  const _UnifiedQuickAddSheet({
    required this.todayDate,
    required this.weekStartDay,
    required this.initialKind,
    required this.initialDestination,
    this.initialCustomDate,
    this.initialProjectId,
    required this.initialStartTime,
    required this.initialEndTime,
  });

  final String todayDate;
  final int weekStartDay;
  final QuickAddKind initialKind;
  final QuickAddDestination initialDestination;
  final String? initialCustomDate;
  final String? initialProjectId;
  final String initialStartTime;
  final String initialEndTime;

  @override
  ConsumerState<_UnifiedQuickAddSheet> createState() =>
      _UnifiedQuickAddSheetState();
}

class _UnifiedQuickAddSheetState extends ConsumerState<_UnifiedQuickAddSheet> {
  final _titleCtrl = TextEditingController();
  final _titleFocus = FocusNode();
  final _estimateCtrl = TextEditingController();
  final _customPomCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  Timer? _focusTimer;
  bool _didSeedEstimate = false;

  late QuickAddKind _kind;
  late QuickAddDestination _destination;
  String? _customDate;
  String? _projectId;
  int _priority = 0;

  bool _showEstimateSection = false;
  bool _showProjectSection = false;
  bool _showPrioritySection = false;
  bool _showNoteSection = false;
  bool _saving = false;

  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  final Set<int> _repeatDays = <int>{};

  @override
  void initState() {
    super.initState();
    _kind = widget.initialKind;
    _destination = widget.initialDestination;
    _customDate = widget.initialCustomDate;
    _projectId = widget.initialProjectId;
    if (_projectId != null) {
      _showProjectSection = true;
    }
    _startTime = _parseTimeOfDay(widget.initialStartTime) ??
        const TimeOfDay(hour: 9, minute: 0);
    _endTime = _parseTimeOfDay(widget.initialEndTime) ??
        const TimeOfDay(hour: 10, minute: 0);
    _focusTimer = Timer(const Duration(milliseconds: 280), () {
      if (mounted) {
        _titleFocus.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _focusTimer?.cancel();
    _titleFocus.dispose();
    _titleCtrl.dispose();
    _estimateCtrl.dispose();
    _customPomCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  static TimeOfDay? _parseTimeOfDay(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return TimeOfDay(hour: h, minute: m);
  }

  static String _formatTimeOfDay(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _resolvedScheduledDate() {
    return switch (_destination) {
      QuickAddDestination.tomorrow => LogicalDate.addDays(widget.todayDate, 1),
      QuickAddDestination.pickDate => _customDate ?? widget.todayDate,
      _ => widget.todayDate,
    };
  }

  Future<void> _pickCustomDate() async {
    final baseUtc = LogicalDate.parseYmdUtc(_customDate ?? widget.todayDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(baseUtc.year, baseUtc.month, baseUtc.day),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _customDate = LogicalDate.formatYmd(picked);
      _destination = QuickAddDestination.pickDate;
    });
  }

  Future<void> _pickTime({required bool isStart}) async {
    final initial = isStart ? _startTime : _endTime;
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _startTime = picked;
        final startMin = picked.hour * 60 + picked.minute;
        final endMin = _endTime.hour * 60 + _endTime.minute;
        if (endMin <= startMin) {
          final nextEndMin = (startMin + 60).clamp(0, 23 * 60 + 59);
          _endTime = TimeOfDay(
            hour: nextEndMin ~/ 60,
            minute: nextEndMin % 60,
          );
        }
      } else {
        _endTime = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (_saving) return;
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);

    try {
      if (_kind == QuickAddKind.task) {
        final repo = ref.read(todayRepositoryProvider);
        final estMin = int.tryParse(_estimateCtrl.text.trim()) ?? 0;
        final customPom = int.tryParse(_customPomCtrl.text.trim());
        final note = _noteCtrl.text.trim();

        final String bucket;
        String? date;
        String? weekStart;
        switch (_destination) {
          case QuickAddDestination.today:
            bucket = 'scheduled';
            date = widget.todayDate;
          case QuickAddDestination.tomorrow:
            bucket = 'scheduled';
            date = LogicalDate.addDays(widget.todayDate, 1);
          case QuickAddDestination.pickDate:
            bucket = 'scheduled';
            date = _customDate ?? widget.todayDate;
          case QuickAddDestination.thisWeek:
            bucket = 'this_week';
            weekStart = LogicalDate.weekStartFor(
              widget.todayDate,
              weekStartDay: widget.weekStartDay,
            );
          case QuickAddDestination.inbox:
            bucket = 'inbox';
          case QuickAddDestination.someday:
            bucket = 'someday';
        }

        await repo.addTaskInBucket(
          title: title,
          bucket: bucket,
          date: date,
          plannedWeekStart: weekStart,
          projectId: _projectId,
          estimatedMinutes: estMin,
          customPomodoroMin: customPom,
          priority: _priority,
          note: note.isEmpty ? null : note,
        );
      } else {
        final eventsRepo = ref.read(calendarEventsRepositoryProvider);
        final startDate = _resolvedScheduledDate();
        final startStr = _formatTimeOfDay(_startTime);
        final endStr = _formatTimeOfDay(_endTime);
        final note = _noteCtrl.text.trim();

        await eventsRepo.createEvent(
          title: title,
          startDate: startDate,
          startTime: startStr,
          endTime: endStr,
          daysOfWeek:
              _repeatDays.isEmpty ? null : (_repeatDays.toList()..sort()),
          note: note.isEmpty ? null : note,
        );
      }

      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      if (!mounted) return;
      navigator.pop(true);
      messenger
        ?..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.quickAddSavedSnackbar),
            duration: const Duration(seconds: 2),
          ),
        );
    } on FrozenDayException {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger
        ?..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)),
        );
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
    final projectsAsync = ref.watch(projectsWithStatsStreamProvider(false));
    final projects = [
      for (final p in projectsAsync.value ?? const <ProjectWithStats>[])
        p.project,
    ];
    final settings = ref.watch(userSettingsStreamProvider).value;
    if (!_didSeedEstimate && settings != null) {
      _didSeedEstimate = true;
      if (_estimateCtrl.text.isEmpty && settings.defaultTaskEstimateMin > 0) {
        _estimateCtrl.text = '${settings.defaultTaskEstimateMin}';
      }
    }
    final defaultFocusMin = settings?.pomodoroFocusMin ?? 25;
    final localeName = Localizations.localeOf(context).toLanguageTag();

    return Padding(
      padding: EdgeInsets.all(tokens.pagePadding),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            SegmentedButton<QuickAddKind>(
              segments: [
                ButtonSegment(
                  value: QuickAddKind.task,
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: Text(l10n.quickAddTypeTask),
                ),
                ButtonSegment(
                  value: QuickAddKind.event,
                  icon: const Icon(Icons.event_rounded),
                  label: Text(l10n.quickAddTypeEvent),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (next) {
                setState(() {
                  _kind = next.first;
                  if (_kind == QuickAddKind.event &&
                      (_destination == QuickAddDestination.thisWeek ||
                          _destination == QuickAddDestination.inbox ||
                          _destination == QuickAddDestination.someday)) {
                    _destination = QuickAddDestination.today;
                  }
                });
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              focusNode: _titleFocus,
              autofocus: false,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: _kind == QuickAddKind.task
                    ? l10n.quickAddTitleHint
                    : l10n.eventsTitleHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.chipRadius),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  selected: _destination == QuickAddDestination.today,
                  label: Text(l10n.quickAddDestToday),
                  onSelected: (_) => setState(
                    () => _destination = QuickAddDestination.today,
                  ),
                ),
                ChoiceChip(
                  selected: _destination == QuickAddDestination.tomorrow,
                  label: Text(l10n.quickAddDestTomorrow),
                  onSelected: (_) => setState(
                    () => _destination = QuickAddDestination.tomorrow,
                  ),
                ),
                if (_kind == QuickAddKind.task) ...[
                  ChoiceChip(
                    selected: _destination == QuickAddDestination.thisWeek,
                    label: Text(l10n.quickAddDestThisWeek),
                    onSelected: (_) => setState(
                      () => _destination = QuickAddDestination.thisWeek,
                    ),
                  ),
                  ChoiceChip(
                    selected: _destination == QuickAddDestination.inbox,
                    label: Text(l10n.quickAddDestInbox),
                    onSelected: (_) => setState(
                      () => _destination = QuickAddDestination.inbox,
                    ),
                  ),
                  ChoiceChip(
                    selected: _destination == QuickAddDestination.someday,
                    label: Text(l10n.quickAddDestSomeday),
                    onSelected: (_) => setState(
                      () => _destination = QuickAddDestination.someday,
                    ),
                  ),
                ],
                ChoiceChip(
                  selected: _destination == QuickAddDestination.pickDate,
                  avatar: const Icon(Icons.calendar_month_rounded, size: 16),
                  label: Text(
                    _destination == QuickAddDestination.pickDate &&
                            _customDate != null
                        ? _customDate!
                        : l10n.quickAddDestPickDate,
                  ),
                  onSelected: (_) => _pickCustomDate(),
                ),
              ],
            ),
            if (_kind == QuickAddKind.task) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  IconButton.outlined(
                    tooltip: l10n.todayEstimatedMinutesLabel,
                    isSelected: _showEstimateSection,
                    onPressed: () => setState(
                      () => _showEstimateSection = !_showEstimateSection,
                    ),
                    icon: const Icon(Icons.timer_outlined, size: 20),
                  ),
                  const SizedBox(width: 6),
                  IconButton.outlined(
                    tooltip: l10n.todayProjectLabel,
                    isSelected: _showProjectSection || _projectId != null,
                    onPressed: () => setState(
                      () => _showProjectSection = !_showProjectSection,
                    ),
                    icon: const Icon(Icons.folder_outlined, size: 20),
                  ),
                  const SizedBox(width: 6),
                  IconButton.outlined(
                    tooltip: l10n.todayPriorityLabel,
                    isSelected: _showPrioritySection || _priority > 0,
                    onPressed: () => setState(
                      () => _showPrioritySection = !_showPrioritySection,
                    ),
                    icon: const Icon(Icons.flag_outlined, size: 20),
                  ),
                  const SizedBox(width: 6),
                  IconButton.outlined(
                    tooltip: l10n.todayTaskNoteHint,
                    isSelected: _showNoteSection,
                    onPressed: () => setState(
                      () => _showNoteSection = !_showNoteSection,
                    ),
                    icon: const Icon(Icons.notes_outlined, size: 20),
                  ),
                ],
              ),
              if (_showEstimateSection) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _estimateCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.todayEstimatedMinutesLabel,
                          hintText: '$defaultFocusMin',
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(tokens.chipRadius),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _customPomCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.todayCustomPomodoroLabel,
                          hintText: '$defaultFocusMin',
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(tokens.chipRadius),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (_showProjectSection) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      selected: _projectId == null,
                      label: Text(l10n.todayNoProject),
                      onSelected: (_) => setState(() => _projectId = null),
                    ),
                    for (final project in projects)
                      ChoiceChip(
                        selected: _projectId == project.id,
                        avatar: Icon(
                          ProjectVisuals.iconForKey(project.icon),
                          size: 16,
                          color: ProjectVisuals.parseColor(project.colorHex),
                        ),
                        label: Text(project.name),
                        onSelected: (_) =>
                            setState(() => _projectId = project.id),
                      ),
                  ],
                ),
              ],
              if (_showPrioritySection) ...[
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: [
                    ButtonSegment(
                      value: 0,
                      label: Text(l10n.todayPriorityNone),
                    ),
                    const ButtonSegment(value: 1, label: Text('!')),
                    const ButtonSegment(value: 2, label: Text('!!')),
                    const ButtonSegment(value: 3, label: Text('!!!')),
                  ],
                  selected: {_priority},
                  onSelectionChanged: (s) =>
                      setState(() => _priority = s.first),
                ),
              ],
              if (_showNoteSection) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: _noteCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: l10n.todayTaskNoteHint,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(tokens.chipRadius),
                    ),
                  ),
                ),
              ],
            ] else ...[
              // Event-only fields (strictly hidden when Task is selected).
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickTime(isStart: true),
                      icon: const Icon(Icons.schedule_rounded, size: 18),
                      label: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${l10n.eventsStartTimeLabel}: ${_formatTimeOfDay(_startTime)}',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickTime(isStart: false),
                      icon: const Icon(Icons.schedule_outlined, size: 18),
                      label: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${l10n.eventsEndTimeLabel}: ${_formatTimeOfDay(_endTime)}',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                l10n.eventsRepeatDaysLabel,
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final isoDay in const [6, 7, 1, 2, 3, 4, 5])
                    FilterChip(
                      selected: _repeatDays.contains(isoDay),
                      label: Text(_weekdayShortLabel(isoDay, localeName)),
                      onSelected: (sel) {
                        setState(() {
                          if (sel) {
                            _repeatDays.add(isoDay);
                          } else {
                            _repeatDays.remove(isoDay);
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _noteCtrl,
                decoration: InputDecoration(
                  hintText: l10n.eventsNoteHint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(tokens.chipRadius),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _saving ? null : _submit,
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.saveAction),
            ),
            const KeyboardInsetSpacer(),
          ],
        ),
      ),
    );
  }

  static String _weekdayShortLabel(int isoWeekday, String localeName) {
    // 2024-01-01 was a Monday (isoWeekday = 1).
    final dt = DateTime.utc(2024, 1, isoWeekday);
    return DateFormat.E(localeName).format(dt);
  }
}
