import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/utils/logical_date.dart';
import '../../data/local/database.dart';
import '../../data/repositories/calendar_events_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../shared/keyboard_spacer.dart';

class EventsScreen extends ConsumerWidget {
  const EventsScreen({
    super.key,
    required this.logicalTodayDate,
  });

  final String logicalTodayDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final eventsAsync = ref.watch(allCalendarEventsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.eventsScreenTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditorDialog(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.eventsAddButton),
      ),
      body: eventsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (events) {
          if (events.isEmpty) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: EdgeInsets.all(tokens.pagePadding),
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(tokens.cardPadding * 1.5),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.event_note_rounded,
                            size: 48,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.eventsEmptyTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.eventsEmptySubtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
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
                itemCount: events.length,
                separatorBuilder: (_, _) =>
                    SizedBox(height: tokens.itemSpacing),
                itemBuilder: (context, index) {
                  final ev = events[index];
                  return _EventCard(
                    event: ev,
                    onEdit: () => _openEditorDialog(context, ref, existing: ev),
                    onDelete: () => _confirmDelete(context, ref, ev),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openEditorDialog(
    BuildContext context,
    WidgetRef ref, {
    CalendarEvent? existing,
  }) async {
    final draft = await showDialog<_EventDraft>(
      context: context,
      builder: (_) => _EventEditorDialog(
        defaultDate: existing?.startDate ?? logicalTodayDate,
        existing: existing,
      ),
    );
    if (draft == null || !context.mounted) return;

    final repo = ref.read(calendarEventsRepositoryProvider);
    if (existing == null) {
      await repo.createEvent(
        title: draft.title,
        startDate: draft.startDate,
        endDate: draft.endDate,
        startTime: draft.startTime,
        endTime: draft.endTime,
        daysOfWeek: draft.daysOfWeek,
        note: draft.note,
      );
    } else {
      await repo.updateEvent(
        id: existing.id,
        title: draft.title,
        startDate: draft.startDate,
        endDate: draft.endDate,
        startTime: draft.startTime,
        endTime: draft.endTime,
        daysOfWeek: draft.daysOfWeek,
        note: draft.note,
      );
    }
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    CalendarEvent ev,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ev.title),
        content: Text(l10n.eventsDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.todayDeleteTaskTooltip),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await ref.read(calendarEventsRepositoryProvider).deleteEvent(ev.id);
      if (context.mounted) {
        ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      }
    }
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.onEdit,
    required this.onDelete,
  });

  final CalendarEvent event;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final days = event.daysOfWeek ?? const <int>[];

    final dateSpan = event.endDate != null && event.endDate != event.startDate
        ? '${event.startDate} → ${event.endDate}'
        : event.startDate;

    return Card(
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        child: Padding(
          padding: EdgeInsets.all(tokens.cardPadding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        event.startTime,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        event.endTime,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        dateSpan,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (days.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          for (final d in days)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.secondary
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _weekdayShort(l10n, d),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.secondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (event.note != null && event.note!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        event.note!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.todayDeleteTaskTooltip,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: theme.colorScheme.error,
                ),
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventDraft {
  const _EventDraft({
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.startTime,
    required this.endTime,
    required this.daysOfWeek,
    required this.note,
  });

  final String title;
  final String startDate;
  final String? endDate;
  final String startTime;
  final String endTime;
  final List<int>? daysOfWeek;
  final String? note;
}

class _EventEditorDialog extends StatefulWidget {
  const _EventEditorDialog({
    required this.defaultDate,
    this.existing,
  });

  final String defaultDate;
  final CalendarEvent? existing;

  @override
  State<_EventEditorDialog> createState() => _EventEditorDialogState();
}

class _EventEditorDialogState extends State<_EventEditorDialog> {
  static const _orderedWeekdays = [6, 7, 1, 2, 3, 4, 5];

  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late String _startDate;
  String? _endDate;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late final Set<int> _selectedDays;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _noteController = TextEditingController(text: existing?.note ?? '');
    _startDate = existing?.startDate ?? widget.defaultDate;
    _endDate = existing?.endDate;
    _startTime = _parseTime(existing?.startTime ?? '09:00');
    _endTime = _parseTime(existing?.endTime ?? '10:30');
    _selectedDays = {
      ...(existing?.daysOfWeek ?? const <int>[]),
    };
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  static TimeOfDay _parseTime(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return const TimeOfDay(hour: 9, minute: 0);
    return TimeOfDay(
      hour: (int.tryParse(parts[0]) ?? 9).clamp(0, 23),
      minute: (int.tryParse(parts[1]) ?? 0).clamp(0, 59),
    );
  }

  static String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _pickDate({required bool isStart}) async {
    final currentYmd = isStart ? _startDate : (_endDate ?? _startDate);
    final initial = LogicalDate.parseYmdUtc(currentYmd);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    final ymd = LogicalDate.formatYmd(picked);
    setState(() {
      if (isStart) {
        _startDate = ymd;
        if (_endDate != null && _endDate!.compareTo(_startDate) < 0) {
          _endDate = _startDate;
        }
      } else {
        _endDate = ymd.compareTo(_startDate) < 0 ? _startDate : ymd;
      }
    });
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startTime = picked;
      } else {
        _endTime = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEdit = widget.existing != null;

    return AlertDialog(
      title: Text(isEdit ? l10n.eventsEditTitle : l10n.eventsAddButton),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DelayedFocusField(
              enabled: !isEdit,
              delay: const Duration(milliseconds: 220),
              builder: (_, focusNode) => TextField(
                controller: _titleController,
                focusNode: focusNode,
                autofocus: false,
                decoration: InputDecoration(
                  hintText: l10n.eventsTitleHint,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickDate(isStart: true),
                    icon: const Icon(Icons.calendar_today_rounded, size: 16),
                    label: Text('${l10n.eventsStartDateLabel}: $_startDate'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickDate(isStart: false),
                    icon: const Icon(Icons.event_available_rounded, size: 16),
                    label: Text(
                      _endDate == null
                          ? l10n.eventsNoEndDate
                          : '${l10n.eventsEndDateLabel}: $_endDate',
                    ),
                  ),
                ),
                if (_endDate != null)
                  IconButton(
                    tooltip: l10n.eventsNoEndDate,
                    onPressed: () => setState(() => _endDate = null),
                    icon: const Icon(Icons.clear_rounded),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickTime(isStart: true),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '${l10n.eventsStartTimeLabel}: ${_formatTime(_startTime)}',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickTime(isStart: false),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '${l10n.eventsEndTimeLabel}: ${_formatTime(_endTime)}',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if ((_endDate == null || _endDate == _startDate)
                ? (_endTime.hour * 60 + _endTime.minute) <=
                    (_startTime.hour * 60 + _startTime.minute)
                : (_endTime.hour * 60 + _endTime.minute) ==
                    (_startTime.hour * 60 + _startTime.minute)) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '${l10n.eventsStartTimeLabel} (${_formatTime(_startTime)}) · '
                    '${l10n.eventsEndTimeLabel} (${_formatTime(_endTime)})',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
            ],
            Text(
              l10n.eventsRepeatDaysLabel,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final day in _orderedWeekdays)
                  FilterChip(
                    selected: _selectedDays.contains(day),
                    label: Text(_weekdayShort(l10n, day)),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedDays.add(day);
                        } else {
                          _selectedDays.remove(day);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: l10n.eventsNoteHint,
              ),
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
          onPressed: ((_endDate == null || _endDate == _startDate)
                  ? (_endTime.hour * 60 + _endTime.minute) <=
                      (_startTime.hour * 60 + _startTime.minute)
                  : (_endTime.hour * 60 + _endTime.minute) ==
                      (_startTime.hour * 60 + _startTime.minute))
              ? null
              : () {
                  final title = _titleController.text.trim();
                  if (title.isEmpty) return;
                  final startMins = _startTime.hour * 60 + _startTime.minute;
                  final endMins = _endTime.hour * 60 + _endTime.minute;
                  final isSameDay = _endDate == null || _endDate == _startDate;
                  if (isSameDay ? endMins <= startMins : endMins == startMins) {
                    return;
                  }
                  Navigator.of(context).pop(
                    _EventDraft(
                      title: title,
                      startDate: _startDate,
                      endDate: _endDate,
                      startTime: _formatTime(_startTime),
                      endTime: _formatTime(_endTime),
                      daysOfWeek: _selectedDays.isEmpty
                          ? null
                          : (_selectedDays.toList()..sort()),
                      note: _noteController.text.trim(),
                    ),
                  );
                },
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}

String _weekdayShort(AppLocalizations l10n, int isoWeekday) {
  return switch (isoWeekday) {
    1 => l10n.weekdayShortMon,
    2 => l10n.weekdayShortTue,
    3 => l10n.weekdayShortWed,
    4 => l10n.weekdayShortThu,
    5 => l10n.weekdayShortFri,
    6 => l10n.weekdayShortSat,
    _ => l10n.weekdayShortSun,
  };
}
