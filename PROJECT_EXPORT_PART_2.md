# Project Code Export for AI Review (Part 2 of 3)

---

## lib/features/challenges/challenges_providers.dart
- **Path:** lib/features/challenges/challenges_providers.dart

`dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/challenges_repository.dart';

final challengesSummaryProvider =
    StreamProvider.family<List<ChallengeWithLogs>, String>((ref, todayDate) {
  return ref
      .watch(challengesRepositoryProvider)
      .watchChallengesWithSummary(todayDate);
});

final challengeDetailProvider = StreamProvider.family<ChallengeWithLogs?,
    ({String challengeId, String todayDate})>((ref, args) {
  return ref.watch(challengesRepositoryProvider).watchChallengeDetail(
        challengeId: args.challengeId,
        todayDate: args.todayDate,
      );
});

final challengeSuggestedScoreProvider =
    FutureProvider.family<int, String>((ref, todayDate) {
  return ref
      .watch(challengesRepositoryProvider)
      .computeSuggestedScoreForDate(todayDate);
});

`

---

## lib/features/challenges/challenges_screen.dart
- **Path:** lib/features/challenges/challenges_screen.dart

`dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/utils/logical_date.dart';
import '../../data/repositories/challenges_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../today/today_providers.dart';
import 'challenge_detail_screen.dart';
import 'challenges_providers.dart';

class ChallengesScreen extends ConsumerWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final todayAsync = ref.watch(logicalTodayProvider);

    return todayAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(err.toString())),
      data: (todayDate) {
        final summaryAsync = ref.watch(challengesSummaryProvider(todayDate));
        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openCreateDialog(context, ref, todayDate),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.challengesAddButton),
          ),
          body: summaryAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text(err.toString())),
            data: (items) {
              if (items.isEmpty) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Padding(
                      padding: EdgeInsets.all(tokens.pagePadding),
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding * 1.5),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.emoji_events_outlined,
                                size: 48,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                l10n.challengesEmptyTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.challengesEmptySubtitle,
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
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      tokens.pagePadding,
                      tokens.pagePadding,
                      tokens.pagePadding,
                      96,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        SizedBox(height: tokens.itemSpacing),
                    itemBuilder: (context, index) {
                      final entry = items[index];
                      final challenge = entry.challenge;
                      final todayLog = entry.logs
                          .where((l) => l.date == todayDate)
                          .firstOrNull;
                      final avgText = entry.averageScore == null
                          ? '—'
                          : entry.averageScore!.toStringAsFixed(1);

                      return Card(
                        child: InkWell(
                          borderRadius:
                              BorderRadius.circular(tokens.cardRadius),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ChallengeDetailScreen(
                                challengeId: challenge.id,
                                todayDate: todayDate,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(tokens.cardPadding),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        challenge.title,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: (challenge.isActive
                                                ? tokens.successColor
                                                : theme.colorScheme
                                                    .onSurfaceVariant)
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(
                                          tokens.chipRadius,
                                        ),
                                      ),
                                      child: Text(
                                        challenge.isActive
                                            ? l10n.challengesActiveStatus
                                            : l10n.challengesPausedStatus,
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: challenge.isActive
                                              ? tokens.successColor
                                              : theme
                                                  .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      '${challenge.startDate} → ${challenge.endDate}',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: tokens.itemSpacing * 0.75),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _Badge(
                                      icon: Icons.local_fire_department_rounded,
                                      color: tokens.streakColor,
                                      text: l10n.todayStreakLabel(
                                        entry.currentStreak,
                                      ),
                                    ),
                                    _Badge(
                                      icon: Icons.analytics_outlined,
                                      color: theme.colorScheme.primary,
                                      text: l10n.challengesAverageLabel(avgText),
                                    ),
                                    if (todayLog != null)
                                      _Badge(
                                        icon: Icons.star_rounded,
                                        color: tokens.successColor,
                                        text: '${todayLog.score} / 10',
                                      ),
                                  ],
                                ),
                              ],
                            ),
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
      },
    );
  }

  Future<void> _openCreateDialog(
    BuildContext context,
    WidgetRef ref,
    String todayDate,
  ) async {
    final settings = await ref.read(todayRepositoryProvider).ensureSettings();
    if (!context.mounted) return;
    final draft = await showDialog<_ChallengeDraft>(
      context: context,
      builder: (_) => _CreateChallengeDialog(
        defaultThreshold: settings.streakThresholdDefault,
      ),
    );
    if (draft == null) return;
    await ref.read(challengesRepositoryProvider).createChallenge(
          title: draft.title,
          startDate: todayDate,
          endDate: LogicalDate.addDays(todayDate, draft.durationDays - 1),
          streakThreshold: draft.threshold,
        );
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(tokens.chipRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChallengeDraft {
  const _ChallengeDraft({
    required this.title,
    required this.durationDays,
    required this.threshold,
  });

  final String title;
  final int durationDays;
  final int threshold;
}

class _CreateChallengeDialog extends StatefulWidget {
  const _CreateChallengeDialog({required this.defaultThreshold});

  final int defaultThreshold;

  @override
  State<_CreateChallengeDialog> createState() => _CreateChallengeDialogState();
}

class _CreateChallengeDialogState extends State<_CreateChallengeDialog> {
  final _titleController = TextEditingController();
  int _durationDays = 30;
  late double _threshold;

  @override
  void initState() {
    super.initState();
    _threshold = widget.defaultThreshold.toDouble();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.challengesDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: InputDecoration(hintText: l10n.challengesTitleHint),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.challengesDurationDaysLabel,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final days in [7, 14, 30, 40, 90])
                  ChoiceChip(
                    selected: _durationDays == days,
                    label: Text('$days'),
                    onSelected: (_) => setState(() => _durationDays = days),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(l10n.challengesThresholdLabel)),
                Text('${_threshold.round()} / 10'),
              ],
            ),
            Slider(
              value: _threshold,
              min: 0,
              max: 10,
              divisions: 10,
              label: '${_threshold.round()}',
              onChanged: (v) => setState(() => _threshold = v),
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
            final title = _titleController.text.trim();
            if (title.isEmpty) return;
            Navigator.of(context).pop(
              _ChallengeDraft(
                title: title,
                durationDays: _durationDays,
                threshold: _threshold.round(),
              ),
            );
          },
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}

`

---

## lib/features/events/events_screen.dart
- **Path:** lib/features/events/events_screen.dart

`dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/utils/logical_date.dart';
import '../../data/local/database.dart';
import '../../data/repositories/calendar_events_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';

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
    if (draft == null) return;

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
    if (confirmed == true) {
      await ref.read(calendarEventsRepositoryProvider).deleteEvent(ev.id);
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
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
            TextField(
              controller: _titleController,
              autofocus: !isEdit,
              decoration: InputDecoration(
                hintText: l10n.eventsTitleHint,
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
          onPressed: () {
            final title = _titleController.text.trim();
            if (title.isEmpty) return;
            Navigator.of(context).pop(
              _EventDraft(
                title: title,
                startDate: _startDate,
                endDate: _endDate,
                startTime: _formatTime(_startTime),
                endTime: _formatTime(_endTime),
                daysOfWeek:
                    _selectedDays.isEmpty ? null : (_selectedDays.toList()..sort()),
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

`

---

## lib/features/goals/goals_screen.dart
- **Path:** lib/features/goals/goals_screen.dart

`dart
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
      if (subTitle == null) return;
      try {
        await ref.read(todayRepositoryProvider).addTaskInBucket(
              title: subTitle,
              bucket: parent.bucket,
              date: parent.date,
              plannedWeekStart: parent.plannedWeekStart,
              parentTaskId: parent.id,
              projectId: project.id,
            );
        ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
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
                                  tooltip: l10n.todayStartPomodoro,
                                  icon: Icon(
                                    Icons.play_circle_filled_rounded,
                                    color: theme.colorScheme.primary,
                                  ),
                                  onPressed: () async {
                                    await ref
                                        .read(timerControllerProvider.notifier)
                                        .startOrSwitchTask(
                                          taskId: task.id,
                                          taskTitle: task.title,
                                          projectId: task.projectId,
                                          customPomodoroMin:
                                              task.customPomodoroMin,
                                        );
                                    if (context.mounted) {
                                      await Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const FocusTimerScreen(),
                                        ),
                                      );
                                    }
                                  },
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
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: InputDecoration(hintText: l10n.hubProjectNameHint),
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

`

---

## lib/features/hub/inbox_screen.dart
- **Path:** lib/features/hub/inbox_screen.dart

`dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/theme/project_visuals.dart';
import '../../core/utils/logical_date.dart';
import '../../data/local/database.dart';
import '../../data/repositories/inbox_repository.dart';
import '../../data/repositories/projects_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../today/today_providers.dart';

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  final _quickController = TextEditingController();
  String? _quickProjectId;
  int _quickEstMinutes = 25;

  @override
  void dispose() {
    _quickController.dispose();
    super.dispose();
  }

  Future<void> _submitQuickAdd() async {
    final text = _quickController.text.trim();
    if (text.isEmpty) return;
    _quickController.clear();
    await ref.read(inboxRepositoryProvider).addInboxItem(
          title: text,
          projectId: _quickProjectId,
          estimatedMinutes: _quickEstMinutes,
        );
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
  }

  Future<void> _scheduleItem(
    BuildContext context,
    TaskItem item,
    String targetDate,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(inboxRepositoryProvider).scheduleToDate(
            inboxItemId: item.id,
            targetDate: targetDate,
          );
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text(l10n.inboxScheduledSnackbar(targetDate))),
        );
    } on FrozenDayException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)),
        );
    }
  }

  Future<void> _pickDateAndSchedule(
    BuildContext context,
    TaskItem item,
    String todayDate,
  ) async {
    final initialUtc = LogicalDate.parseYmdUtc(todayDate);
    final initial = DateTime(initialUtc.year, initialUtc.month, initialUtc.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.subtract(const Duration(days: 7)),
      lastDate: initial.add(const Duration(days: 365)),
    );
    if (picked == null || !context.mounted) return;
    await _scheduleItem(context, item, LogicalDate.formatYmd(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final inboxAsync = ref.watch(inboxItemsStreamProvider);
    final projectsAsync = ref.watch(projectsWithStatsStreamProvider(false));
    final todayAsync = ref.watch(logicalTodayProvider);
    final cutoffHour =
        ref.watch(userSettingsStreamProvider).value?.dayCutoffHour ?? 4;
    final todayDate = todayAsync.value ??
        LogicalDate.computeLogicalDate(DateTime.now(), cutoffHour);
    final projects = [
      for (final p in projectsAsync.value ?? const <ProjectWithStats>[])
        p.project,
    ];
    final projectById = {for (final p in projects) p.id: p};

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inboxTitle)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  tokens.pagePadding,
                  tokens.pagePadding,
                  tokens.pagePadding,
                  tokens.itemSpacing * 0.5,
                ),
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(tokens.cardPadding * 0.8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _quickController,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _submitQuickAdd(),
                                decoration: InputDecoration(
                                  hintText: l10n.inboxAddHint,
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                            IconButton(
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              onPressed: _submitQuickAdd,
                              icon: Icon(
                                Icons.add_circle_rounded,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final mins in [0, 25, 50, 90]) ...[
                                ChoiceChip(
                                  selected: _quickEstMinutes == mins,
                                  label: Text(mins == 0 ? '—' : '${mins}m'),
                                  visualDensity: VisualDensity.compact,
                                  onSelected: (_) =>
                                      setState(() => _quickEstMinutes = mins),
                                ),
                                const SizedBox(width: 6),
                              ],
                              if (projects.isNotEmpty)
                                DropdownButton<String?>(
                                  value: _quickProjectId,
                                  underline: const SizedBox.shrink(),
                                  hint: Text(l10n.todayNoProject),
                                  items: [
                                    DropdownMenuItem<String?>(
                                      value: null,
                                      child: Text(l10n.todayNoProject),
                                    ),
                                    for (final p in projects)
                                      DropdownMenuItem<String?>(
                                        value: p.id,
                                        child: Text(p.name),
                                      ),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _quickProjectId = v),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: inboxAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text(err.toString())),
                  data: (items) {
                    if (items.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.pagePadding),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: 48,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                l10n.inboxEmptyTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.inboxEmptySubtitle,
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

                    return ListView.separated(
                      padding: EdgeInsets.all(tokens.pagePadding),
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          SizedBox(height: tokens.itemSpacing * 0.75),
                      itemBuilder: (ctx, i) {
                        final item = items[i];
                        final project = item.projectId != null
                            ? projectById[item.projectId!]
                            : null;
                        return Card(
                          child: Padding(
                            padding: EdgeInsets.all(tokens.cardPadding * 0.8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style:
                                            theme.textTheme.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (project != null ||
                                          item.estimatedMinutes > 0) ...[
                                        const SizedBox(height: 4),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: [
                                            if (project != null)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: ProjectVisuals
                                                          .parseColor(
                                                    project.colorHex,
                                                  ).withValues(alpha: 0.14),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    tokens.chipRadius,
                                                  ),
                                                ),
                                                child: Text(
                                                  project.name,
                                                  style: theme
                                                      .textTheme.labelSmall,
                                                ),
                                              ),
                                            if (item.estimatedMinutes > 0)
                                              Text(
                                                '${item.estimatedMinutes}m',
                                                style: theme
                                                    .textTheme.labelSmall
                                                    ?.copyWith(
                                                  color: theme.colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: l10n.inboxScheduleTodayAction,
                                  constraints: const BoxConstraints(
                                    minWidth: 48,
                                    minHeight: 48,
                                  ),
                                  icon: Icon(
                                    Icons.today_rounded,
                                    color: theme.colorScheme.primary,
                                  ),
                                  onPressed: () =>
                                      _scheduleItem(ctx, item, todayDate),
                                ),
                                IconButton(
                                  tooltip: l10n.inboxScheduleToDayAction,
                                  constraints: const BoxConstraints(
                                    minWidth: 48,
                                    minHeight: 48,
                                  ),
                                  icon: const Icon(Icons.event_rounded),
                                  onPressed: () => _pickDateAndSchedule(
                                    ctx,
                                    item,
                                    todayDate,
                                  ),
                                ),
                                IconButton(
                                  tooltip: l10n.todayDeleteTaskTooltip,
                                  constraints: const BoxConstraints(
                                    minWidth: 48,
                                    minHeight: 48,
                                  ),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                  ),
                                  onPressed: () async {
                                    await ref
                                        .read(inboxRepositoryProvider)
                                        .softDeleteInboxItem(item.id);
                                    ref
                                        .read(syncControllerProvider.notifier)
                                        .scheduleInactivitySync();
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

`

---

## lib/features/hub/tasks_hub_screen.dart
- **Path:** lib/features/hub/tasks_hub_screen.dart

`dart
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
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: InputDecoration(hintText: l10n.hubProjectNameHint),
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
                  trailing: IconButton(
                    icon: const Icon(Icons.play_arrow_rounded),
                    onPressed: () async {
                      await ref
                          .read(timerControllerProvider.notifier)
                          .startOrSwitchTask(
                            taskId: item.task.id,
                            taskTitle: item.task.title,
                            projectId: item.task.projectId,
                            customPomodoroMin: item.task.customPomodoroMin,
                          );
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const FocusTimerScreen(),
                        ),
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
                            ? IconButton(
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                icon: const Icon(Icons.play_arrow_rounded),
                                onPressed: () async {
                                  await ref
                                      .read(timerControllerProvider.notifier)
                                      .startOrSwitchTask(
                                        taskId: item.task.id,
                                        taskTitle: item.task.title,
                                        projectId: item.task.projectId,
                                        customPomodoroMin:
                                            item.task.customPomodoroMin,
                                      );
                                  if (!ctx.mounted) return;
                                  Navigator.of(ctx).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const FocusTimerScreen(),
                                    ),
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

`

---

## lib/features/planning/planning_screen.dart
- **Path:** lib/features/planning/planning_screen.dart

`dart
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
                          onPrevWeek: () => setState(() => _weekOffset -= 1),
                          onNextWeek: () => setState(() => _weekOffset += 1),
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
        (bucket: 'this_week', plannedWeekStart: currentWeekStart),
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
                    if (project != null || task.estimatedMinutes > 0)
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
                            if (task.estimatedMinutes > 0)
                              Text(
                                '${task.estimatedMinutes}m',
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
                  tooltip: l10n.todayStartPomodoro,
                  icon: Icon(
                    Icons.play_circle_filled_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  onPressed: () async {
                    await ref
                        .read(timerControllerProvider.notifier)
                        .startOrSwitchTask(
                          taskId: task.id,
                          taskTitle: task.title,
                          projectId: task.projectId,
                          customPomodoroMin: task.customPomodoroMin,
                        );
                    if (context.mounted) {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const FocusTimerScreen(),
                        ),
                      );
                    }
                  },
                ),
              ],
              IconButton(
                tooltip: l10n.todayDeleteTaskTooltip,
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                onPressed: () => softDelete(task.id),
              ),
            ],
          ),
          if (item.hasSubtasks) ...[
            const SizedBox(height: 4),
            for (final sub in item.subtasks)
              InkWell(
                onTap: () => toggle(sub.id, !sub.isCompleted),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 20),
                  child: Row(
                    children: [
                      Checkbox(
                        value: sub.isCompleted,
                        onChanged: (v) => toggle(sub.id, v ?? false),
                      ),
                      Expanded(
                        child: Text(
                          sub.title,
                          style: theme.textTheme.bodySmall?.copyWith(
                            decoration: sub.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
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

`

---

## lib/features/planning/widgets/visual_calendar_grid.dart
- **Path:** lib/features/planning/widgets/visual_calendar_grid.dart

`dart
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
                    final endH = (h + 1).clamp(0, 23);
                    final endStr = '${endH.toString().padLeft(2, '0')}:00';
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
                if (sMin == null || eMin == null || eMin <= sMin) {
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

`

---

## lib/features/recurring/recurring_tasks_screen.dart
- **Path:** lib/features/recurring/recurring_tasks_screen.dart

`dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../today/today_providers.dart';

class RecurringTasksScreen extends ConsumerWidget {
  const RecurringTasksScreen({
    super.key,
    required this.logicalTodayDate,
  });

  final String logicalTodayDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final templatesAsync = ref.watch(recurringTemplatesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.recurringTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateDialog(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.recurringAddButton),
      ),
      body: templatesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (templates) {
          if (templates.isEmpty) {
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
                            Icons.repeat_rounded,
                            size: 48,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.recurringEmptyTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.recurringEmptySubtitle,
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
                itemCount: templates.length,
                separatorBuilder: (_, _) =>
                    SizedBox(height: tokens.itemSpacing),
                itemBuilder: (context, index) {
                  final item = templates[index];
                  final template = item.template;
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
                                  template.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Switch(
                                value: template.isActive,
                                onChanged: (val) async {
                                  await ref
                                      .read(todayRepositoryProvider)
                                      .toggleRecurringTemplateActive(
                                        template.id,
                                        val,
                                      );
                                  ref
                                      .read(syncControllerProvider.notifier)
                                      .scheduleInactivitySync();
                                },
                              ),
                              IconButton(
                                tooltip: l10n.todayDeleteTaskTooltip,
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () async {
                                  await ref
                                      .read(todayRepositoryProvider)
                                      .softDeleteRecurringTemplate(template.id);
                                  ref
                                      .read(syncControllerProvider.notifier)
                                      .scheduleInactivitySync();
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context)
                                    ..clearSnackBars()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(l10n.recurringDeleted),
                                      ),
                                    );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (template.daysOfWeek.length == 7)
                                Chip(
                                  label: Text(l10n.recurringEveryDayLabel),
                                  visualDensity: VisualDensity.compact,
                                )
                              else
                                for (final day in template.daysOfWeek)
                                  Chip(
                                    label: Text(_weekdayLabel(l10n, day)),
                                    visualDensity: VisualDensity.compact,
                                  ),
                            ],
                          ),
                          if (item.subtasks.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            for (final sub in item.subtasks)
                              Padding(
                                padding:
                                    const EdgeInsetsDirectional.only(start: 8),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.subdirectory_arrow_right_rounded,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(child: Text(sub.title)),
                                  ],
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

  Future<void> _openCreateDialog(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<_RecurringDraft>(
      context: context,
      builder: (_) => const _CreateRecurringDialog(),
    );
    if (result != null && result.title.isNotEmpty) {
      await ref.read(todayRepositoryProvider).createRecurringTemplate(
            title: result.title,
            daysOfWeek: result.daysOfWeek,
            subtaskTitles: result.subtasks,
            currentTodayDate: logicalTodayDate,
          );
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    }
  }
}

String _weekdayLabel(AppLocalizations l10n, int isoWeekday) =>
    switch (isoWeekday) {
      1 => l10n.weekdayShortMon,
      2 => l10n.weekdayShortTue,
      3 => l10n.weekdayShortWed,
      4 => l10n.weekdayShortThu,
      5 => l10n.weekdayShortFri,
      6 => l10n.weekdayShortSat,
      _ => l10n.weekdayShortSun,
    };

class _RecurringDraft {
  const _RecurringDraft({
    required this.title,
    required this.daysOfWeek,
    required this.subtasks,
  });

  final String title;
  final List<int> daysOfWeek;
  final List<String> subtasks;
}

class _CreateRecurringDialog extends StatefulWidget {
  const _CreateRecurringDialog();

  @override
  State<_CreateRecurringDialog> createState() => _CreateRecurringDialogState();
}

class _CreateRecurringDialogState extends State<_CreateRecurringDialog> {
  static const _orderedWeekdays = [6, 7, 1, 2, 3, 4, 5];

  final _titleController = TextEditingController();
  final _subController = TextEditingController();
  final _selectedDays = <int>{1, 2, 3, 4, 5, 6, 7};
  final _subtasks = <String>[];

  @override
  void dispose() {
    _titleController.dispose();
    _subController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.recurringDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: l10n.recurringTitleHint,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.recurringDaysLabel,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final day in _orderedWeekdays)
                  FilterChip(
                    selected: _selectedDays.contains(day),
                    label: Text(_weekdayLabel(l10n, day)),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedDays.add(day);
                        } else if (_selectedDays.length > 1) {
                          _selectedDays.remove(day);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              l10n.recurringSubtasksLabel,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _subController,
                    decoration: InputDecoration(
                      hintText: l10n.recurringAddSubtaskHint,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () {
                    final text = _subController.text.trim();
                    if (text.isEmpty) return;
                    setState(() {
                      _subtasks.add(text);
                      _subController.clear();
                    });
                  },
                  child: Text(l10n.recurringAddSubtaskButton),
                ),
              ],
            ),
            if (_subtasks.isNotEmpty) ...[
              const SizedBox(height: 8),
              for (var i = 0; i < _subtasks.length; i++)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(_subtasks[i]),
                  trailing: IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () => setState(() => _subtasks.removeAt(i)),
                  ),
                ),
            ],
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
            final title = _titleController.text.trim();
            if (title.isEmpty) return;
            Navigator.of(context).pop(
              _RecurringDraft(
                title: title,
                daysOfWeek: _selectedDays.toList(),
                subtasks: List.of(_subtasks),
              ),
            );
          },
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}

`

---

## lib/features/search/search_screen.dart
- **Path:** lib/features/search/search_screen.dart

`dart
import 'dart:async';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/utils/notes_helper.dart';
import '../../data/local/database.dart';
import '../../data/local/database_provider.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/projects_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../hub/inbox_screen.dart';
import '../timer/focus_timer_screen.dart';
import '../timer/timer_controller.dart';
import '../today/widgets/today_sheets.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _queryCtrl = TextEditingController();
  Timer? _debounce;
  String _debouncedQuery = '';
  Future<_SearchResults>? _searchFuture;

  @override
  void dispose() {
    _debounce?.cancel();
    _queryCtrl.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      final trimmed = value.trim();
      setState(() {
        _debouncedQuery = trimmed;
        _searchFuture = trimmed.isEmpty ? null : _runSearch(trimmed);
      });
    });
  }

  Future<_SearchResults> _runSearch(String q) async {
    final db = ref.read(appDatabaseProvider);
    final userId = ref.read(activeUserIdProvider);
    final normalizedTag = NotesHelper.normalizeTag(q.replaceFirst('#', ''));
    final escaped = _escapeLike(q.toLowerCase());
    final pattern = '%$escaped%';
    final tagPattern =
        normalizedTag.isNotEmpty ? '%${_escapeLike(normalizedTag)}%' : pattern;

    final taskRows = await db.customSelect(
      '''
      SELECT *
      FROM tasks
      WHERE user_id = ?
        AND deleted_at IS NULL
        AND bucket != 'inbox'
        AND (LOWER(title) LIKE ? ESCAPE '\\' OR LOWER(COALESCE(note, '')) LIKE ? ESCAPE '\\')
      ORDER BY COALESCE(date, planned_week_start, '') DESC, created_at DESC
      LIMIT 50
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(pattern),
        Variable.withString(pattern),
      ],
    ).get();

    final inboxRows = await db.customSelect(
      '''
      SELECT *
      FROM tasks
      WHERE user_id = ?
        AND deleted_at IS NULL
        AND bucket = 'inbox'
        AND is_completed = 0
        AND (LOWER(title) LIKE ? ESCAPE '\\' OR LOWER(COALESCE(note, '')) LIKE ? ESCAPE '\\')
      ORDER BY created_at DESC
      LIMIT 50
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(pattern),
        Variable.withString(pattern),
      ],
    ).get();

    final logRows = await db.customSelect(
      '''
      SELECT *
      FROM daily_logs
      WHERE user_id = ?
        AND deleted_at IS NULL
        AND (LOWER(notes_text) LIKE ? ESCAPE '\\' OR LOWER(extracted_tags) LIKE ? ESCAPE '\\')
      ORDER BY date DESC
      LIMIT 50
      ''',
      variables: [
        Variable.withString(userId),
        Variable.withString(pattern),
        Variable.withString(tagPattern),
      ],
    ).get();

    return _SearchResults(
      tasks: [for (final r in taskRows) db.tasks.map(r.data)],
      inboxItems: [for (final r in inboxRows) db.tasks.map(r.data)],
      logs: [for (final r in logRows) db.dailyLogs.map(r.data)],
    );
  }

  static String _escapeLike(String input) => input
      .replaceAll('\\', '\\\\')
      .replaceAll('%', '\\%')
      .replaceAll('_', '\\_');

  Future<void> _onTapTask(TaskItem task) async {
    final l10n = AppLocalizations.of(context);
    final projects = [
      for (final p
          in ref.read(projectsWithStatsStreamProvider(false)).value ??
              const <ProjectWithStats>[])
        p.project,
    ];
    final result = await showTaskEditorSheet(
      context,
      task: task,
      projects: projects,
    );
    if (result == null) return;
    try {
      await ref.read(todayRepositoryProvider).updateTask(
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
        await ref.read(todayRepositoryProvider).rescheduleTaskDate(
              taskId: task.id,
              targetDate: result.rescheduleDate!,
            );
      }
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
      if (mounted) {
        setState(() {
          _searchFuture = _runSearch(_debouncedQuery);
        });
      }
    } on FrozenDayException {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)));
    }
  }

  Future<void> _onTapLog(DailyLog log) async {
    final l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(log.date),
        content: SingleChildScrollView(
          child: SelectableText(log.notesText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dCtx).pop(),
            child: Text(l10n.timerCloseButton),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.searchTitle),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(tokens.pagePadding),
                child: TextField(
                  controller: _queryCtrl,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(tokens.cardRadius),
                    ),
                  ),
                  onChanged: _onQueryChanged,
                ),
              ),
              Expanded(
                child: _debouncedQuery.isEmpty
                    ? Center(child: Text(l10n.searchEmptyPrompt))
                    : FutureBuilder<_SearchResults>(
                        future: _searchFuture,
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          final res = snapshot.data!;
                          if (res.isEmpty) {
                            return Center(child: Text(l10n.searchNoResults));
                          }

                          return ListView(
                            padding: EdgeInsets.all(tokens.pagePadding),
                            children: [
                              if (res.tasks.isNotEmpty) ...[
                                Text(
                                  l10n.todayTasksSectionTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                for (final t in res.tasks)
                                  Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      title: Text(t.title),
                                      subtitle: Text(t.date ?? ''),
                                      onTap: () => _onTapTask(t),
                                      trailing: t.isCompleted
                                          ? Icon(
                                              Icons.check_circle_rounded,
                                              color: tokens.successColor,
                                            )
                                          : IconButton(
                                              icon: const Icon(
                                                Icons.play_arrow_rounded,
                                              ),
                                              onPressed: () async {
                                                final timerCtrl = ref.read(
                                                  timerControllerProvider
                                                      .notifier,
                                                );
                                                final hasActive = ref
                                                    .read(
                                                      timerControllerProvider,
                                                    )
                                                    .hasActiveSession;
                                                if (hasActive) {
                                                  await timerCtrl.switchTask(
                                                    newTaskId: t.id,
                                                    newTaskTitle: t.title,
                                                    newProjectId: t.projectId,
                                                  );
                                                } else {
                                                  await timerCtrl.start(
                                                    taskId: t.id,
                                                    taskTitle: t.title,
                                                    projectId: t.projectId,
                                                    plannedMinutes:
                                                        t.customPomodoroMin,
                                                  );
                                                }
                                                if (!context.mounted) return;
                                                Navigator.of(context).push(
                                                  MaterialPageRoute<void>(
                                                    builder: (_) =>
                                                        const FocusTimerScreen(),
                                                  ),
                                                );
                                              },
                                            ),
                                    ),
                                  ),
                                SizedBox(height: tokens.itemSpacing),
                              ],
                              if (res.inboxItems.isNotEmpty) ...[
                                Text(
                                  l10n.hubSmartInbox,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                for (final item in res.inboxItems)
                                  Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      title: Text(item.title),
                                      trailing: const Icon(
                                        Icons.chevron_right_rounded,
                                      ),
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => const InboxScreen(),
                                        ),
                                      ),
                                    ),
                                  ),
                                SizedBox(height: tokens.itemSpacing),
                              ],
                              if (res.logs.isNotEmpty) ...[
                                Text(
                                  l10n.todayNotesTitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                for (final l in res.logs)
                                  Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      title: Text(l.date),
                                      subtitle: Text(
                                        l.notesText,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      onTap: () => _onTapLog(l),
                                    ),
                                  ),
                              ],
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchResults {
  const _SearchResults({
    required this.tasks,
    required this.inboxItems,
    required this.logs,
  });

  final List<TaskItem> tasks;
  final List<TaskItem> inboxItems;
  final List<DailyLog> logs;

  bool get isEmpty => tasks.isEmpty && inboxItems.isEmpty && logs.isEmpty;
}

`

---

## lib/features/settings/settings_screen.dart
- **Path:** lib/features/settings/settings_screen.dart

`dart
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/l10n/locale_provider.dart';
import '../../core/theme/design_directions.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../data/local/database.dart';
import '../../data/local/database_provider.dart';
import '../../data/local/local_backup_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_dialog.dart';
import '../recurring/recurring_tasks_screen.dart';
import '../timer/timer_controller.dart';
import '../today/today_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({
    super.key,
    this.onBackToToday,
  });

  final VoidCallback? onBackToToday;

  Future<String> _readDbSizeFormatted() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final f = File(p.join(docs.path, 'muhasabat_al_nafs.sqlite'));
      if (await f.exists()) {
        final bytes = await f.length();
        if (bytes < 1024) return '$bytes B';
        if (bytes < 1024 * 1024) {
          return '${(bytes / 1024).toStringAsFixed(1)} KB';
        }
        return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
      }
    } catch (_) {
      // Ignore in test environments.
    }
    return '—';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final selectedDirection = ref.watch(designDirectionProvider);
    final activeSpec = kDesignDirections[selectedDirection];
    final settingsAsync = ref.watch(userSettingsStreamProvider);
    final todayAsync = ref.watch(logicalTodayProvider);
    final auth = ref.watch(authControllerProvider);
    final syncState = ref.watch(syncControllerProvider);

    final body = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: ListView(
          padding: EdgeInsets.all(tokens.pagePadding),
          children: [
            Text(
              l10n.settingsTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: tokens.itemSpacing),

            // Language & RTL/LTR Card
            Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.translate_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.settingsLanguageSection,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment<String>(
                          value: 'ar',
                          label: Text(l10n.settingsLanguageArabic),
                          icon: const Icon(Icons.format_textdirection_r_to_l),
                        ),
                        ButtonSegment<String>(
                          value: 'en',
                          label: Text(l10n.settingsLanguageEnglish),
                          icon: const Icon(Icons.format_textdirection_l_to_r),
                        ),
                      ],
                      selected: {locale.languageCode},
                      onSelectionChanged: (selection) async {
                        final code = selection.first;
                        await ref
                            .read(localeProvider.notifier)
                            .setLocale(Locale(code));
                        if (!context.mounted) return;
                        final updatedL10n = AppLocalizations.of(context);
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(updatedL10n.snackbarLanguageChanged),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                      },
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.itemSpacing),

            // Appearance / Theme Mode + 8 Themes Picker
            Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.palette_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.settingsAppearanceSection,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    SegmentedButton<ThemeMode>(
                      segments: [
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          label: Text(l10n.settingsThemeSystem),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          label: Text(l10n.settingsThemeLight),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          label: Text(l10n.settingsThemeDark),
                        ),
                      ],
                      selected: {themeMode},
                      onSelectionChanged: (selection) => ref
                          .read(themeModeProvider.notifier)
                          .setThemeMode(selection.first),
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    Text(
                      l10n.settingsDesignThemeSection,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final spec in kDesignDirections)
                          ChoiceChip(
                            selected: spec.index == selectedDirection,
                            label: Text(spec.localizedName(l10n)),
                            onSelected: (_) => ref
                                .read(designDirectionProvider.notifier)
                                .select(spec.index),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${l10n.designLabFontLabel}: ${activeSpec.fontFamily.displayName} · ${activeSpec.localizedTagline(l10n)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.itemSpacing),

            // Day & Accountability Defaults
            Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.event_note_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.settingsDayDefaultsSection,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    settingsAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (err, _) => Text(err.toString()),
                      data: (userSettings) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.settingsDayCutoffLabel,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                              DropdownButton<int>(
                                value: userSettings.dayCutoffHour,
                                items: [
                                  for (var h = 0; h < 24; h++)
                                    DropdownMenuItem<int>(
                                      value: h,
                                      child: Text(
                                        '${h.toString().padLeft(2, '0')}:00',
                                      ),
                                    ),
                                ],
                                onChanged: (val) async {
                                  if (val == null) return;
                                  await ref
                                      .read(todayRepositoryProvider)
                                      .updateSettings(dayCutoffHour: val);
                                  ref.invalidate(logicalTodayProvider);
                                  ref
                                      .read(syncControllerProvider.notifier)
                                      .scheduleInactivitySync();
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.settingsDayCutoffHelper(
                              userSettings.dayCutoffHour,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.settingsWeekStartLabel,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                              DropdownButton<int>(
                                value: userSettings.weekStartDay,
                                items: [
                                  for (final d in [6, 7, 1, 2, 3, 4, 5])
                                    DropdownMenuItem<int>(
                                      value: d,
                                      child: Text(_fullWeekdayLabel(l10n, d)),
                                    ),
                                ],
                                onChanged: (val) async {
                                  if (val == null) return;
                                  await ref
                                      .read(todayRepositoryProvider)
                                      .updateSettings(weekStartDay: val);
                                  ref
                                      .read(syncControllerProvider.notifier)
                                      .scheduleInactivitySync();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    OutlinedButton.icon(
                      onPressed: () {
                        final todayDate = todayAsync.value ?? '';
                        if (todayDate.isEmpty) return;
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => RecurringTasksScreen(
                              logicalTodayDate: todayDate,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.repeat_rounded),
                      label: Text(l10n.settingsRecurringManageButton),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.itemSpacing),

            // Pomodoro Timer Defaults
            Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.settingsPomodoroSectionTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    settingsAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (err, _) => Text(err.toString()),
                      data: (userSettings) {
                        final focusChoices = {
                          15,
                          20,
                          25,
                          30,
                          45,
                          50,
                          60,
                          90,
                          userSettings.pomodoroFocusMin,
                        }.toList()
                          ..sort();
                        final shortChoices = {
                          3,
                          5,
                          10,
                          15,
                          userSettings.shortBreakMin,
                        }.toList()
                          ..sort();
                        final longChoices = {
                          10,
                          15,
                          20,
                          30,
                          userSettings.longBreakMin,
                        }.toList()
                          ..sort();
                        final intervalChoices = {
                          2,
                          3,
                          4,
                          5,
                          6,
                          userSettings.longBreakInterval,
                        }.toList()
                          ..sort();
                        final alertChoices = {
                          0,
                          1,
                          2,
                          3,
                          5,
                          userSettings.endingSoonAlertMin,
                        }.toList()
                          ..sort();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.settingsPomodoroFocusMin,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                                DropdownButton<int>(
                                  value: userSettings.pomodoroFocusMin,
                                  items: [
                                    for (final m in focusChoices)
                                      DropdownMenuItem<int>(
                                        value: m,
                                        child: Text(
                                          l10n.analyticsMinutesUnit(m),
                                        ),
                                      ),
                                  ],
                                  onChanged: (val) async {
                                    if (val == null) return;
                                    await ref
                                        .read(todayRepositoryProvider)
                                        .updateSettings(pomodoroFocusMin: val);
                                    await ref
                                        .read(timerControllerProvider.notifier)
                                        .refreshDefaultsFromSettings();
                                    ref
                                        .read(syncControllerProvider.notifier)
                                        .scheduleInactivitySync();
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.settingsShortBreakMin,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                                DropdownButton<int>(
                                  value: userSettings.shortBreakMin,
                                  items: [
                                    for (final m in shortChoices)
                                      DropdownMenuItem<int>(
                                        value: m,
                                        child: Text(
                                          l10n.analyticsMinutesUnit(m),
                                        ),
                                      ),
                                  ],
                                  onChanged: (val) async {
                                    if (val == null) return;
                                    await ref
                                        .read(todayRepositoryProvider)
                                        .updateSettings(shortBreakMin: val);
                                    ref
                                        .read(syncControllerProvider.notifier)
                                        .scheduleInactivitySync();
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.settingsLongBreakMin,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                                DropdownButton<int>(
                                  value: userSettings.longBreakMin,
                                  items: [
                                    for (final m in longChoices)
                                      DropdownMenuItem<int>(
                                        value: m,
                                        child: Text(
                                          l10n.analyticsMinutesUnit(m),
                                        ),
                                      ),
                                  ],
                                  onChanged: (val) async {
                                    if (val == null) return;
                                    await ref
                                        .read(todayRepositoryProvider)
                                        .updateSettings(longBreakMin: val);
                                    ref
                                        .read(syncControllerProvider.notifier)
                                        .scheduleInactivitySync();
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.settingsLongBreakInterval,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                                DropdownButton<int>(
                                  value: userSettings.longBreakInterval,
                                  items: [
                                    for (final c in intervalChoices)
                                      DropdownMenuItem<int>(
                                        value: c,
                                        child: Text('$c'),
                                      ),
                                  ],
                                  onChanged: (val) async {
                                    if (val == null) return;
                                    await ref
                                        .read(todayRepositoryProvider)
                                        .updateSettings(longBreakInterval: val);
                                    ref
                                        .read(syncControllerProvider.notifier)
                                        .scheduleInactivitySync();
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.settingsEndingSoonAlert,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                                DropdownButton<int>(
                                  value: userSettings.endingSoonAlertMin,
                                  items: [
                                    for (final m in alertChoices)
                                      DropdownMenuItem<int>(
                                        value: m,
                                        child: Text(
                                          m == 0
                                              ? l10n.timerNoiseOff
                                              : l10n.analyticsMinutesUnit(m),
                                        ),
                                      ),
                                  ],
                                  onChanged: (val) async {
                                    if (val == null) return;
                                    await ref
                                        .read(todayRepositoryProvider)
                                        .updateSettings(
                                          endingSoonAlertMin: val,
                                        );
                                    await ref
                                        .read(timerControllerProvider.notifier)
                                        .refreshDefaultsFromSettings();
                                    ref
                                        .read(syncControllerProvider.notifier)
                                        .scheduleInactivitySync();
                                  },
                                ),
                              ],
                            ),
                            const Divider(height: 20),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.settingsAutoStartBreak),
                              value: userSettings.autoStartBreak,
                              onChanged: (val) async {
                                await ref
                                    .read(todayRepositoryProvider)
                                    .updateSettings(autoStartBreak: val);
                                ref
                                    .read(syncControllerProvider.notifier)
                                    .scheduleInactivitySync();
                              },
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.settingsAutoStartPomodoro),
                              value: userSettings.autoStartPomodoro,
                              onChanged: (val) async {
                                await ref
                                    .read(todayRepositoryProvider)
                                    .updateSettings(autoStartPomodoro: val);
                                ref
                                    .read(syncControllerProvider.notifier)
                                    .scheduleInactivitySync();
                              },
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.settingsDisableBreaks),
                              value: userSettings.disableBreaks,
                              onChanged: (val) async {
                                await ref
                                    .read(todayRepositoryProvider)
                                    .updateSettings(disableBreaks: val);
                                ref
                                    .read(syncControllerProvider.notifier)
                                    .scheduleInactivitySync();
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.itemSpacing),

            // 5D-3: Daily Focus Capacity Budget
            Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.battery_charging_full_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.settingsCapacitySectionTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    settingsAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (e, _) => Text(e.toString()),
                      data: (userSettings) {
                        const budgetChoices = [120, 180, 240, 300, 360, 420, 480, 600];
                        const hourChoices = [2, 4, 6, 8, 10, 12, 14, 16];
                        const defaultEstChoices = [15, 25, 30, 45, 60, 90];
                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.settingsDailyFocusBudgetLabel,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                                DropdownButton<int>(
                                  value: budgetChoices.contains(
                                          userSettings.dailyFocusBudgetMin)
                                      ? userSettings.dailyFocusBudgetMin
                                      : 360,
                                  items: [
                                    for (final m in budgetChoices)
                                      DropdownMenuItem<int>(
                                        value: m,
                                        child: Text(
                                          l10n.analyticsMinutesUnit(m),
                                        ),
                                      ),
                                  ],
                                  onChanged: (val) async {
                                    if (val == null) return;
                                    await ref
                                        .read(todayRepositoryProvider)
                                        .updateSettings(
                                          dailyFocusBudgetMin: val,
                                        );
                                    ref
                                        .read(syncControllerProvider.notifier)
                                        .scheduleInactivitySync();
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.settingsEffectiveHoursLabel,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                                DropdownButton<int>(
                                  value: hourChoices.contains(
                                          userSettings.effectiveDayHours)
                                      ? userSettings.effectiveDayHours
                                      : 8,
                                  items: [
                                    for (final h in hourChoices)
                                      DropdownMenuItem<int>(
                                        value: h,
                                        child: Text('${h}h'),
                                      ),
                                  ],
                                  onChanged: (val) async {
                                    if (val == null) return;
                                    await ref
                                        .read(todayRepositoryProvider)
                                        .updateSettings(
                                          effectiveDayHours: val,
                                        );
                                    ref
                                        .read(syncControllerProvider.notifier)
                                        .scheduleInactivitySync();
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.settingsDefaultTaskEstimateLabel,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                                DropdownButton<int>(
                                  value: defaultEstChoices.contains(
                                          userSettings.defaultTaskEstimateMin)
                                      ? userSettings.defaultTaskEstimateMin
                                      : 25,
                                  items: [
                                    for (final m in defaultEstChoices)
                                      DropdownMenuItem<int>(
                                        value: m,
                                        child: Text(
                                          l10n.analyticsMinutesUnit(m),
                                        ),
                                      ),
                                  ],
                                  onChanged: (val) async {
                                    if (val == null) return;
                                    await ref
                                        .read(todayRepositoryProvider)
                                        .updateSettings(
                                          defaultTaskEstimateMin: val,
                                        );
                                    ref
                                        .read(syncControllerProvider.notifier)
                                        .scheduleInactivitySync();
                                  },
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.itemSpacing),

            // Account & Cloud Sync
            Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.cloud_sync_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.syncSectionTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        auth.isAuthenticated
                            ? Icons.verified_user_outlined
                            : Icons.person_outline_rounded,
                        color: auth.isAuthenticated
                            ? tokens.successColor
                            : theme.colorScheme.secondary,
                      ),
                      title: Text(
                        auth.isAuthenticated && auth.email != null
                            ? l10n.authSignedInAs(auth.email!)
                            : l10n.authOfflineGuestMode,
                      ),
                      subtitle: Text(
                        syncState.lastSyncedAtUtc != null
                            ? l10n.syncLastSyncedLabel(
                                DateFormat.jm(locale.languageCode).format(
                                  syncState.lastSyncedAtUtc!.toLocal(),
                                ),
                              )
                            : l10n.syncNeverSyncedLabel,
                      ),
                    ),
                    if (syncState.schemaOutdated) ...[
                      const SizedBox(height: 6),
                      Text(
                        l10n.syncSchemaOutdatedError,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tokens.warningAmberColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ] else if (syncState.lastError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        l10n.syncErrorPrefix(syncState.lastError!),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: tokens.warningAmberColor,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (!auth.isAuthenticated)
                          FilledButton.icon(
                            onPressed: () => showAuthDialog(context),
                            icon: const Icon(Icons.login_rounded, size: 18),
                            label: Text(l10n.authSignInToSyncButton),
                          )
                        else ...[
                          FilledButton.icon(
                            onPressed: syncState.phase == SyncPhase.syncing
                                ? null
                                : () async {
                                    await ref
                                        .read(syncControllerProvider.notifier)
                                        .syncNow();
                                    if (!context.mounted) return;
                                    final after =
                                        ref.read(syncControllerProvider);
                                    if (after.phase == SyncPhase.idle) {
                                      ScaffoldMessenger.of(context)
                                        ..clearSnackBars()
                                        ..showSnackBar(
                                          SnackBar(
                                            content:
                                                Text(l10n.syncSuccessSnackbar),
                                          ),
                                        );
                                    }
                                  },
                            icon: const Icon(Icons.sync_rounded, size: 18),
                            label: Text(
                              syncState.phase == SyncPhase.syncing
                                  ? l10n.syncingLabel
                                  : l10n.syncNowButton,
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => ref
                                .read(authControllerProvider.notifier)
                                .signOut(),
                            icon: const Icon(Icons.logout_rounded, size: 18),
                            label: Text(l10n.authSignOutButton),
                          ),
                        ],
                      ],
                    ),
                    if (auth.isAuthenticated) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.syncPendingCount(syncState.pendingCount),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const Divider(height: 24),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.storage_rounded,
                        color: tokens.successColor,
                      ),
                      title: Text(l10n.settingsDriftStatusTitle),
                      subtitle: Text(
                        l10n.settingsDriftStatusReady(
                          AppDatabase.localTableCount,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.itemSpacing),

            // Local Backup & Hidden Diagnostics
            Card(
              child: Padding(
                padding: EdgeInsets.all(tokens.cardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.backup_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.settingsBackupSectionTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.itemSpacing),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final db = ref.read(appDatabaseProvider);
                        final result =
                            await LocalBackupService(db).createLocalBackup();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n.settingsBackupCreated(result.jsonFilePath),
                              ),
                            ),
                          );
                      },
                      icon: const Icon(Icons.save_alt_rounded),
                      label: Text(l10n.settingsCreateBackupButton),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final db = ref.read(appDatabaseProvider);
                        final result = await LocalBackupService(db)
                            .createLocalBackup(includeCsv: true);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n.settingsCsvExported(
                                  result.csvFilePath ?? result.jsonFilePath,
                                ),
                              ),
                            ),
                          );
                      },
                      icon: const Icon(Icons.table_view_rounded),
                      label: Text(l10n.settingsExportCsvButton),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.settingsAutoWeeklyBackupNote,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(
                        l10n.settingsDiagnosticsTitle,
                        style: theme.textTheme.labelLarge,
                      ),
                      children: [
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            syncState.lastSyncedAtUtc != null
                                ? l10n.syncLastSyncedLabel(
                                    syncState.lastSyncedAtUtc!
                                        .toUtc()
                                        .toIso8601String(),
                                  )
                                : l10n.syncNeverSyncedLabel,
                          ),
                          subtitle: Text(
                            l10n.syncPendingCount(syncState.pendingCount),
                          ),
                        ),
                        FutureBuilder<String>(
                          future: _readDbSizeFormatted(),
                          builder: (_, snap) => ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              l10n.settingsDiagnosticsDbSize(
                                snap.data ?? '...',
                              ),
                            ),
                          ),
                        ),
                        if (syncState.isStale5Days)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              l10n.settingsDiagnosticsStaleWarning,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: tokens.warningAmberColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (onBackToToday != null) {
      return body;
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: body,
    );
  }

  String _fullWeekdayLabel(AppLocalizations l10n, int isoWeekday) =>
      switch (isoWeekday) {
        1 => l10n.weekdayFullMon,
        2 => l10n.weekdayFullTue,
        3 => l10n.weekdayFullWed,
        4 => l10n.weekdayFullThu,
        5 => l10n.weekdayFullFri,
        6 => l10n.weekdayFullSat,
        _ => l10n.weekdayFullSun,
      };
}

`

---

## lib/features/shared/quick_add_sheet.dart
- **Path:** lib/features/shared/quick_add_sheet.dart

`dart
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
  final _estimateCtrl = TextEditingController();
  final _customPomCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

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
  }

  @override
  void dispose() {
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
    final defaultFocusMin = settings?.pomodoroFocusMin ?? 25;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final localeName = Localizations.localeOf(context).toLanguageTag();

    // Clamp event destination to date-backed targets when switching from Task.
    if (_kind == QuickAddKind.event &&
        (_destination == QuickAddDestination.thisWeek ||
            _destination == QuickAddDestination.inbox ||
            _destination == QuickAddDestination.someday)) {
      _destination = QuickAddDestination.today;
    }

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
                setState(() => _kind = next.first);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              autofocus: true,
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

`

---

## lib/features/shared/task_move_helper.dart
- **Path:** lib/features/shared/task_move_helper.dart

`dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/design_directions.dart';
import '../../core/utils/logical_date.dart';
import '../../data/local/database.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';

/// Quick-Move destinations supported across Today, Planning, and Project views.
enum QuickMoveTarget {
  today,
  tomorrow,
  thisWeek,
  inbox,
  someday,
  pickDate,
}

/// Opens a compact bottom sheet allowing 1-tap relocation of [task] to any
/// destination bucket/date, with full SnackBar Undo support.
Future<void> showQuickMoveSheet(
  BuildContext context,
  WidgetRef ref, {
  required TaskItem task,
  required String todayDate,
  int weekStartDay = 6,
}) async {
  final l10n = AppLocalizations.of(context);
  final theme = Theme.of(context);
  final tokens = theme.extension<AppDesignTokens>()!;
  final tomorrowDate = LogicalDate.addDays(todayDate, 1);
  final weekStart = LogicalDate.weekStartFor(
    todayDate,
    weekStartDay: weekStartDay,
  );

  final selected = await showModalBottomSheet<QuickMoveTarget>(
    context: context,
    useSafeArea: true,
    builder: (sheetCtx) => Padding(
      padding: EdgeInsets.all(tokens.pagePadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.drive_file_move_outlined,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.quickMoveTooltip,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            task.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.today_rounded, size: 18),
                label: Text(l10n.quickAddDestToday),
                onPressed: () =>
                    Navigator.of(sheetCtx).pop(QuickMoveTarget.today),
              ),
              ActionChip(
                avatar: const Icon(Icons.wb_sunny_outlined, size: 18),
                label: Text(l10n.quickAddDestTomorrow),
                onPressed: () =>
                    Navigator.of(sheetCtx).pop(QuickMoveTarget.tomorrow),
              ),
              ActionChip(
                avatar: const Icon(Icons.date_range_rounded, size: 18),
                label: Text(l10n.quickAddDestThisWeek),
                onPressed: () =>
                    Navigator.of(sheetCtx).pop(QuickMoveTarget.thisWeek),
              ),
              ActionChip(
                avatar: const Icon(Icons.inbox_outlined, size: 18),
                label: Text(l10n.quickAddDestInbox),
                onPressed: () =>
                    Navigator.of(sheetCtx).pop(QuickMoveTarget.inbox),
              ),
              ActionChip(
                avatar: const Icon(Icons.upcoming_outlined, size: 18),
                label: Text(l10n.quickAddDestSomeday),
                onPressed: () =>
                    Navigator.of(sheetCtx).pop(QuickMoveTarget.someday),
              ),
              ActionChip(
                avatar: const Icon(Icons.event_rounded, size: 18),
                label: Text(l10n.quickAddDestPickDate),
                onPressed: () =>
                    Navigator.of(sheetCtx).pop(QuickMoveTarget.pickDate),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  if (selected == null || !context.mounted) return;

  switch (selected) {
    case QuickMoveTarget.today:
      await executeQuickMoveWithUndo(
        context,
        ref,
        taskId: task.id,
        targetBucket: 'scheduled',
        targetDate: todayDate,
        destLabel: l10n.quickAddDestToday,
      );
    case QuickMoveTarget.tomorrow:
      await executeQuickMoveWithUndo(
        context,
        ref,
        taskId: task.id,
        targetBucket: 'scheduled',
        targetDate: tomorrowDate,
        destLabel: l10n.quickAddDestTomorrow,
      );
    case QuickMoveTarget.thisWeek:
      await executeQuickMoveWithUndo(
        context,
        ref,
        taskId: task.id,
        targetBucket: 'this_week',
        targetPlannedWeekStart: weekStart,
        destLabel: l10n.quickAddDestThisWeek,
      );
    case QuickMoveTarget.inbox:
      await executeQuickMoveWithUndo(
        context,
        ref,
        taskId: task.id,
        targetBucket: 'inbox',
        destLabel: l10n.quickAddDestInbox,
      );
    case QuickMoveTarget.someday:
      await executeQuickMoveWithUndo(
        context,
        ref,
        taskId: task.id,
        targetBucket: 'someday',
        destLabel: l10n.quickAddDestSomeday,
      );
    case QuickMoveTarget.pickDate:
      final baseUtc = LogicalDate.parseYmdUtc(task.date ?? todayDate);
      final picked = await showDatePicker(
        context: context,
        initialDate: DateTime(baseUtc.year, baseUtc.month, baseUtc.day),
        firstDate: DateTime(2020),
        lastDate: DateTime(2100),
      );
      if (picked == null || !context.mounted) return;
      final pickedYmd = LogicalDate.formatYmd(picked);
      await executeQuickMoveWithUndo(
        context,
        ref,
        taskId: task.id,
        targetBucket: 'scheduled',
        targetDate: pickedYmd,
        destLabel: pickedYmd,
      );
  }
}

/// Executes a bucket/date move cleanly and shows an Undo [SnackBar] that
/// preserves frozen-day checks.
Future<bool> executeQuickMoveWithUndo(
  BuildContext context,
  WidgetRef ref, {
  required String taskId,
  required String targetBucket,
  String? targetDate,
  String? targetPlannedWeekStart,
  required String destLabel,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final repo = ref.read(todayRepositoryProvider);
  final syncController = ref.read(syncControllerProvider.notifier);

  try {
    final snapshot = await repo.moveTaskBucketWithUndo(
      taskId: taskId,
      targetBucket: targetBucket,
      targetDate: targetDate,
      targetPlannedWeekStart: targetPlannedWeekStart,
    );
    syncController.scheduleInactivitySync();
    if (snapshot != null && messenger != null) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.quickMovedSnackbar(destLabel)),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: l10n.undoAction,
              onPressed: () async {
                try {
                  await repo.undoTaskMove(snapshot);
                  syncController.scheduleInactivitySync();
                } on FrozenDayException {
                  messenger
                    ..clearSnackBars()
                    ..showSnackBar(
                      SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)),
                    );
                }
              },
            ),
          ),
        );
    }
    return snapshot != null;
  } on FrozenDayException {
    messenger
      ?..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)));
    return false;
  }
}

`

---

## lib/features/shell/app_shell.dart
- **Path:** lib/features/shell/app_shell.dart

`dart
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/locale_provider.dart';
import '../../core/theme/design_directions.dart';
import '../../core/theme/theme_mode_provider.dart';
import '../../core/utils/logical_date.dart';
import '../../data/local/database_provider.dart';
import '../../data/local/local_backup_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../analytics/analytics_screen.dart';
import '../goals/goals_screen.dart';
import '../planning/planning_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';
import '../timer/focus_timer_screen.dart';
import '../timer/timer_controller.dart';
import '../today/today_providers.dart';
import '../today/today_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _selectedIndex = 0;
  final Set<int> _visitedTabs = {0};
  int _compactTabIndex = 0; // 0 = Timer, 1 = Tasks
  late final AppLifecycleListener _lifecycleListener;
  Timer? _cutoffRolloverTimer;
  String? _lastKnownLogicalDate;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        ref.read(timerControllerProvider.notifier).syncClockOnResume();
        _checkDayRollover();
        unawaited(ref.read(syncControllerProvider.notifier).syncOnResume());
      },
      onPause: () {
        ref.read(timerControllerProvider.notifier).pauseTickerOnBackground();
        unawaited(ref.read(syncControllerProvider.notifier).syncOnPause());
      },
      onHide: () {
        ref.read(timerControllerProvider.notifier).pauseTickerOnBackground();
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cutoff =
          ref.read(userSettingsStreamProvider).value?.dayCutoffHour ?? 4;
      _lastLogicalDateSync(cutoff);
      _scheduleCutoffRolloverTimer(cutoff);
      unawaited(ref.read(syncControllerProvider.notifier).syncOnResume());
      unawaited(
        LocalBackupService.runWeeklyAutoBackupIfDue(
          ref.read(appDatabaseProvider),
          ref.read(sharedPreferencesProvider),
        ),
      );
    });
  }

  void _lastLogicalDateSync(int cutoffHour) {
    _lastLogicalDateSet(LogicalDate.computeLogicalDate(DateTime.now(), cutoffHour));
  }

  void _lastLogicalDateSet(String ymd) {
    _lastKnownLogicalDate ??= ymd;
  }

  void _checkDayRollover() {
    final cutoff =
        ref.read(userSettingsStreamProvider).value?.dayCutoffHour ?? 4;
    final nowLogical =
        LogicalDate.computeLogicalDate(DateTime.now(), cutoff);
    if (_lastKnownLogicalDate != null && _lastKnownLogicalDate != nowLogical) {
      _lastKnownLogicalDate = nowLogical;
      ref.invalidate(logicalTodayProvider);
    } else {
      _lastKnownLogicalDate = nowLogical;
    }
    _scheduleCutoffRolloverTimer(cutoff);
  }

  void _scheduleCutoffRolloverTimer(int cutoffHour) {
    _cutoffRolloverTimer?.cancel();
    final now = DateTime.now();
    var nextCutoff = DateTime(now.year, now.month, now.day, cutoffHour);
    if (!nextCutoff.isAfter(now)) {
      nextCutoff = nextCutoff.add(const Duration(days: 1));
    }
    final delay = nextCutoff.difference(now) + const Duration(seconds: 2);
    _cutoffRolloverTimer = Timer(delay, () {
      if (!mounted) return;
      ref.invalidate(logicalTodayProvider);
      _scheduleCutoffRolloverTimer(cutoffHour);
    });
  }

  @override
  void dispose() {
    _cutoffRolloverTimer?.cancel();
    _lifecycleListener.dispose();
    super.dispose();
  }

  final GlobalKey _mobileFocusKey = GlobalKey();
  final GlobalKey _desktopFocusKey = GlobalKey();

  void _selectTab(int contentIndex) {
    setState(() {
      _selectedIndex = contentIndex;
      _visitedTabs.add(contentIndex);
    });
  }

  Offset? _resolveFocusOriginOffset() {
    final activeKey = _mobileFocusKey.currentContext != null
        ? _mobileFocusKey
        : _desktopFocusKey;
    final ctx = activeKey.currentContext;
    if (ctx == null) return null;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  void _openFocusTimer() {
    final origin = _resolveFocusOriginOffset();
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 360),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, _, _) => const FocusTimerScreen(),
        transitionsBuilder: (context, animation, _, child) {
          final curvedReveal = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final curvedFade = CurvedAnimation(
            parent: animation,
            curve: const Interval(0.25, 1.0, curve: Curves.easeOut),
          );
          return RepaintBoundary(
            child: AnimatedBuilder(
              animation: curvedReveal,
              builder: (_, _) => ClipPath(
                key: const ValueKey('focus-reveal-clip'),
                clipper: _CircularRevealClipper(
                  fraction: curvedReveal.value,
                  origin: origin,
                ),
                child: FadeTransition(
                  opacity: curvedFade,
                  child: child,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _onNavDestinationSelected(int navIndex) {
    switch (navIndex) {
      case 0:
        _selectTab(0);
      case 1:
        _selectTab(1);
      case 2:
        _openFocusTimer();
      case 3:
        _selectTab(2);
      case 4:
        _selectTab(3);
    }
  }

  bool _isEditableOrInteractiveFocused() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null) return false;
    final ctx = focus.context;
    if (ctx == null) return false;
    final w = ctx.widget;
    if (w is EditableText ||
        w is ButtonStyleButton ||
        w is Checkbox ||
        w is Switch ||
        w is Radio ||
        w is Slider) {
      return true;
    }
    return ctx.findAncestorWidgetOfExactType<EditableText>() != null ||
        ctx.findAncestorWidgetOfExactType<ButtonStyleButton>() != null ||
        ctx.findAncestorWidgetOfExactType<Checkbox>() != null ||
        ctx.findAncestorWidgetOfExactType<Switch>() != null ||
        ctx.findAncestorWidgetOfExactType<Slider>() != null;
  }

  KeyEventResult _handleGlobalKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final focus = FocusManager.instance.primaryFocus;
    final focusCtx = focus?.context;
    final isTextInput = focusCtx != null &&
        (focusCtx.widget is EditableText ||
            focusCtx.findAncestorWidgetOfExactType<EditableText>() != null);
    if (isTextInput) return KeyEventResult.ignored;

    final timerCtrl = ref.read(timerControllerProvider.notifier);
    final timerState = ref.read(timerControllerProvider);

    if (event.logicalKey == LogicalKeyboardKey.space) {
      if (_isEditableOrInteractiveFocused()) return KeyEventResult.ignored;
      if (timerState.status == TimerStatus.running) {
        unawaited(timerCtrl.pause());
      } else if (timerState.status == TimerStatus.paused) {
        unawaited(timerCtrl.resume());
      } else if (timerState.status == TimerStatus.idle) {
        unawaited(timerCtrl.start());
      }
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.keyF) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const FocusTimerScreen()),
      );
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.keyN) {
      _selectTab(0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(todayQuickAddTickProvider.notifier).requestFocus();
        }
      });
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.digit1) {
      _selectTab(0);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.digit2) {
      _selectTab(1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.digit3) {
      _openFocusTimer();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.digit4) {
      _selectTab(2);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.digit5) {
      _selectTab(3);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final isDark = theme.brightness == Brightness.dark;
    final timerShell = ref.watch(
      timerControllerProvider.select((s) => (
            hasActiveSession: s.hasActiveSession,
            needsRecovery: s.status == TimerStatus.needsRecovery,
            recoveredMinutes: s.recoveredElapsedMinutes,
          )),
    );
    final syncState = ref.watch(syncControllerProvider);
    final auth = ref.watch(authControllerProvider);

    ref.listen<AsyncValue<dynamic>>(userSettingsStreamProvider, (prev, next) {
      final cutoff = next.value?.dayCutoffHour as int?;
      if (cutoff != null) {
        _scheduleCutoffRolloverTimer(cutoff);
      }
    });

    final body = IndexedStack(
      index: _selectedIndex,
      children: [
        _visitedTabs.contains(0)
            ? const TodayScreen()
            : const SizedBox.shrink(),
        _visitedTabs.contains(1)
            ? const PlanningScreen()
            : const SizedBox.shrink(),
        _visitedTabs.contains(2)
            ? const GoalsScreen()
            : const SizedBox.shrink(),
        _visitedTabs.contains(3)
            ? const AnalyticsScreen()
            : const SizedBox.shrink(),
      ],
    );
    final selectedNavIndex =
        _selectedIndex < 2 ? _selectedIndex : _selectedIndex + 1;

    final banners = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (syncState.schemaOutdated)
          _ShellAlertBanner(
            color: tokens.warningAmberColor,
            icon: Icons.system_update_rounded,
            text: l10n.syncSchemaOutdatedError,
          ),
        if (auth.isAuthenticated && syncState.isStale5Days)
          _ShellAlertBanner(
            color: tokens.warningAmberColor,
            icon: Icons.cloud_off_rounded,
            text: l10n.settingsDiagnosticsStaleWarning,
            actionLabel: l10n.syncBannerSyncNow,
            onAction: () =>
                ref.read(syncControllerProvider.notifier).syncNow(),
          ),
        if (timerShell.needsRecovery)
          _CrashRecoveryBanner(
            minutes: timerShell.recoveredMinutes,
            onSave: () => ref
                .read(timerControllerProvider.notifier)
                .saveRecoveredSession(),
            onDiscard: () => ref
                .read(timerControllerProvider.notifier)
                .discardActiveSession(),
          ),
      ],
    );

    final screenSize = MediaQuery.sizeOf(context);
    final isDesktopPlatform =
        defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.macOS;
    final isCompactTile = isDesktopPlatform &&
        (screenSize.width < 450 ||
            (screenSize.width < 640 && screenSize.height < 420));
    final isDesktop = screenSize.width >= 840;

    return Focus(
      onKeyEvent: _handleGlobalKeyEvent,
      child: Builder(
        builder: (context) {
          if (isCompactTile) {
            return Scaffold(
              body: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: SegmentedButton<int>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment(
                                  value: 0,
                                  label: Text(
                                    l10n.compactModeTimerTab,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                ButtonSegment(
                                  value: 1,
                                  label: Text(
                                    l10n.compactModeTasksTab,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                              selected: {_compactTabIndex},
                              onSelectionChanged: (s) =>
                                  setState(() => _compactTabIndex = s.first),
                            ),
                          ),
                        ],
                      ),
                    ),
                    banners,
                    Expanded(
                      child: _compactTabIndex == 0
                          ? const FocusTimerScreen(embedded: true)
                          : const TodayScreen(compactTasksOnly: true),
                    ),
                  ],
                ),
              ),
            );
          }

          if (isDesktop) {
            return Scaffold(
              body: Row(
                children: [
                  NavigationRail(
                    selectedIndex: selectedNavIndex,
                    onDestinationSelected: _onNavDestinationSelected,
                    labelType: NavigationRailLabelType.all,
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        children: [
                          Icon(
                            Icons.balance_rounded,
                            color: theme.colorScheme.primary,
                            size: 28,
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: () => ref
                                .read(localeProvider.notifier)
                                .toggleLocale(),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(52, 40),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            child: Text(
                              '${l10n.languageShortAr}/${l10n.languageShortEn}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          IconButton(
                            tooltip: l10n.navSearchTooltip,
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onPressed: _openSearch,
                            icon: const Icon(Icons.search_rounded),
                          ),
                          if (auth.isAuthenticated)
                            _SyncStatusButton(
                              syncState: syncState,
                              onTap: () => ref
                                  .read(syncControllerProvider.notifier)
                                  .syncNow(),
                            ),
                          IconButton(
                            tooltip: l10n.navSettingsTooltip,
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onPressed: _openSettings,
                            icon: const Icon(Icons.settings_outlined),
                          ),
                        ],
                      ),
                    ),
                    trailing: Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: l10n.themeModeToggleTooltip,
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                onPressed: () => ref
                                    .read(themeModeProvider.notifier)
                                    .toggleLightDark(theme.brightness),
                                icon: Icon(
                                  isDark
                                      ? Icons.light_mode_outlined
                                      : Icons.dark_mode_outlined,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    destinations: [
                      NavigationRailDestination(
                        icon: const Icon(Icons.today_outlined),
                        selectedIcon: const Icon(Icons.today_rounded),
                        label: Text(l10n.navToday),
                      ),
                      NavigationRailDestination(
                        icon: const _PlanningNavIcon(selected: false),
                        selectedIcon: const _PlanningNavIcon(selected: true),
                        label: Text(l10n.navPlanning),
                      ),
                      NavigationRailDestination(
                        icon: KeyedSubtree(
                          key: _desktopFocusKey,
                          child: const _FocusNavIcon(),
                        ),
                        selectedIcon: const _FocusNavIcon(),
                        label: Text(l10n.navFocus),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.flag_outlined),
                        selectedIcon: const Icon(Icons.flag_rounded),
                        label: Text(l10n.navGoals),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.insights_outlined),
                        selectedIcon: const Icon(Icons.insights_rounded),
                        label: Text(l10n.navAnalytics),
                      ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: SafeArea(
                      child: Column(
                        children: [
                          banners,
                          Expanded(child: body),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.appTitle),
              actions: [
                if (auth.isAuthenticated)
                  _SyncStatusButton(
                    syncState: syncState,
                    onTap: () =>
                        ref.read(syncControllerProvider.notifier).syncNow(),
                  ),
                IconButton(
                  tooltip: l10n.navSearchTooltip,
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  onPressed: _openSearch,
                  icon: const Icon(Icons.search_rounded),
                ),
                IconButton(
                  tooltip: l10n.navSettingsTooltip,
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  onPressed: _openSettings,
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
            body: SafeArea(
              child: Column(
                children: [
                  banners,
                  Expanded(child: body),
                ],
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: selectedNavIndex,
              onDestinationSelected: _onNavDestinationSelected,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.today_outlined),
                  selectedIcon: const Icon(Icons.today_rounded),
                  label: l10n.navToday,
                ),
                NavigationDestination(
                  icon: const _PlanningNavIcon(selected: false),
                  selectedIcon: const _PlanningNavIcon(selected: true),
                  label: l10n.navPlanning,
                ),
                NavigationDestination(
                  icon: KeyedSubtree(
                    key: _mobileFocusKey,
                    child: const _FocusNavIcon(),
                  ),
                  selectedIcon: const _FocusNavIcon(),
                  label: l10n.navFocus,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.flag_outlined),
                  selectedIcon: const Icon(Icons.flag_rounded),
                  label: l10n.navGoals,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.insights_outlined),
                  selectedIcon: const Icon(Icons.insights_rounded),
                  label: l10n.navAnalytics,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SyncStatusButton extends StatelessWidget {
  const _SyncStatusButton({
    required this.syncState,
    required this.onTap,
  });

  final SyncStatusState syncState;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    final IconData icon;
    final Color dotColor;
    final String tooltip;
    if (syncState.phase == SyncPhase.syncing) {
      icon = Icons.sync_rounded;
      dotColor = theme.colorScheme.primary;
      tooltip = l10n.syncTooltipSyncing;
    } else if (syncState.phase == SyncPhase.error || syncState.isStale5Days) {
      icon = Icons.cloud_off_rounded;
      dotColor = tokens.warningAmberColor;
      tooltip = l10n.syncTooltipError;
    } else if (syncState.pendingCount > 0) {
      icon = Icons.cloud_upload_outlined;
      dotColor = tokens.warningAmberColor;
      tooltip = l10n.syncTooltipPending(syncState.pendingCount);
    } else {
      icon = Icons.cloud_done_outlined;
      dotColor = tokens.successColor;
      tooltip = l10n.syncTooltipSynced;
    }

    return IconButton(
      tooltip: tooltip,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      onPressed: onTap,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon, size: 22),
          Positioned(
            top: -1,
            right: -1,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dotColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShellAlertBanner extends StatelessWidget {
  const _ShellAlertBanner({
    required this.color,
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final Color color;
  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      color: color.withValues(alpha: 0.14),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

class _CrashRecoveryBanner extends StatelessWidget {
  const _CrashRecoveryBanner({
    required this.minutes,
    required this.onSave,
    required this.onDiscard,
  });

  final int minutes;
  final VoidCallback onSave;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.warningAmberColor.withValues(alpha: 0.14),
        border: Border(
          bottom: BorderSide(
            color: tokens.warningAmberColor.withValues(alpha: 0.35),
          ),
        ),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(Icons.restore_rounded, color: tokens.warningAmberColor),
          Text(
            l10n.timerRecoveryBanner(minutes),
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          FilledButton(
            onPressed: onSave,
            child: Text(l10n.timerRecoverySave(minutes)),
          ),
          OutlinedButton(
            onPressed: onDiscard,
            child: Text(l10n.timerRecoveryDiscard),
          ),
        ],
      ),
    );
  }
}

class _PlanningNavIcon extends ConsumerWidget {
  const _PlanningNavIcon({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inboxCount = ref.watch(
      bucketTasksStreamProvider((bucket: 'inbox', plannedWeekStart: null))
          .select((async) => async.value?.length ?? 0),
    );
    final icon = Icon(
      selected ? Icons.calendar_month_rounded : Icons.calendar_month_outlined,
    );
    if (inboxCount <= 0) return icon;
    return Badge.count(
      count: inboxCount,
      child: icon,
    );
  }
}

class _FocusNavIcon extends ConsumerWidget {
  const _FocusNavIcon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final timerInfo = ref.watch(
      timerControllerProvider.select(
        (s) => (
          active: s.status == TimerStatus.running ||
              s.status == TimerStatus.paused,
          isRunning: s.status == TimerStatus.running,
          isStopwatch: s.mode == TimerMode.stopwatch,
          elapsedSec: s.elapsedSeconds,
          plannedSec: s.plannedSeconds,
        ),
      ),
    );

    if (!timerInfo.active) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.14),
          shape: BoxShape.circle,
          border: Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.4),
          ),
        ),
        child: Icon(
          Icons.center_focus_strong_rounded,
          color: theme.colorScheme.primary,
          size: 20,
        ),
      );
    }

    final double? progress;
    final int minutesDisplay;
    if (timerInfo.isStopwatch) {
      progress = null;
      minutesDisplay = timerInfo.elapsedSec ~/ 60;
    } else {
      final total = timerInfo.plannedSec <= 0 ? 1 : timerInfo.plannedSec;
      final remaining = (total - timerInfo.elapsedSec).clamp(0, total);
      progress = (remaining / total).clamp(0.0, 1.0);
      minutesDisplay = ((remaining + 59) ~/ 60).clamp(0, 999);
    }

    return RepaintBoundary(
      child: SizedBox(
        width: 36,
        height: 36,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: progress,
              strokeWidth: 3,
              backgroundColor: tokens.ringTrackColor,
              color: theme.colorScheme.primary,
            ),
            Text(
              '${minutesDisplay}m',
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircularRevealClipper extends CustomClipper<Path> {
  const _CircularRevealClipper({
    required this.fraction,
    required this.origin,
  });

  final double fraction;
  final Offset? origin;

  @override
  Path getClip(Size size) {
    final center = origin ?? Offset(size.width / 2, size.height - 32);
    final maxDx = math.max(center.dx, size.width - center.dx);
    final maxDy = math.max(center.dy, size.height - center.dy);
    final maxRadius = math.sqrt(maxDx * maxDx + maxDy * maxDy);
    final radius = (12.0 + (maxRadius - 12.0) * fraction).clamp(0.0, maxRadius);
    return Path()..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(covariant _CircularRevealClipper oldClipper) {
    return oldClipper.fraction != fraction || oldClipper.origin != origin;
  }
}

`

---

## lib/features/timer/focus_timer_screen.dart
- **Path:** lib/features/timer/focus_timer_screen.dart

`dart
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../core/audio/audio_service.dart';
import '../../core/theme/design_directions.dart';
import '../../core/theme/project_visuals.dart';
import '../../core/utils/logical_date.dart';
import '../../core/utils/pomodoro_math.dart';
import '../../core/utils/waste_reason_helper.dart';
import '../../data/local/database.dart';
import '../../data/repositories/inbox_repository.dart';
import '../../data/repositories/pomodoro_repository.dart';
import '../../data/repositories/projects_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../today/today_providers.dart';
import 'timer_background_service.dart';
import 'timer_controller.dart';

class FocusTimerScreen extends ConsumerStatefulWidget {
  const FocusTimerScreen({super.key, this.embedded = false});

  /// When true (used in Compact Tile Mode <450px), hides top back chevron.
  final bool embedded;

  @override
  ConsumerState<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends ConsumerState<FocusTimerScreen> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () =>
          ref.read(timerControllerProvider.notifier).syncClockOnResume(),
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    // Listen once per ending-soon crossing to notify foreground user cleanly.
    ref.listen<int>(
      timerControllerProvider.select((s) => s.endingSoonTick),
      (prev, next) {
        if (prev != null && next > prev && mounted) {
          unawaited(SystemSound.play(SystemSoundType.alert));
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(content: Text(l10n.timerEndingSoonSnackbar)),
            );
        }
      },
    );

    // Watch only non-ticking fields so 1-second ticks do not rebuild the whole screen.
    final timerMeta = ref.watch(
      timerControllerProvider.select((s) => (
            status: s.status,
            mode: s.mode,
            phase: s.phase,
            nextSuggestedBreakMin: s.nextSuggestedBreakMin,
            nextBreakIsLong: s.nextBreakIsLong,
            taskId: s.taskId,
            taskTitle: s.taskTitle,
            projectId: s.projectId,
            plannedMinutes: s.plannedMinutes,
            hasActiveSession: s.hasActiveSession,
          )),
    );
    final bgState = ref.watch(timerBackgroundControllerProvider);
    final noiseState = ref.watch(whiteNoiseControllerProvider);
    final hasBackdrop = bgState.hasAtmosphericBackground;
    final foregroundColor =
        hasBackdrop ? Colors.white : theme.colorScheme.onSurface;
    final mutedForegroundColor =
        hasBackdrop ? Colors.white70 : theme.colorScheme.onSurfaceVariant;
    final backdropOutlinedStyle = hasBackdrop
        ? OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.black.withValues(alpha: 0.38),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.58)),
          )
        : null;
    final controller = ref.read(timerControllerProvider.notifier);
    final projectsAsync = ref.watch(projectsWithStatsStreamProvider(false));
    final projectsById = {
      for (final p in projectsAsync.value ?? const <ProjectWithStats>[])
        p.project.id: p.project,
    };
    final activeProject = timerMeta.projectId != null
        ? projectsById[timerMeta.projectId!]
        : null;

    final content = CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (!widget.embedded && Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
        const SingleActivator(LogicalKeyboardKey.space): () {
          if (timerMeta.status == TimerStatus.running) {
            controller.pause();
          } else if (timerMeta.status == TimerStatus.paused) {
            controller.resume();
          } else if (timerMeta.status == TimerStatus.idle) {
            controller.start();
          }
        },
      },
      child: Focus(
        autofocus: !widget.embedded,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isShort = constraints.maxHeight < 460;
              final ringSize = math
                  .min(
                    constraints.maxWidth * 0.72,
                    isShort ? 150.0 : 260.0,
                  )
                  .clamp(120.0, 260.0);

              return Column(
                children: [
                  if (!widget.embedded)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: l10n.timerMinimizeTooltip,
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            icon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 28,
                              color: foregroundColor,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          Expanded(
                            child: Text(
                              switch (timerMeta.phase) {
                                TimerSessionPhase.focus => l10n.timerScreenTitle,
                                TimerSessionPhase.shortBreak =>
                                  l10n.timerPhaseShortBreak,
                                TimerSessionPhase.longBreak =>
                                  l10n.timerPhaseLongBreak,
                              },
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: foregroundColor,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.timerBackgroundTitle,
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            icon: Icon(
                              Icons.wallpaper_rounded,
                              color: foregroundColor,
                            ),
                            onPressed: () =>
                                _openBackgroundPickerSheet(context),
                          ),
                          PopupMenuButton<String>(
                            icon: Icon(
                              Icons.more_horiz_rounded,
                              color: foregroundColor,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onSelected: (value) async {
                              if (value == 'manual') {
                                await _openManualSessionDialog(context);
                              } else if (value == 'background') {
                                await _openBackgroundPickerSheet(context);
                              } else if (value == 'noise') {
                                await _openWhiteNoiseSheet(context);
                              } else if (value == 'clear_task') {
                                controller.selectTaskForIdle();
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'background',
                                child: Text(l10n.timerBackgroundTitle),
                              ),
                              PopupMenuItem(
                                value: 'noise',
                                child: Text(l10n.timerWhiteNoiseTitle),
                              ),
                              PopupMenuItem(
                                value: 'manual',
                                child: Text(l10n.timerManualSessionButton),
                              ),
                              if (!timerMeta.hasActiveSession &&
                                  timerMeta.taskId != null)
                                PopupMenuItem(
                                  value: 'clear_task',
                                  child: Text(l10n.todayNoProject),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),

                  // Task Selector Pill (Image 1 layout reference)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: tokens.pagePadding,
                      vertical: isShort ? 4 : 8,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => _openTaskPicker(context),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: hasBackdrop
                              ? Colors.white.withValues(alpha: 0.14)
                              : tokens.subtleSurface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: hasBackdrop
                                ? Colors.white.withValues(alpha: 0.28)
                                : tokens.borderColor,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (activeProject != null) ...[
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ProjectVisuals.parseColor(
                                    activeProject.colorHex,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Flexible(
                              child: Text(
                                timerMeta.taskTitle ??
                                    l10n.timerSelectTaskPrompt,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: foregroundColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.unfold_more_rounded,
                              size: 18,
                              color: foregroundColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Center Ticked Ring + LTR Clock (isolated 1s rebuild scope)
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RepaintBoundary(
                              child: _TickingTimerRing(
                                ringSize: ringSize,
                                hasAtmosphericBackground: hasBackdrop,
                              ),
                            ),

                            if (timerMeta.status == TimerStatus.idle &&
                                timerMeta.mode == TimerMode.countdown &&
                                !isShort) ...[
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: [
                                  for (final preset in kDefaultTimerPresets)
                                    ChoiceChip(
                                      selected: timerMeta.plannedMinutes ==
                                          preset.focusMin,
                                      label: Text(preset.label),
                                      onSelected: (_) => controller
                                          .setPlannedMinutes(preset.focusMin),
                                    ),
                                ],
                              ),
                            ],

                            const SizedBox(height: 16),

                            // Primary Controls
                            if (timerMeta.status == TimerStatus.idle)
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(190, 52),
                                  shape: const StadiumBorder(),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 28,
                                    vertical: 14,
                                  ),
                                ),
                                onPressed: () => controller.start(),
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: Text(l10n.timerStartFocus),
                              )
                            else if (timerMeta.status == TimerStatus.finished)
                              Column(
                                children: [
                                  Text(
                                    l10n.timerFinishedTitle,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: hasBackdrop
                                          ? Colors.white
                                          : tokens.successColor,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 8,
                                    alignment: WrapAlignment.center,
                                    children: [
                                      if (timerMeta.phase ==
                                              TimerSessionPhase.focus &&
                                          timerMeta.nextSuggestedBreakMin !=
                                              null) ...[
                                        FilledButton.icon(
                                          onPressed: () =>
                                              controller.startBreak(
                                            isLong: timerMeta.nextBreakIsLong,
                                            minutes:
                                                timerMeta.nextSuggestedBreakMin,
                                          ),
                                          icon: const Icon(
                                            Icons.free_breakfast_rounded,
                                          ),
                                          label: Text(
                                            l10n.timerStartBreakButton(
                                              timerMeta.nextSuggestedBreakMin!,
                                            ),
                                          ),
                                        ),
                                        OutlinedButton(
                                          style: backdropOutlinedStyle,
                                          onPressed: () =>
                                              controller.skipBreak(),
                                          child:
                                              Text(l10n.timerSkipBreakButton),
                                        ),
                                      ] else
                                        FilledButton.icon(
                                          onPressed: () {
                                            controller.dismissFinished();
                                            controller.start();
                                          },
                                          icon:
                                              const Icon(Icons.replay_rounded),
                                          label: Text(
                                            timerMeta.phase ==
                                                    TimerSessionPhase.focus
                                                ? l10n.timerStartAnother
                                                : l10n.timerStartFocus,
                                          ),
                                        ),
                                      OutlinedButton(
                                        style: backdropOutlinedStyle,
                                        onPressed: () =>
                                            controller.extendSession(5),
                                        child: Text(
                                          l10n.timerExtendFiveMinButton,
                                        ),
                                      ),
                                      TextButton(
                                        style: hasBackdrop
                                            ? TextButton.styleFrom(
                                                foregroundColor: Colors.white,
                                              )
                                            : null,
                                        onPressed: () {
                                          controller.dismissFinished();
                                          ref
                                              .read(syncControllerProvider
                                                  .notifier)
                                              .scheduleInactivitySync();
                                        },
                                        child: Text(l10n.timerCloseButton),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            else
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                alignment: WrapAlignment.center,
                                children: [
                                  FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size(148, 52),
                                      shape: const StadiumBorder(),
                                    ),
                                    onPressed: () {
                                      if (timerMeta.status ==
                                          TimerStatus.running) {
                                        controller.pause();
                                      } else {
                                        controller.resume();
                                      }
                                    },
                                    icon: Icon(
                                      timerMeta.status == TimerStatus.running
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                    ),
                                    label: Text(
                                      timerMeta.status == TimerStatus.running
                                          ? l10n.timerPause
                                          : l10n.timerResume,
                                    ),
                                  ),
                                  if (timerMeta.mode == TimerMode.countdown)
                                    OutlinedButton(
                                      style: backdropOutlinedStyle,
                                      onPressed: () =>
                                          controller.extendSession(5),
                                      child: Text(l10n.timerExtendFiveMinButton),
                                    ),
                                  if (timerMeta.phase !=
                                      TimerSessionPhase.focus)
                                    OutlinedButton(
                                      style: backdropOutlinedStyle,
                                      onPressed: () => controller.skipBreak(),
                                      child: Text(l10n.timerSkipBreakButton),
                                    )
                                  else
                                    OutlinedButton.icon(
                                      style: backdropOutlinedStyle,
                                      onPressed: () => _handleFinishEarly(
                                        context,
                                        ref.read(timerControllerProvider),
                                      ),
                                      icon: const Icon(Icons.stop_rounded),
                                      label: Text(l10n.timerFinishSave),
                                    ),
                                  TextButton(
                                    onPressed: () =>
                                        _confirmDiscardSession(context),
                                    child: Text(
                                      l10n.timerDiscard,
                                      style: hasBackdrop
                                          ? TextStyle(
                                              color: mutedForegroundColor,
                                            )
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Bottom 4-Action Bar (dimmed while running to keep focus clean)
                  if (!isShort)
                    IgnorePointer(
                      ignoring: timerMeta.status == TimerStatus.running,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 220),
                        opacity:
                            timerMeta.status == TimerStatus.running ? 0.32 : 1,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            tokens.pagePadding,
                            4,
                            tokens.pagePadding,
                            12,
                          ),
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            alignment: WrapAlignment.spaceEvenly,
                            children: [
                              _BottomToolButton(
                                icon: timerMeta.mode == TimerMode.countdown
                                    ? Icons.hourglass_bottom_rounded
                                    : Icons.timer_outlined,
                                label: timerMeta.mode == TimerMode.countdown
                                    ? l10n.timerModeCountdown
                                    : l10n.timerModeStopwatch,
                                foregroundOverride:
                                    hasBackdrop ? foregroundColor : null,
                                onTap: timerMeta.hasActiveSession
                                    ? null
                                    : () => controller.setMode(
                                          timerMeta.mode == TimerMode.countdown
                                              ? TimerMode.stopwatch
                                              : TimerMode.countdown,
                                        ),
                              ),
                              _BottomToolButton(
                                icon: Icons.tune_rounded,
                                label: l10n.analyticsMinutesUnit(
                                  timerMeta.plannedMinutes,
                                ),
                                foregroundOverride:
                                    hasBackdrop ? foregroundColor : null,
                                onTap: timerMeta.hasActiveSession ||
                                        timerMeta.mode == TimerMode.stopwatch
                                    ? null
                                    : () => _openCustomDurationSheet(context),
                              ),
                              _BottomToolButton(
                                icon: Icons.swap_horiz_rounded,
                                label: l10n.timerSwitchTaskTitle,
                                foregroundOverride:
                                    hasBackdrop ? foregroundColor : null,
                                onTap: () => _openTaskPicker(context),
                              ),
                              _BottomToolButton(
                                icon: noiseState.isPlaying
                                    ? Icons.graphic_eq_rounded
                                    : Icons.music_note_rounded,
                                label: l10n.timerWhiteNoiseTitle,
                                foregroundOverride:
                                    hasBackdrop ? foregroundColor : null,
                                onTap: () => _openWhiteNoiseSheet(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );

    final wrappedContent = AnnotatedRegion<SystemUiOverlayStyle>(
      value: hasBackdrop || theme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: TimerBackgroundBackdrop(
        bgState: bgState,
        child: content,
      ),
    );

    if (widget.embedded) return wrappedContent;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: wrappedContent,
    );
  }

  Future<void> _confirmDiscardSession(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(l10n.timerDiscardConfirmTitle),
        content: Text(l10n.timerDiscardConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dCtx).pop(false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dCtx).pop(true),
            child: Text(l10n.timerDiscard),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(timerControllerProvider.notifier).discardActiveSession();
    }
  }

  Future<void> _openCustomDurationSheet(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final controller = ref.read(timerControllerProvider.notifier);
    var minutes = ref.read(timerControllerProvider).plannedMinutes;
    final numCtrl = TextEditingController(text: '$minutes');

    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          void updateMinutes(int next) {
            final clamped = next.clamp(1, 180);
            setSheetState(() {
              minutes = clamped;
              numCtrl.text = '$clamped';
            });
          }

          return Padding(
            padding: EdgeInsets.all(tokens.pagePadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.timerCustomDurationLabel(minutes),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () => updateMinutes(minutes - 5),
                      child: const Text('-5'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: numCtrl,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          labelText: l10n.timerMinutesInputLabel,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(tokens.chipRadius),
                          ),
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v.trim());
                          if (parsed != null && parsed >= 1 && parsed <= 180) {
                            setSheetState(() => minutes = parsed);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () => updateMinutes(minutes + 5),
                      child: const Text('+5'),
                    ),
                  ],
                ),
                Slider(
                  value: minutes.toDouble(),
                  min: 1,
                  max: 180,
                  divisions: 179,
                  label: '$minutes',
                  onChanged: (v) => updateMinutes(v.round()),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    final typed = int.tryParse(numCtrl.text.trim());
                    final finalMin = (typed ?? minutes).clamp(1, 180);
                    Navigator.of(sheetCtx).pop(finalMin);
                  },
                  child: Text(l10n.saveAction),
                ),
                const _TimerKeyboardSpacer(),
              ],
            ),
          );
        },
      ),
    );
    numCtrl.dispose();
    if (picked != null) {
      controller.setPlannedMinutes(picked);
    }
  }

  Future<void> _openTaskPicker(BuildContext context) async {
    final hasActive = ref.read(timerControllerProvider).hasActiveSession;
    final picked = await showModalBottomSheet<_PickedTimerTask>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _TimerTaskPickerSheet(
        isRunningSession: hasActive,
      ),
    );
    if (picked == null) return;
    final controller = ref.read(timerControllerProvider.notifier);
    if (hasActive) {
      await controller.switchTask(
        newTaskId: picked.taskId,
        newTaskTitle: picked.title,
        newProjectId: picked.projectId,
      );
    } else {
      controller.selectTaskForIdle(
        taskId: picked.taskId,
        taskTitle: picked.title,
        projectId: picked.projectId,
        customPomodoroMin: picked.customPomodoroMin,
      );
    }
  }

  Future<void> _handleFinishEarly(
    BuildContext context,
    TimerState state,
  ) async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(timerControllerProvider.notifier);

    if (state.mode == TimerMode.stopwatch) {
      await controller.finishAndSave(wasInterrupted: false);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text(l10n.timerSessionSavedSnackbar)),
        );
      return;
    }

    final elapsedMin = (state.elapsedSeconds / 60).round().clamp(1, 180);
    final result = await showDialog<_PartialStopDecision>(
      context: context,
      builder: (dialogCtx) => _PartialInterruptionDialog(
        elapsedMinutes: elapsedMin,
      ),
    );
    if (result == null) return;

    await controller.finishAndSave(wasInterrupted: true);

    if (result.wasteReason != null && result.wasteMinutes > 0) {
      final todayRepo = ref.read(todayRepositoryProvider);
      final logicalDate =
          state.logicalDate ?? await todayRepo.computeLogicalToday();
      await todayRepo.addTimeWaste(
        date: logicalDate,
        reason: result.wasteReason!,
        minutes: result.wasteMinutes,
      );
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(l10n.timerSessionSavedSnackbar)),
      );
  }

  Future<void> _openManualSessionDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final projects =
        ref.read(projectsWithStatsStreamProvider(false)).value ?? const [];
    final meta = ref.read(timerControllerProvider);
    final submission = await showDialog<_ManualSessionSubmission>(
      context: context,
      builder: (_) => _ManualSessionDialog(
        projects: [for (final p in projects) p.project],
        initialProjectId: meta.projectId,
        initialTaskId: meta.taskId,
      ),
    );
    if (submission == null) return;

    await ref.read(pomodoroRepositoryProvider).addManualSession(
          durationMinutes: submission.minutes,
          startedAtLocal: submission.startedAtLocal,
          projectId: submission.projectId,
          taskId: submission.taskId,
        );
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(l10n.timerManualSaved(submission.minutes))),
      );
  }

  Future<void> _openWhiteNoiseSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (_) => const _WhiteNoiseSheet(),
    );
  }

  Future<void> _openBackgroundPickerSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _BackgroundPickerSheet(),
    );
  }
}

/// Isolated ticking ring + clock so 1-second timer ticks only repaint this
/// widget rather than rebuilding the whole [FocusTimerScreen].
class _TickingTimerRing extends ConsumerWidget {
  const _TickingTimerRing({
    required this.ringSize,
    required this.hasAtmosphericBackground,
  });

  final double ringSize;
  final bool hasAtmosphericBackground;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final tick = ref.watch(
      timerControllerProvider.select((s) => (
            progress: s.progress,
            displaySeconds: s.displaySeconds,
            plannedMinutes: s.plannedMinutes,
            mode: s.mode,
            status: s.status,
            phase: s.phase,
          )),
    );
    final clockText = PomodoroMath.formatDurationClock(tick.displaySeconds);
    final isBreak = tick.phase != TimerSessionPhase.focus;
    final activeColor = tick.status == TimerStatus.finished
        ? tokens.successColor
        : (isBreak ? theme.colorScheme.secondary : theme.colorScheme.primary);
    final clockColor =
        hasAtmosphericBackground ? Colors.white : theme.colorScheme.onSurface;
    final labelColor = hasAtmosphericBackground
        ? Colors.white70
        : theme.colorScheme.onSurfaceVariant;
    final trackColor = hasAtmosphericBackground
        ? Colors.white.withValues(alpha: 0.28)
        : tokens.ringTrackColor;

    final phaseLabel = switch (tick.phase) {
      TimerSessionPhase.focus => tick.mode == TimerMode.countdown
          ? l10n.timerModeCountdown
          : l10n.timerModeStopwatch,
      TimerSessionPhase.shortBreak => l10n.timerPhaseShortBreak,
      TimerSessionPhase.longBreak => l10n.timerPhaseLongBreak,
    };

    final showWheel = tick.status == TimerStatus.idle &&
        tick.mode == TimerMode.countdown &&
        tick.phase == TimerSessionPhase.focus;

    return SizedBox(
      width: ringSize,
      height: ringSize,
      child: CustomPaint(
        painter: _TickedTimerRingPainter(
          progress: tick.progress,
          trackColor: trackColor,
          activeColor: hasAtmosphericBackground &&
                  tick.status != TimerStatus.finished &&
                  !isBreak
              ? Colors.white
              : activeColor,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: showWheel
                        ? _IdleMinuteWheel(
                            key: const ValueKey('timer-idle-wheel'),
                            plannedMinutes: tick.plannedMinutes,
                            color: clockColor,
                            maxHeight: (ringSize * 0.40).clamp(60.0, 112.0),
                          )
                        : Directionality(
                            key: const ValueKey('timer-fixed-clock'),
                            textDirection: TextDirection.ltr,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                clockText,
                                style: theme.textTheme.displayMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: clockColor,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    phaseLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: labelColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IdleMinuteWheel extends ConsumerStatefulWidget {
  const _IdleMinuteWheel({
    super.key,
    required this.plannedMinutes,
    required this.color,
    required this.maxHeight,
  });

  final int plannedMinutes;
  final Color color;
  final double maxHeight;

  @override
  ConsumerState<_IdleMinuteWheel> createState() => _IdleMinuteWheelState();
}

class _IdleMinuteWheelState extends ConsumerState<_IdleMinuteWheel> {
  static const int _minMinutes = 1;
  static const int _maxMinutes = 180;
  late FixedExtentScrollController _wheelController;
  bool _programmaticJump = false;

  @override
  void initState() {
    super.initState();
    final initialIdx =
        (widget.plannedMinutes - _minMinutes).clamp(0, _maxMinutes - 1);
    _wheelController = FixedExtentScrollController(initialItem: initialIdx);
  }

  @override
  void didUpdateWidget(covariant _IdleMinuteWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.plannedMinutes != widget.plannedMinutes &&
        _wheelController.hasClients) {
      final targetIdx =
          (widget.plannedMinutes - _minMinutes).clamp(0, _maxMinutes - 1);
      if (_wheelController.selectedItem != targetIdx) {
        _programmaticJump = true;
        _wheelController.jumpToItem(targetIdx);
        _programmaticJump = false;
      }
    }
  }

  @override
  void dispose() {
    _wheelController.dispose();
    super.dispose();
  }

  void _stepMinutes(int delta) {
    final next = (widget.plannedMinutes + delta).clamp(_minMinutes, _maxMinutes);
    if (next == widget.plannedMinutes) return;
    HapticFeedback.selectionClick();
    ref.read(timerControllerProvider.notifier).setPlannedMinutes(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle = theme.textTheme.displayMedium?.copyWith(
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _stepMinutes(1),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _stepMinutes(-1),
      },
      child: Focus(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            height: widget.maxHeight,
            width: 190,
            child: ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.white,
                  Colors.white,
                  Colors.transparent,
                ],
                stops: [0.0, 0.24, 0.76, 1.0],
              ).createShader(bounds),
              blendMode: BlendMode.dstIn,
              child: ListWheelScrollView.useDelegate(
                key: const ValueKey('timer-minute-wheel'),
                controller: _wheelController,
                itemExtent: 52,
                diameterRatio: 1.45,
                perspective: 0.003,
                physics: const FixedExtentScrollPhysics(),
                onSelectedItemChanged: (idx) {
                  if (_programmaticJump) return;
                  final mins = idx + _minMinutes;
                  HapticFeedback.selectionClick();
                  ref
                      .read(timerControllerProvider.notifier)
                      .setPlannedMinutes(mins);
                },
                childDelegate: ListWheelChildBuilderDelegate(
                  childCount: _maxMinutes - _minMinutes + 1,
                  builder: (_, idx) {
                    final mins = idx + _minMinutes;
                    final selected = mins == widget.plannedMinutes;
                    final label = '${mins.toString().padLeft(2, '0')}:00';
                    return Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          style: baseStyle?.copyWith(
                            color: selected
                                ? widget.color
                                : widget.color.withValues(alpha: 0.38),
                            fontSize: selected
                                ? baseStyle.fontSize
                                : (baseStyle.fontSize ?? 44) * 0.74,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomToolButton extends StatelessWidget {
  const _BottomToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.foregroundOverride,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? foregroundOverride;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onTap != null;
    final baseFg = foregroundOverride ?? theme.colorScheme.onSurface;
    final fg = enabled ? baseFg : baseFg.withValues(alpha: 0.38);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 64, minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: fg),
              const SizedBox(height: 4),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(color: fg),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TickedTimerRingPainter extends CustomPainter {
  const _TickedTimerRingPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = math.min(size.width, size.height) / 2 - 4;
    final innerR = outerR - 14;
    const totalTicks = 90;

    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final litTicks = (progress.clamp(0.0, 1.0) * totalTicks).round();

    for (var i = 0; i < totalTicks; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / totalTicks);
      final p1 = Offset(
        center.dx + math.cos(angle) * innerR,
        center.dy + math.sin(angle) * innerR,
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * outerR,
        center.dy + math.sin(angle) * outerR,
      );
      canvas.drawLine(p1, p2, i < litTicks ? activePaint : trackPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TickedTimerRingPainter oldDelegate) {
    const totalTicks = 90;
    final oldLit = (oldDelegate.progress.clamp(0.0, 1.0) * totalTicks).round();
    final newLit = (progress.clamp(0.0, 1.0) * totalTicks).round();
    return oldLit != newLit ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

class _PickedTimerTask {
  const _PickedTimerTask({
    this.taskId,
    required this.title,
    this.projectId,
    this.customPomodoroMin,
  });

  final String? taskId;
  final String title;
  final String? projectId;
  final int? customPomodoroMin;
}

class _TimerTaskPickerSheet extends ConsumerStatefulWidget {
  const _TimerTaskPickerSheet({required this.isRunningSession});

  final bool isRunningSession;

  @override
  ConsumerState<_TimerTaskPickerSheet> createState() =>
      _TimerTaskPickerSheetState();
}

class _TimerTaskPickerSheetState extends ConsumerState<_TimerTaskPickerSheet> {
  String _filter = 'today'; // 'today' | 'inbox'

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
    final tasksAsync = ref.watch(dayTasksStreamProvider(todayDate));
    final inboxAsync = ref.watch(inboxItemsStreamProvider);
    final unitMin = settings?.pomodoroFocusMin ?? 25;

    return Padding(
      padding: EdgeInsets.all(tokens.pagePadding),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: 'today',
                        label: Text(l10n.hubSmartToday),
                      ),
                      ButtonSegment(
                        value: 'inbox',
                        label: Text(l10n.hubSmartInbox),
                      ),
                    ],
                    selected: {_filter},
                    onSelectionChanged: (sel) =>
                        setState(() => _filter = sel.first),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: l10n.todayAddTaskButton,
                  onPressed: () async {
                    final title = await _quickAddPrompt(context);
                    if (title == null || title.isEmpty) return;
                    try {
                      if (_filter == 'today') {
                        await ref
                            .read(todayRepositoryProvider)
                            .addTask(date: todayDate, title: title);
                      } else {
                        await ref
                            .read(inboxRepositoryProvider)
                            .addInboxItem(title: title);
                      }
                      ref
                          .read(syncControllerProvider.notifier)
                          .scheduleInactivitySync();
                    } on FrozenDayException {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..clearSnackBars()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(l10n.todayFrozenErrorSnackbar),
                          ),
                        );
                    }
                  },
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            if (widget.isRunningSession) ...[
              const SizedBox(height: 8),
              Text(
                l10n.timerSwitchTaskNotice,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.secondary,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Flexible(
              child: _filter == 'today'
                  ? _buildTodayTaskList(
                      tasksAsync.value ?? const [],
                      unitMin,
                      l10n,
                    )
                  : _buildInboxList(
                      inboxAsync.value ?? const [],
                      todayDate,
                      l10n,
                    ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.timerCloseButton),
            ),
            const _TimerKeyboardSpacer(),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayTaskList(
    List<TaskWithSubtasks> items,
    int unitMin,
    AppLocalizations l10n,
  ) {
    final incomplete = [
      for (final item in items)
        if (!item.effectiveCompleted) item,
    ];
    if (incomplete.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(l10n.todayEmptyTasksTitle, textAlign: TextAlign.center),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      itemCount: incomplete.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (ctx, i) {
        final item = incomplete[i];
        final t = item.task;
        final est = item.effectiveEstimatedMinutes;
        final poms = PomodoroMath.derivedPomodoroCount(
          minutes: est,
          unitMinutes: t.customPomodoroMin ?? unitMin,
        );
        return ListTile(
          title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: est > 0 ? Text('${est}m · $poms×') : null,
          trailing: IconButton(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(Icons.play_circle_fill_rounded),
            color: Theme.of(ctx).colorScheme.primary,
            onPressed: () => Navigator.of(ctx).pop(
              _PickedTimerTask(
                taskId: t.id,
                title: t.title,
                projectId: t.projectId,
                customPomodoroMin: t.customPomodoroMin,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInboxList(
    List<TaskItem> items,
    String todayDate,
    AppLocalizations l10n,
  ) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(l10n.inboxEmptyTitle, textAlign: TextAlign.center),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      itemCount: items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (ctx, i) {
        final item = items[i];
        return ListTile(
          title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: item.estimatedMinutes > 0
              ? Text('${item.estimatedMinutes}m')
              : null,
          trailing: IconButton(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(Icons.play_circle_fill_rounded),
            color: Theme.of(ctx).colorScheme.primary,
            onPressed: () async {
              try {
                final taskId = await ref
                    .read(inboxRepositoryProvider)
                    .scheduleToDate(
                      inboxItemId: item.id,
                      targetDate: todayDate,
                    );
                ref
                    .read(syncControllerProvider.notifier)
                    .scheduleInactivitySync();
                if (!ctx.mounted) return;
                Navigator.of(ctx).pop(
                  _PickedTimerTask(
                    taskId: taskId,
                    title: item.title,
                    projectId: item.projectId,
                  ),
                );
              } on FrozenDayException {
                if (!ctx.mounted) return;
                ScaffoldMessenger.of(ctx)
                  ..clearSnackBars()
                  ..showSnackBar(
                    SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)),
                  );
              }
            },
          ),
        );
      },
    );
  }

  Future<String?> _quickAddPrompt(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final res = await showDialog<String>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(l10n.todayAddTaskDialogTitle),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.todayTaskTitleHint),
          onSubmitted: (v) => Navigator.of(dCtx).pop(v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dCtx).pop(),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dCtx).pop(ctrl.text.trim()),
            child: Text(l10n.addAction),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return res;
  }
}

class _PartialStopDecision {
  const _PartialStopDecision({this.wasteReason, this.wasteMinutes = 0});

  final String? wasteReason;
  final int wasteMinutes;
}

class _PartialInterruptionDialog extends StatefulWidget {
  const _PartialInterruptionDialog({required this.elapsedMinutes});

  final int elapsedMinutes;

  @override
  State<_PartialInterruptionDialog> createState() =>
      _PartialInterruptionDialogState();
}

class _PartialInterruptionDialogState
    extends State<_PartialInterruptionDialog> {
  String? _selectedReasonKey;
  int _wasteMinutes = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.timerPartialSaveTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.timerPartialSaveBody(widget.elapsedMinutes)),
            const SizedBox(height: 12),
            Text(
              l10n.timerInterruptionReasonLabel,
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final key in WasteReasonHelper.presetKeys)
                  ChoiceChip(
                    selected: _selectedReasonKey == key,
                    label: Text(WasteReasonHelper.localizedLabel(l10n, key)),
                    onSelected: (sel) => setState(
                      () => _selectedReasonKey = sel ? key : null,
                    ),
                  ),
              ],
            ),
            if (_selectedReasonKey != null) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                children: [
                  for (final mins in [5, 10, 15, 30])
                    ChoiceChip(
                      selected: _wasteMinutes == mins,
                      label: Text('${mins}m'),
                      onSelected: (_) => setState(() => _wasteMinutes = mins),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelAction),
        ),
        OutlinedButton(
          onPressed: () =>
              Navigator.of(context).pop(const _PartialStopDecision()),
          child: Text(l10n.timerInterruptionSkip),
        ),
        if (_selectedReasonKey != null)
          FilledButton(
            onPressed: () => Navigator.of(context).pop(
              _PartialStopDecision(
                wasteReason: _selectedReasonKey,
                wasteMinutes: _wasteMinutes,
              ),
            ),
            child: Text(l10n.timerInterruptionSaveWithWaste),
          ),
      ],
    );
  }
}

class _ManualSessionSubmission {
  const _ManualSessionSubmission({
    required this.minutes,
    required this.startedAtLocal,
    this.projectId,
    this.taskId,
  });

  final int minutes;
  final DateTime startedAtLocal;
  final String? projectId;
  final String? taskId;
}

class _ManualSessionDialog extends StatefulWidget {
  const _ManualSessionDialog({
    required this.projects,
    this.initialProjectId,
    this.initialTaskId,
  });

  final List<Project> projects;
  final String? initialProjectId;
  final String? initialTaskId;

  @override
  State<_ManualSessionDialog> createState() => _ManualSessionDialogState();
}

class _ManualSessionDialogState extends State<_ManualSessionDialog> {
  int _minutes = 25;
  final TextEditingController _minutesCtrl = TextEditingController(text: '25');
  String? _projectId;
  DateTime? _customStartLocal;

  @override
  void initState() {
    super.initState();
    _projectId = widget.initialProjectId;
  }

  @override
  void dispose() {
    _minutesCtrl.dispose();
    super.dispose();
  }

  DateTime get _effectiveStartLocal =>
      _customStartLocal ?? DateTime.now().subtract(Duration(minutes: _minutes));

  Future<void> _pickStartDateTime() async {
    final current = _effectiveStartLocal;
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null || !mounted) return;
    setState(() {
      _customStartLocal = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final formattedStart =
        DateFormat.yMMMd(locale).add_jm().format(_effectiveStartLocal);

    return AlertDialog(
      title: Text(l10n.timerManualSessionTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${l10n.timerManualDurationMinutes}: $_minutes',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final m in [15, 25, 45, 50, 60, 90, 120])
                  ChoiceChip(
                    selected: _minutes == m,
                    label: Text('${m}m'),
                    onSelected: (_) => setState(() {
                      _minutes = m;
                      _minutesCtrl.text = '$m';
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _minutesCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.timerMinutesInputLabel,
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) {
                final parsed = int.tryParse(v.trim());
                if (parsed != null && parsed >= 1 && parsed <= 720) {
                  setState(() => _minutes = parsed);
                }
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.timerManualDateLabel),
              subtitle: Text(formattedStart),
              trailing: TextButton(
                onPressed: _pickStartDateTime,
                child: Text(l10n.timerManualPickTimeButton),
              ),
            ),
            if (widget.projects.isNotEmpty) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<String?>(
                initialValue: widget.projects.any((p) => p.id == _projectId)
                    ? _projectId
                    : null,
                decoration: InputDecoration(labelText: l10n.todayProjectLabel),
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
            ],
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
            final typed = int.tryParse(_minutesCtrl.text.trim());
            final safeMin = (typed ?? _minutes).clamp(1, 720);
            final computedStart = _customStartLocal ??
                DateTime.now().subtract(Duration(minutes: safeMin));
            Navigator.of(context).pop(
              _ManualSessionSubmission(
                minutes: safeMin,
                startedAtLocal: computedStart,
                projectId: _projectId,
                taskId: widget.initialTaskId,
              ),
            );
          },
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}


class _WhiteNoiseSheet extends ConsumerWidget {
  const _WhiteNoiseSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final noise = ref.watch(whiteNoiseControllerProvider);
    final notifier = ref.read(whiteNoiseControllerProvider.notifier);

    String labelFor(WhiteNoiseTrack track) => switch (track) {
          WhiteNoiseTrack.off => l10n.timerNoiseOff,
          WhiteNoiseTrack.rain => l10n.timerNoiseRain,
          WhiteNoiseTrack.wind => l10n.timerNoiseWind,
          WhiteNoiseTrack.brown => l10n.timerNoiseBrown,
          WhiteNoiseTrack.cafe => l10n.timerNoiseCafe,
        };

    return Padding(
      padding: EdgeInsets.all(tokens.pagePadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.music_note_rounded, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.timerWhiteNoiseTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (noise.track != WhiteNoiseTrack.off)
                IconButton(
                  tooltip: noise.isPlaying ? l10n.timerPause : l10n.timerResume,
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  icon: Icon(
                    noise.isPlaying
                        ? Icons.pause_circle_outline_rounded
                        : Icons.play_circle_outline_rounded,
                  ),
                  onPressed: () => notifier.togglePlayback(),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final track in WhiteNoiseTrack.values)
                ChoiceChip(
                  selected: noise.track == track,
                  label: Text(labelFor(track)),
                  onSelected: (_) => notifier.selectTrack(track),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                l10n.timerNoiseVolumeLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Slider(
                  value: noise.volume,
                  onChanged: noise.track == WhiteNoiseTrack.off
                      ? null
                      : (v) => notifier.setVolume(v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _BackgroundPickerSheet extends ConsumerWidget {
  const _BackgroundPickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final bgState = ref.watch(timerBackgroundControllerProvider);
    final notifier = ref.read(timerBackgroundControllerProvider.notifier);

    String titleFor(String id) => switch (id) {
          'none' => l10n.timerBgNone,
          'serene_dawn' => l10n.timerBgSereneDawn,
          'emerald_mist' => l10n.timerBgEmeraldMist,
          'night_sky' => l10n.timerBgNightSky,
          'warm_sand' => l10n.timerBgWarmSand,
          'ink_minimal' => l10n.timerBgInkMinimal,
          _ => id,
        };

    return Padding(
      padding: EdgeInsets.all(tokens.pagePadding),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.wallpaper_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.timerBackgroundTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.timerBgLocalOnlyHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final preset in kBuiltInTimerBackgrounds)
                  InkWell(
                    onTap: () => notifier.selectPreset(preset.id),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 104,
                      height: 84,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: bgState.selectedId == preset.id
                              ? theme.colorScheme.primary
                              : tokens.borderColor,
                          width: bgState.selectedId == preset.id ? 2.5 : 1,
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: preset.kind == TimerBackgroundKind.none
                              ? [
                                  theme.colorScheme.surfaceContainerHighest,
                                  theme.colorScheme.surface,
                                ]
                              : preset.previewColors,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (preset.assetPath != null)
                            Image.asset(
                              preset.assetPath!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              color: preset.kind == TimerBackgroundKind.none
                                  ? theme.colorScheme.surface
                                      .withValues(alpha: 0.85)
                                  : Colors.black.withValues(alpha: 0.55),
                              child: Text(
                                titleFor(preset.id),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: preset.kind == TimerBackgroundKind.none
                                      ? theme.colorScheme.onSurface
                                      : Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await notifier.pickCustomPhoto();
                if (picked && context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(l10n.timerBgPickPhoto),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _TimerKeyboardSpacer extends StatelessWidget {
  const _TimerKeyboardSpacer();

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: MediaQuery.viewInsetsOf(context).bottom);
  }
}

`

---

## lib/features/timer/mini_timer_pill.dart
- **Path:** lib/features/timer/mini_timer_pill.dart

`dart
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/utils/pomodoro_math.dart';
import '../../l10n/app_localizations.dart';
import 'focus_timer_screen.dart';
import 'timer_controller.dart';

/// Constant In-App Mini-Timer placed inside [AppShell] (never a Hero).
/// Visible only while an active or finished focus session exists.
class MiniTimerWidget extends ConsumerWidget {
  const MiniTimerWidget({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(
      timerControllerProvider.select((s) => (
            hasActiveSession: s.hasActiveSession,
            status: s.status,
            mode: s.mode,
            phase: s.phase,
            displaySeconds: s.displaySeconds,
            progress: s.progress,
          )),
    );
    if (!timer.hasActiveSession) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final isPaused = timer.status == TimerStatus.paused;
    final isFinished = timer.status == TimerStatus.finished;
    final isBreak = timer.phase != TimerSessionPhase.focus;

    final accent = isFinished
        ? tokens.successColor
        : (isPaused
            ? tokens.warningAmberColor
            : (isBreak
                ? theme.colorScheme.secondary
                : theme.colorScheme.primary));

    final clockText = timer.mode == TimerMode.countdown
        ? '${(timer.displaySeconds / 60).ceil()}'
        : PomodoroMath.formatDurationClock(timer.displaySeconds);

    return Semantics(
      button: true,
      label: l10n.timerScreenTitle,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const FocusTimerScreen(),
            ),
          ),
          customBorder: const CircleBorder(),
          child: Container(
            width: compact ? 54 : 64,
            height: compact ? 54 : 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.surface,
              border: Border.all(color: accent, width: 2),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.14),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _MiniRingPainter(
                  progress: isFinished ? 1.0 : timer.progress,
                  trackColor: tokens.ringTrackColor,
                  progressColor: accent,
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              isFinished ? '✓' : clockText,
                              maxLines: 1,
                              style: (compact
                                      ? theme.textTheme.labelLarge
                                      : theme.textTheme.titleSmall)
                                  ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: accent,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (timer.mode == TimerMode.countdown && !isFinished)
                          Icon(
                            isPaused
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 12,
                            color: accent,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniRingPainter extends CustomPainter {
  const _MiniRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 3.5;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke * 2) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.progressColor != progressColor;
}

`

---

## lib/features/timer/timer_background_service.dart
- **Path:** lib/features/timer/timer_background_service.dart

`dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/l10n/locale_provider.dart';

enum TimerBackgroundKind { none, assetPreset, customPhoto }

class TimerBackgroundPreset {
  const TimerBackgroundPreset({
    required this.id,
    required this.kind,
    this.assetPath,
    required this.previewColors,
  });

  final String id;
  final TimerBackgroundKind kind;
  final String? assetPath;
  final List<Color> previewColors;
}

const List<TimerBackgroundPreset> kBuiltInTimerBackgrounds = [
  TimerBackgroundPreset(
    id: 'none',
    kind: TimerBackgroundKind.none,
    previewColors: [Color(0xFF1F242D), Color(0xFF2D3542)],
  ),
  TimerBackgroundPreset(
    id: 'night_sky',
    kind: TimerBackgroundKind.assetPreset,
    assetPath: 'assets/backgrounds/night_sky.webp',
    previewColors: [Color(0xFF0B1026), Color(0xFF182248)],
  ),
  TimerBackgroundPreset(
    id: 'serene_dawn',
    kind: TimerBackgroundKind.assetPreset,
    assetPath: 'assets/backgrounds/serene_dawn.webp',
    previewColors: [Color(0xFF192442), Color(0xFF5C4460)],
  ),
  TimerBackgroundPreset(
    id: 'emerald_mist',
    kind: TimerBackgroundKind.assetPreset,
    assetPath: 'assets/backgrounds/emerald_mist.webp',
    previewColors: [Color(0xFF0B2220), Color(0xFF18443A)],
  ),
  TimerBackgroundPreset(
    id: 'warm_sand',
    kind: TimerBackgroundKind.assetPreset,
    assetPath: 'assets/backgrounds/warm_sand.webp',
    previewColors: [Color(0xFF2E251E), Color(0xFF5C4836)],
  ),
  TimerBackgroundPreset(
    id: 'ink_minimal',
    kind: TimerBackgroundKind.assetPreset,
    assetPath: 'assets/backgrounds/ink_minimal.webp',
    previewColors: [Color(0xFF12161C), Color(0xFF1E242E)],
  ),
];

class TimerBackgroundState {
  const TimerBackgroundState({
    required this.selectedId,
    this.customPhotoPath,
  });

  final String selectedId;
  final String? customPhotoPath;

  TimerBackgroundPreset get activePreset => kBuiltInTimerBackgrounds.firstWhere(
        (b) => b.id == selectedId,
        orElse: () => kBuiltInTimerBackgrounds.first,
      );

  bool get isCustomPhotoActive =>
      selectedId == 'custom' &&
      customPhotoPath != null &&
      customPhotoPath!.isNotEmpty &&
      File(customPhotoPath!).existsSync();

  bool get hasAtmosphericBackground =>
      isCustomPhotoActive ||
      (selectedId != 'none' &&
          kBuiltInTimerBackgrounds.any((b) => b.id == selectedId));

  TimerBackgroundState copyWith({
    String? selectedId,
    String? customPhotoPath,
  }) {
    return TimerBackgroundState(
      selectedId: selectedId ?? this.selectedId,
      customPhotoPath: customPhotoPath ?? this.customPhotoPath,
    );
  }
}

/// Manages local-only timer screen backgrounds (`SharedPreferences` + local app
/// documents directory). Never uploaded or synced to Supabase.
class TimerBackgroundController extends Notifier<TimerBackgroundState> {
  static const _prefsBgIdKey = 'timer_bg_id';
  static const _prefsPhotoPathKey = 'timer_bg_photo_path';
  static const int maxCustomPhotoDimension = 1080;

  @override
  TimerBackgroundState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final selectedId = prefs.getString(_prefsBgIdKey) ?? 'none';
    final photoPath = prefs.getString(_prefsPhotoPathKey);
    return TimerBackgroundState(
      selectedId: selectedId,
      customPhotoPath: photoPath,
    );
  }

  Future<void> selectPreset(String presetId) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_prefsBgIdKey, presetId);
    state = state.copyWith(selectedId: presetId);
  }

  /// Picks a local gallery image (`<= 1080px`) and stores a local copy inside
  /// app storage so it persists offline without ever syncing to cloud.
  Future<bool> pickCustomPhoto({ImagePicker? picker}) async {
    final resolvedPicker = picker ?? ImagePicker();
    final XFile? file = await resolvedPicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: maxCustomPhotoDimension.toDouble(),
      maxHeight: maxCustomPhotoDimension.toDouble(),
      imageQuality: 85,
    );
    if (file == null) return false;

    final rawBytes = await file.readAsBytes();
    final boundedBytes = await _downscaleIfNeeded(rawBytes);

    final docs = await getApplicationDocumentsDirectory();
    final bgDir = Directory(p.join(docs.path, 'timer_backgrounds'));
    if (!bgDir.existsSync()) {
      await bgDir.create(recursive: true);
    }
    final targetFile = File(p.join(bgDir.path, 'custom_timer_bg.png'));
    await targetFile.writeAsBytes(boundedBytes, flush: true);

    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_prefsBgIdKey, 'custom');
    await prefs.setString(_prefsPhotoPathKey, targetFile.path);
    state = TimerBackgroundState(
      selectedId: 'custom',
      customPhotoPath: targetFile.path,
    );
    return true;
  }

  /// Guarantees local desktop/mobile photos never exceed [maxCustomPhotoDimension]px.
  static Future<List<int>> _downscaleIfNeeded(List<int> rawBytes) async {
    try {
      final codec = await ui.instantiateImageCodec(
        rawBytes is Uint8List ? rawBytes : Uint8List.fromList(rawBytes),
      );
      final frame = await codec.getNextFrame();
      final src = frame.image;
      if (src.width <= maxCustomPhotoDimension &&
          src.height <= maxCustomPhotoDimension) {
        src.dispose();
        codec.dispose();
        return rawBytes;
      }
      final ratio = src.width >= src.height
          ? maxCustomPhotoDimension / src.width
          : maxCustomPhotoDimension / src.height;
      final targetW = (src.width * ratio).round().clamp(1, maxCustomPhotoDimension);
      final targetH = (src.height * ratio).round().clamp(1, maxCustomPhotoDimension);
      src.dispose();
      codec.dispose();

      final resizedCodec = await ui.instantiateImageCodec(
        rawBytes is Uint8List ? rawBytes : Uint8List.fromList(rawBytes),
        targetWidth: targetW,
        targetHeight: targetH,
      );
      final resizedFrame = await resizedCodec.getNextFrame();
      final byteData =
          await resizedFrame.image.toByteData(format: ui.ImageByteFormat.png);
      resizedFrame.image.dispose();
      resizedCodec.dispose();
      if (byteData != null) {
        return byteData.buffer.asUint8List();
      }
    } catch (_) {
      // Fallback to original bytes if codec decoding fails.
    }
    return rawBytes;
  }
}

final timerBackgroundControllerProvider =
    NotifierProvider<TimerBackgroundController, TimerBackgroundState>(
  TimerBackgroundController.new,
);

/// Full-bleed atmospheric backdrop with a mandatory WCAG AA dark contrast scrim.
class TimerBackgroundBackdrop extends StatelessWidget {
  const TimerBackgroundBackdrop({
    super.key,
    required this.bgState,
    required this.child,
  });

  final TimerBackgroundState bgState;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!bgState.hasAtmosphericBackground) {
      return child;
    }

    Widget imageLayer;
    if (bgState.isCustomPhotoActive) {
      imageLayer = Image.file(
        File(bgState.customPhotoPath!),
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
    } else {
      final preset = bgState.activePreset;
      imageLayer = DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: preset.previewColors,
          ),
        ),
        child: preset.assetPath != null
            ? Image.asset(
                preset.assetPath!,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              )
            : null,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(child: imageLayer),
        // Mandatory dark scrim layer ensuring >= 4.5:1 WCAG AA readability
        // for the white clock digits, tick ring, and controls.
        const Positioned.fill(
          key: ValueKey('timer_background_scrim'),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x8A080B12),
                  Color(0x70080B12),
                  Color(0xA6080B12),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

`

---

## lib/features/timer/timer_controller.dart
- **Path:** lib/features/timer/timer_controller.dart

`dart
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_service.dart';
import '../../core/utils/deterministic_uuid.dart';
import '../../core/utils/logical_date.dart';
import '../../core/utils/pomodoro_math.dart';
import '../../core/utils/utc_time.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/pomodoro_repository.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';

enum TimerMode { countdown, stopwatch }

enum TimerStatus { idle, running, paused, finished, needsRecovery }

enum TimerSessionPhase { focus, shortBreak, longBreak }

class TimerPreset {
  const TimerPreset({
    required this.focusMin,
    required this.breakMin,
  });

  final int focusMin;
  final int breakMin;

  String get label => '$focusMin/$breakMin';
}

const List<TimerPreset> kDefaultTimerPresets = [
  TimerPreset(focusMin: 25, breakMin: 5),
  TimerPreset(focusMin: 50, breakMin: 10),
  TimerPreset(focusMin: 90, breakMin: 20),
];

class TimerState {
  const TimerState({
    required this.status,
    required this.mode,
    required this.plannedMinutes,
    required this.elapsedSeconds,
    required this.accumulatedPausedSec,
    this.phase = TimerSessionPhase.focus,
    this.completedFocusCountInCycle = 0,
    this.nextSuggestedBreakMin,
    this.nextBreakIsLong = false,
    this.endingSoonTick = 0,
    this.sessionId,
    this.logicalDate,
    this.taskId,
    this.taskTitle,
    this.projectId,
    this.startedAtUtc,
    this.pausedAtUtc,
    this.recoveredElapsedMinutes = 0,
  });

  final TimerStatus status;
  final TimerMode mode;
  final int plannedMinutes;
  final int elapsedSeconds;
  final int accumulatedPausedSec;
  final TimerSessionPhase phase;
  final int completedFocusCountInCycle;
  final int? nextSuggestedBreakMin;
  final bool nextBreakIsLong;
  final int endingSoonTick;
  final String? sessionId;
  final String? logicalDate;
  final String? taskId;
  final String? taskTitle;
  final String? projectId;
  final DateTime? startedAtUtc;
  final DateTime? pausedAtUtc;
  final int recoveredElapsedMinutes;

  bool get hasActiveSession =>
      status == TimerStatus.running ||
      status == TimerStatus.paused ||
      status == TimerStatus.finished;

  int get plannedSeconds => plannedMinutes * 60;

  int get displaySeconds {
    if (mode == TimerMode.stopwatch) {
      return elapsedSeconds;
    }
    if (!hasActiveSession && status != TimerStatus.needsRecovery) {
      return plannedSeconds;
    }
    return PomodoroMath.remainingSeconds(
      plannedDurationSec: plannedSeconds,
      elapsedSec: elapsedSeconds,
    );
  }

  double get progress {
    if (mode == TimerMode.stopwatch || plannedSeconds <= 0) {
      return (elapsedSeconds % 3600) / 3600.0;
    }
    if (!hasActiveSession) return 0.0;
    return (elapsedSeconds / plannedSeconds).clamp(0.0, 1.0);
  }

  TimerState copyWith({
    TimerStatus? status,
    TimerMode? mode,
    int? plannedMinutes,
    int? elapsedSeconds,
    int? accumulatedPausedSec,
    TimerSessionPhase? phase,
    int? completedFocusCountInCycle,
    int? nextSuggestedBreakMin,
    bool clearNextSuggestedBreakMin = false,
    bool? nextBreakIsLong,
    int? endingSoonTick,
    String? sessionId,
    bool clearSessionId = false,
    String? logicalDate,
    bool clearLogicalDate = false,
    String? taskId,
    bool clearTaskId = false,
    String? taskTitle,
    bool clearTaskTitle = false,
    String? projectId,
    bool clearProjectId = false,
    DateTime? startedAtUtc,
    bool clearStartedAtUtc = false,
    DateTime? pausedAtUtc,
    bool clearPausedAtUtc = false,
    int? recoveredElapsedMinutes,
  }) {
    return TimerState(
      status: status ?? this.status,
      mode: mode ?? this.mode,
      plannedMinutes: plannedMinutes ?? this.plannedMinutes,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      accumulatedPausedSec: accumulatedPausedSec ?? this.accumulatedPausedSec,
      phase: phase ?? this.phase,
      completedFocusCountInCycle:
          completedFocusCountInCycle ?? this.completedFocusCountInCycle,
      nextSuggestedBreakMin: clearNextSuggestedBreakMin
          ? null
          : (nextSuggestedBreakMin ?? this.nextSuggestedBreakMin),
      nextBreakIsLong: nextBreakIsLong ?? this.nextBreakIsLong,
      endingSoonTick: endingSoonTick ?? this.endingSoonTick,
      sessionId: clearSessionId ? null : (sessionId ?? this.sessionId),
      logicalDate: clearLogicalDate ? null : (logicalDate ?? this.logicalDate),
      taskId: clearTaskId ? null : (taskId ?? this.taskId),
      taskTitle: clearTaskTitle ? null : (taskTitle ?? this.taskTitle),
      projectId: clearProjectId ? null : (projectId ?? this.projectId),
      startedAtUtc:
          clearStartedAtUtc ? null : (startedAtUtc ?? this.startedAtUtc),
      pausedAtUtc: clearPausedAtUtc ? null : (pausedAtUtc ?? this.pausedAtUtc),
      recoveredElapsedMinutes:
          recoveredElapsedMinutes ?? this.recoveredElapsedMinutes,
    );
  }

  static const initial = TimerState(
    status: TimerStatus.idle,
    mode: TimerMode.countdown,
    plannedMinutes: 25,
    elapsedSeconds: 0,
    accumulatedPausedSec: 0,
  );
}

class TimerController extends Notifier<TimerState> {
  static const int maxStopwatchRecoverySec = 4 * 3600;

  Timer? _ticker;
  DateTime Function() _nowProvider = UtcTime.now;
  bool _isCompleting = false;
  bool _userCustomizedDuration = false;
  bool _endingSoonFiredForSession = false;
  int _cachedFocusMin = 25;
  int _cachedEndingSoonAlertMin = 0;
  int _generation = 0;
  Completer<void> _readyCompleter = Completer<void>()..complete();

  /// Completes once initial settings load & crash-recovery check finish for
  /// the current user generation.
  Future<void> get ready => _readyCompleter.future;

  void overrideClockForTesting(DateTime Function() provider) {
    _nowProvider = provider;
  }

  @override
  TimerState build() {
    ref.watch(activeUserIdProvider);
    ref.onDispose(() {
      _generation++;
      _ticker?.cancel();
      if (!_readyCompleter.isCompleted) {
        _readyCompleter.complete();
      }
    });
    _generation++;
    final gen = _generation;
    _readyCompleter = Completer<void>();
    _isCompleting = false;
    _userCustomizedDuration = false;
    _endingSoonFiredForSession = false;
    unawaited(_initializeOnStartup(gen));
    return TimerState.initial;
  }

  Future<void> _initializeOnStartup(int gen) async {
    try {
      await _loadDefaultFocusMinutes(gen);
      if (!ref.mounted || gen != _generation) return;
      await _checkRecoveryOnStartup(gen);
    } finally {
      if (!_readyCompleter.isCompleted) {
        _readyCompleter.complete();
      }
    }
  }

  Future<void> _loadDefaultFocusMinutes([int? expectedGen]) async {
    final gen = expectedGen ?? _generation;
    try {
      final settings = await ref.read(todayRepositoryProvider).ensureSettings();
      if (!ref.mounted || gen != _generation) return;
      _cachedFocusMin = settings.pomodoroFocusMin.clamp(1, 180);
      _cachedEndingSoonAlertMin = settings.endingSoonAlertMin.clamp(0, 15);
      if (state.status == TimerStatus.idle && !_userCustomizedDuration) {
        state = state.copyWith(
          plannedMinutes: _cachedFocusMin,
        );
      }
    } catch (_) {
      // Ignore if DB disposed in fast tests.
    }
  }

  /// Syncs cached focus duration when user updates Pomodoro defaults in Settings.
  Future<void> refreshDefaultsFromSettings() => _loadDefaultFocusMinutes();

  Future<void> _checkRecoveryOnStartup(int gen) async {
    final repo = ref.read(pomodoroRepositoryProvider);
    final saved = await repo.loadActiveTimer();
    if (!ref.mounted || gen != _generation || saved == null) return;
    if (state.hasActiveSession) return;

    final nowUtc = _nowProvider().toUtc();
    final rawElapsed = PomodoroMath.elapsedSeconds(
      startedAtUtc: saved.startedAt,
      pausedAtUtc: saved.pausedAt,
      accumulatedPausedSec: saved.accumulatedPausedSec,
      nowUtc: nowUtc,
    );
    final mode = saved.mode == 'stopwatch'
        ? TimerMode.stopwatch
        : TimerMode.countdown;
    final recoveredPhase = TimerSessionPhase.values.firstWhere(
      (e) => e.name == saved.phase,
      orElse: () => TimerSessionPhase.focus,
    );
    final plannedMin = saved.plannedDurationSec > 0
        ? (saved.plannedDurationSec / 60).round().clamp(1, 180)
        : 25;
    final plannedSec = mode == TimerMode.countdown ? plannedMin * 60 : 0;

    // Clamp countdown to planned duration and cap stopwatch recovery at 4 hours.
    final clampedElapsed = (mode == TimerMode.countdown && plannedSec > 0)
        ? rawElapsed.clamp(0, plannedSec)
        : rawElapsed.clamp(0, maxStopwatchRecoverySec);

    String? taskTitle;
    if (saved.taskId != null) {
      final task =
          await ref.read(todayRepositoryProvider).getTaskById(saved.taskId!);
      if (!ref.mounted || gen != _generation) return;
      taskTitle = task?.title;
    }

    state = TimerState(
      status: TimerStatus.needsRecovery,
      mode: mode,
      plannedMinutes: plannedMin,
      elapsedSeconds: clampedElapsed,
      accumulatedPausedSec: saved.accumulatedPausedSec,
      phase: recoveredPhase,
      sessionId: saved.sessionId,
      logicalDate: saved.logicalDate,
      taskId: saved.taskId,
      taskTitle: taskTitle,
      projectId: saved.projectId,
      startedAtUtc: saved.startedAt.toUtc(),
      pausedAtUtc: saved.pausedAt?.toUtc(),
      recoveredElapsedMinutes: (clampedElapsed / 60).round().clamp(
            1,
            mode == TimerMode.countdown
                ? plannedMin
                : (maxStopwatchRecoverySec ~/ 60),
          ),
    );
  }

  void setMode(TimerMode mode) {
    if (state.hasActiveSession) return;
    state = state.copyWith(mode: mode);
  }

  void setPlannedMinutes(int minutes) {
    if (state.hasActiveSession) return;
    _userCustomizedDuration = true;
    state = state.copyWith(plannedMinutes: minutes.clamp(1, 180));
  }

  void selectTaskForIdle({
    String? taskId,
    String? taskTitle,
    String? projectId,
    int? customPomodoroMin,
  }) {
    if (state.hasActiveSession) return;
    if (customPomodoroMin != null) {
      _userCustomizedDuration = true;
    }
    state = state.copyWith(
      taskId: taskId,
      clearTaskId: taskId == null,
      taskTitle: taskTitle,
      clearTaskTitle: taskTitle == null,
      projectId: projectId,
      clearProjectId: projectId == null,
      plannedMinutes: customPomodoroMin?.clamp(1, 180) ?? state.plannedMinutes,
    );
  }

  /// Starts focus on a task if idle, or switches cleanly if a session is active.
  Future<void> startOrSwitchTask({
    required String? taskId,
    required String? taskTitle,
    required String? projectId,
    int? customPomodoroMin,
  }) async {
    if (state.status == TimerStatus.finished) {
      dismissFinished();
    }
    if (state.hasActiveSession) {
      if (state.taskId == taskId) return;
      await switchTask(
        newTaskId: taskId,
        newTaskTitle: taskTitle,
        newProjectId: projectId,
      );
      return;
    }
    await start(
      taskId: taskId,
      taskTitle: taskTitle,
      projectId: projectId,
      plannedMinutes: customPomodoroMin,
    );
  }

  Future<void> start({
    String? taskId,
    String? taskTitle,
    String? projectId,
    TimerMode? mode,
    int? plannedMinutes,
    TimerSessionPhase phase = TimerSessionPhase.focus,
  }) async {
    await _readyCompleter.future;
    final gen = _generation;
    if (!ref.mounted) return;
    final todayRepo = ref.read(todayRepositoryProvider);
    final pomRepo = ref.read(pomodoroRepositoryProvider);
    final settings = await todayRepo.ensureSettings();
    if (!ref.mounted || gen != _generation) return;
    _cachedFocusMin = settings.pomodoroFocusMin.clamp(1, 180);
    _cachedEndingSoonAlertMin = settings.endingSoonAlertMin.clamp(0, 15);
    _endingSoonFiredForSession = false;

    final nowUtc = _nowProvider().toUtc();
    final logicalDate = LogicalDate.computeLogicalDate(
      nowUtc.toLocal(),
      settings.dayCutoffHour,
    );

    final resolvedMode =
        phase == TimerSessionPhase.focus ? (mode ?? state.mode) : TimerMode.countdown;
    final defaultFocusMin = _userCustomizedDuration
        ? state.plannedMinutes
        : _cachedFocusMin;
    final resolvedMinutes =
        (plannedMinutes ?? defaultFocusMin).clamp(1, 240);
    final plannedSec =
        resolvedMode == TimerMode.countdown ? resolvedMinutes * 60 : 0;
    final resolvedTaskId = taskId ?? state.taskId;
    final resolvedTaskTitle = taskTitle ?? state.taskTitle;
    final resolvedProjectId = projectId ?? state.projectId;
    final sessionId = DeterministicUuid.v4();

    if (phase == TimerSessionPhase.focus && resolvedTaskId != null) {
      await todayRepo.promoteUnscheduledTaskToToday(
        taskId: resolvedTaskId,
        todayDate: logicalDate,
      );
      if (!ref.mounted || gen != _generation) return;
    }

    // Persist active_timer ONLY on start (no 1-second writes, zero Supabase calls).
    await pomRepo.upsertActiveTimer(
      sessionId: sessionId,
      logicalDate: logicalDate,
      taskId: resolvedTaskId,
      projectId: resolvedProjectId,
      mode: resolvedMode.name,
      phase: phase.name,
      plannedDurationSec: plannedSec,
      startedAtUtc: nowUtc,
      pausedAtUtc: null,
      accumulatedPausedSec: 0,
    );
    if (!ref.mounted || gen != _generation) return;

    state = TimerState(
      status: TimerStatus.running,
      mode: resolvedMode,
      plannedMinutes: resolvedMinutes,
      elapsedSeconds: 0,
      accumulatedPausedSec: 0,
      phase: phase,
      completedFocusCountInCycle: state.completedFocusCountInCycle,
      endingSoonTick: state.endingSoonTick,
      sessionId: sessionId,
      logicalDate: logicalDate,
      taskId: resolvedTaskId,
      taskTitle: resolvedTaskTitle,
      projectId: resolvedProjectId,
      startedAtUtc: nowUtc,
      pausedAtUtc: null,
    );

    _startTicker();
  }

  /// Starts a short or long break session, preserving the selected task/project
  /// for the next focus block.
  Future<void> startBreak({bool? isLong, int? minutes}) async {
    final settings = await ref.read(todayRepositoryProvider).ensureSettings();
    if (settings.disableBreaks) {
      dismissFinished();
      return;
    }
    final useLong = isLong ?? state.nextBreakIsLong;
    final breakMin = (minutes ??
            (useLong ? settings.longBreakMin : settings.shortBreakMin))
        .clamp(1, 120);
    await start(
      phase: useLong ? TimerSessionPhase.longBreak : TimerSessionPhase.shortBreak,
      mode: TimerMode.countdown,
      plannedMinutes: breakMin,
    );
  }

  /// Skips the current break (either suggested after focus or actively running)
  /// and prepares the next focus block.
  Future<void> skipBreak() async {
    _ticker?.cancel();
    unawaited(ref.read(whiteNoiseControllerProvider.notifier).stopPlayback());
    await ref.read(pomodoroRepositoryProvider).clearActiveTimer();
    final settings = await ref.read(todayRepositoryProvider).ensureSettings();
    _cachedFocusMin = settings.pomodoroFocusMin.clamp(1, 180);
    _userCustomizedDuration = false;
    state = TimerState.initial.copyWith(
      mode: TimerMode.countdown,
      phase: TimerSessionPhase.focus,
      plannedMinutes: _cachedFocusMin,
      completedFocusCountInCycle: state.completedFocusCountInCycle,
      taskId: state.taskId,
      taskTitle: state.taskTitle,
      projectId: state.projectId,
    );
  }

  /// Extends an active or just-finished countdown session by [extraMinutes] (e.g. +5m).
  Future<void> extendSession(int extraMinutes) async {
    if (extraMinutes <= 0) return;
    if (state.status == TimerStatus.finished) {
      await start(
        mode: TimerMode.countdown,
        plannedMinutes: extraMinutes.clamp(1, 240),
        phase: state.phase,
      );
      return;
    }
    if ((state.status != TimerStatus.running &&
            state.status != TimerStatus.paused) ||
        state.mode != TimerMode.countdown ||
        state.startedAtUtc == null) {
      return;
    }
    final nextMinutes = (state.plannedMinutes + extraMinutes).clamp(1, 240);
    _endingSoonFiredForSession = false;
    await ref.read(pomodoroRepositoryProvider).upsertActiveTimer(
          sessionId: state.sessionId!,
          logicalDate: state.logicalDate!,
          taskId: state.taskId,
          projectId: state.projectId,
          mode: state.mode.name,
          phase: state.phase.name,
          plannedDurationSec: nextMinutes * 60,
          startedAtUtc: state.startedAtUtc!,
          pausedAtUtc: state.pausedAtUtc,
          accumulatedPausedSec: state.accumulatedPausedSec,
        );
    state = state.copyWith(plannedMinutes: nextMinutes);
  }

  Future<void> pause() async {
    await _readyCompleter.future;
    final gen = _generation;
    if (!ref.mounted ||
        state.status != TimerStatus.running ||
        state.startedAtUtc == null) {
      return;
    }
    _ticker?.cancel();
    unawaited(ref.read(whiteNoiseControllerProvider.notifier).stopPlayback());
    final nowUtc = _nowProvider().toUtc();
    final elapsed = PomodoroMath.elapsedSeconds(
      startedAtUtc: state.startedAtUtc!,
      pausedAtUtc: null,
      accumulatedPausedSec: state.accumulatedPausedSec,
      nowUtc: nowUtc,
    );

    await ref.read(pomodoroRepositoryProvider).upsertActiveTimer(
          sessionId: state.sessionId!,
          logicalDate: state.logicalDate!,
          taskId: state.taskId,
          projectId: state.projectId,
          mode: state.mode.name,
          phase: state.phase.name,
          plannedDurationSec:
              state.mode == TimerMode.countdown ? state.plannedSeconds : 0,
          startedAtUtc: state.startedAtUtc!,
          pausedAtUtc: nowUtc,
          accumulatedPausedSec: state.accumulatedPausedSec,
        );
    if (!ref.mounted || gen != _generation) return;

    state = state.copyWith(
      status: TimerStatus.paused,
      pausedAtUtc: nowUtc,
      elapsedSeconds: elapsed,
    );
  }

  Future<void> resume() async {
    await _readyCompleter.future;
    final gen = _generation;
    if (!ref.mounted ||
        state.status != TimerStatus.paused ||
        state.startedAtUtc == null ||
        state.pausedAtUtc == null) {
      return;
    }
    final nowUtc = _nowProvider().toUtc();
    final pausedDelta = nowUtc.difference(state.pausedAtUtc!).inSeconds;
    final newAccumulated =
        state.accumulatedPausedSec + (pausedDelta > 0 ? pausedDelta : 0);

    await ref.read(pomodoroRepositoryProvider).upsertActiveTimer(
          sessionId: state.sessionId!,
          logicalDate: state.logicalDate!,
          taskId: state.taskId,
          projectId: state.projectId,
          mode: state.mode.name,
          phase: state.phase.name,
          plannedDurationSec:
              state.mode == TimerMode.countdown ? state.plannedSeconds : 0,
          startedAtUtc: state.startedAtUtc!,
          pausedAtUtc: null,
          accumulatedPausedSec: newAccumulated,
        );
    if (!ref.mounted || gen != _generation) return;

    state = state.copyWith(
      status: TimerStatus.running,
      clearPausedAtUtc: true,
      accumulatedPausedSec: newAccumulated,
    );

    _startTicker();
  }

  /// Pauses the 1-second UI ticker when the app moves to the background so
  /// battery is never drained by hidden ticks. UTC timestamps remain intact.
  void pauseTickerOnBackground() {
    _ticker?.cancel();
    _ticker = null;
  }

  /// Recalculates elapsed time from UTC timestamps (e.g. after screen off / sleep)
  /// and restarts the foreground ticker if the session is still running.
  void syncClockOnResume() {
    if (state.status != TimerStatus.running || state.startedAtUtc == null) {
      return;
    }
    final nowUtc = _nowProvider().toUtc();
    final elapsed = PomodoroMath.elapsedSeconds(
      startedAtUtc: state.startedAtUtc!,
      pausedAtUtc: state.pausedAtUtc,
      accumulatedPausedSec: state.accumulatedPausedSec,
      nowUtc: nowUtc,
    );
    if (state.mode == TimerMode.countdown && elapsed >= state.plannedSeconds) {
      unawaited(_onCountdownCompleted(nowUtc));
    } else {
      var nextEndingSoonTick = state.endingSoonTick;
      if (state.mode == TimerMode.countdown &&
          _cachedEndingSoonAlertMin > 0 &&
          !_endingSoonFiredForSession &&
          state.plannedMinutes > _cachedEndingSoonAlertMin) {
        final remaining = PomodoroMath.remainingSeconds(
          plannedDurationSec: state.plannedSeconds,
          elapsedSec: elapsed,
        );
        if (remaining > 0 && remaining <= _cachedEndingSoonAlertMin * 60) {
          _endingSoonFiredForSession = true;
          nextEndingSoonTick++;
        }
      }
      state = state.copyWith(
        elapsedSeconds: elapsed,
        endingSoonTick: nextEndingSoonTick,
      );
      _startTicker();
    }
  }

  /// Switches the active task mid-session by splitting into two consecutive
  /// sessions: saves the elapsed segment on the previous task, then starts a
  /// fresh consecutive session on the new task.
  Future<void> switchTask({
    required String? newTaskId,
    required String? newTaskTitle,
    required String? newProjectId,
  }) async {
    if (!state.hasActiveSession || state.startedAtUtc == null) {
      selectTaskForIdle(
        taskId: newTaskId,
        taskTitle: newTaskTitle,
        projectId: newProjectId,
      );
      return;
    }

    _ticker?.cancel();
    final nowUtc = _nowProvider().toUtc();
    final pomRepo = ref.read(pomodoroRepositoryProvider);
    final elapsed = PomodoroMath.elapsedSeconds(
      startedAtUtc: state.startedAtUtc!,
      pausedAtUtc: state.pausedAtUtc,
      accumulatedPausedSec: state.accumulatedPausedSec,
      nowUtc: nowUtc,
    );

    // Save first segment if at least 1 second elapsed.
    final sessionKind =
        state.phase == TimerSessionPhase.focus ? 'focus' : 'break';
    if (elapsed > 0) {
      await pomRepo.saveFocusSession(
        sessionId: state.sessionId,
        logicalDate: state.logicalDate!,
        startedAtUtc: state.startedAtUtc!,
        endedAtUtc: nowUtc,
        mode: state.mode.name,
        plannedDurationSec:
            state.mode == TimerMode.countdown ? state.plannedSeconds : 0,
        actualDurationSec: elapsed,
        completed: false,
        wasInterrupted: true,
        isManual: false,
        kind: sessionKind,
        taskId: state.taskId,
        projectId: state.projectId,
      );
    }

    // Start second consecutive segment with remaining planned time (or full if <60s).
    final remainingMin = state.mode == TimerMode.countdown
        ? ((state.plannedSeconds - elapsed) / 60).ceil().clamp(1, 180)
        : state.plannedMinutes;

    await start(
      taskId: newTaskId,
      taskTitle: newTaskTitle,
      projectId: newProjectId,
      mode: state.mode,
      plannedMinutes: remainingMin,
      phase: state.phase,
    );
  }

  /// Completes a stopwatch session or finishes an interrupted countdown early.
  Future<void> finishAndSave({required bool wasInterrupted}) async {
    if (!state.hasActiveSession || state.startedAtUtc == null) return;
    _ticker?.cancel();
    unawaited(ref.read(whiteNoiseControllerProvider.notifier).stopPlayback());

    final nowUtc = _nowProvider().toUtc();
    final pomRepo = ref.read(pomodoroRepositoryProvider);
    final elapsed = PomodoroMath.elapsedSeconds(
      startedAtUtc: state.startedAtUtc!,
      pausedAtUtc: state.pausedAtUtc,
      accumulatedPausedSec: state.accumulatedPausedSec,
      nowUtc: nowUtc,
    );

    final effectiveSec = state.mode == TimerMode.countdown && !wasInterrupted
        ? state.plannedSeconds
        : elapsed;

    await pomRepo.saveFocusSession(
      sessionId: state.sessionId,
      logicalDate: state.logicalDate!,
      startedAtUtc: state.startedAtUtc!,
      endedAtUtc: nowUtc,
      mode: state.mode.name,
      plannedDurationSec:
          state.mode == TimerMode.countdown ? state.plannedSeconds : 0,
      actualDurationSec: effectiveSec,
      completed: state.mode == TimerMode.countdown && !wasInterrupted,
      wasInterrupted: wasInterrupted,
      isManual: false,
      kind: state.phase == TimerSessionPhase.focus ? 'focus' : 'break',
      taskId: state.taskId,
      projectId: state.projectId,
    );

    await pomRepo.clearActiveTimer();
    state = TimerState.initial.copyWith(
      mode: state.mode,
      plannedMinutes: state.phase == TimerSessionPhase.focus
          ? state.plannedMinutes
          : _cachedFocusMin,
      completedFocusCountInCycle: state.completedFocusCountInCycle,
      taskId: state.taskId,
      taskTitle: state.taskTitle,
      projectId: state.projectId,
    );
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
  }

  Future<void> discardActiveSession() async {
    _ticker?.cancel();
    unawaited(ref.read(whiteNoiseControllerProvider.notifier).stopPlayback());
    await ref.read(pomodoroRepositoryProvider).clearActiveTimer();
    state = TimerState.initial.copyWith(
      mode: state.mode,
      plannedMinutes: state.phase == TimerSessionPhase.focus
          ? state.plannedMinutes
          : _cachedFocusMin,
      completedFocusCountInCycle: state.completedFocusCountInCycle,
      taskId: state.taskId,
      taskTitle: state.taskTitle,
      projectId: state.projectId,
    );
  }

  void dismissFinished() {
    if (state.status != TimerStatus.finished) return;
    state = TimerState.initial.copyWith(
      mode: state.mode,
      plannedMinutes: state.phase == TimerSessionPhase.focus
          ? state.plannedMinutes
          : _cachedFocusMin,
      completedFocusCountInCycle: state.completedFocusCountInCycle,
      taskId: state.taskId,
      taskTitle: state.taskTitle,
      projectId: state.projectId,
    );
  }

  /// Saves a crash-recovered session from `active_timer`.
  /// In countdown mode, clamps actual duration to `plannedSeconds`.
  /// In stopwatch mode, caps duration at 4 hours and marks `was_interrupted = true`.
  Future<void> saveRecoveredSession({int? overrideMinutes}) async {
    if (state.status != TimerStatus.needsRecovery ||
        state.startedAtUtc == null) {
      return;
    }
    final nowUtc = _nowProvider().toUtc();
    final pomRepo = ref.read(pomodoroRepositoryProvider);
    var actualSec = overrideMinutes != null
        ? overrideMinutes.clamp(1, maxStopwatchRecoverySec ~/ 60) * 60
        : (state.elapsedSeconds > 0 ? state.elapsedSeconds : 60);

    if (state.mode == TimerMode.countdown && state.plannedSeconds > 0) {
      actualSec = actualSec.clamp(0, state.plannedSeconds);
    } else if (state.mode == TimerMode.stopwatch) {
      actualSec = actualSec.clamp(0, maxStopwatchRecoverySec);
    }

    final rawEndedAt = state.startedAtUtc!.add(
      Duration(seconds: actualSec + state.accumulatedPausedSec),
    );
    final endCap = state.pausedAtUtc ?? nowUtc;
    final endedAt = rawEndedAt.isAfter(endCap) ? endCap : rawEndedAt;
    final isFullCountdown = state.mode == TimerMode.countdown &&
        state.plannedSeconds > 0 &&
        actualSec >= state.plannedSeconds;
    final sessionKind =
        state.phase == TimerSessionPhase.focus ? 'focus' : 'break';

    await pomRepo.saveFocusSession(
      sessionId: state.sessionId,
      logicalDate: state.logicalDate!,
      startedAtUtc: state.startedAtUtc!,
      endedAtUtc: endedAt,
      mode: state.mode.name,
      plannedDurationSec:
          state.mode == TimerMode.countdown ? state.plannedSeconds : 0,
      actualDurationSec: actualSec,
      completed: isFullCountdown,
      wasInterrupted: state.mode == TimerMode.stopwatch || !isFullCountdown,
      isManual: false,
      kind: sessionKind,
      taskId: state.taskId,
      projectId: state.projectId,
    );
    await pomRepo.clearActiveTimer();
    state = TimerState.initial.copyWith(
      mode: state.mode,
      plannedMinutes: state.plannedMinutes,
    );
    ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      syncClockOnResume();
    });
  }

  Future<void> _onCountdownCompleted(DateTime nowUtc) async {
    if (_isCompleting ||
        state.status != TimerStatus.running ||
        state.startedAtUtc == null) {
      return;
    }
    _isCompleting = true;
    _ticker?.cancel();
    try {
      final pomRepo = ref.read(pomodoroRepositoryProvider);
      final settings = await ref.read(todayRepositoryProvider).ensureSettings();
      _cachedFocusMin = settings.pomodoroFocusMin.clamp(1, 180);
      _cachedEndingSoonAlertMin = settings.endingSoonAlertMin.clamp(0, 15);
      final completedPhase = state.phase;
      final isFocusPhase = completedPhase == TimerSessionPhase.focus;

      await pomRepo.saveFocusSession(
        sessionId: state.sessionId,
        logicalDate: state.logicalDate!,
        startedAtUtc: state.startedAtUtc!,
        endedAtUtc: nowUtc,
        mode: TimerMode.countdown.name,
        plannedDurationSec: state.plannedSeconds,
        actualDurationSec: state.plannedSeconds,
        completed: true,
        wasInterrupted: false,
        isManual: false,
        kind: isFocusPhase ? 'focus' : 'break',
        taskId: state.taskId,
        projectId: state.projectId,
      );
      await pomRepo.clearActiveTimer();
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();

      if (isFocusPhase) {
        final nextCycleCount = state.completedFocusCountInCycle + 1;
        final interval = settings.longBreakInterval.clamp(1, 12);
        final nextIsLong = nextCycleCount % interval == 0;
        final nextBreakMin =
            (nextIsLong ? settings.longBreakMin : settings.shortBreakMin)
                .clamp(1, 120);

        if (!settings.disableBreaks && settings.autoStartBreak) {
          state = state.copyWith(
            status: TimerStatus.finished,
            elapsedSeconds: state.plannedSeconds,
            completedFocusCountInCycle: nextCycleCount,
            clearPausedAtUtc: true,
          );
          _isCompleting = false;
          await startBreak(isLong: nextIsLong, minutes: nextBreakMin);
          return;
        }

        unawaited(ref.read(whiteNoiseControllerProvider.notifier).stopPlayback());
        state = state.copyWith(
          status: TimerStatus.finished,
          elapsedSeconds: state.plannedSeconds,
          completedFocusCountInCycle: nextCycleCount,
          nextSuggestedBreakMin: settings.disableBreaks ? null : nextBreakMin,
          clearNextSuggestedBreakMin: settings.disableBreaks,
          nextBreakIsLong: !settings.disableBreaks && nextIsLong,
          clearPausedAtUtc: true,
        );
      } else {
        // Break completed -> auto-start next focus if enabled, else finished.
        if (settings.autoStartPomodoro) {
          state = state.copyWith(
            status: TimerStatus.finished,
            elapsedSeconds: state.plannedSeconds,
            clearPausedAtUtc: true,
          );
          _isCompleting = false;
          await start(
            mode: TimerMode.countdown,
            plannedMinutes: _cachedFocusMin,
            phase: TimerSessionPhase.focus,
          );
          return;
        }
        unawaited(ref.read(whiteNoiseControllerProvider.notifier).stopPlayback());
        state = state.copyWith(
          status: TimerStatus.finished,
          elapsedSeconds: state.plannedSeconds,
          clearNextSuggestedBreakMin: true,
          clearPausedAtUtc: true,
        );
      }
    } finally {
      _isCompleting = false;
    }
  }
}

final timerControllerProvider =
    NotifierProvider<TimerController, TimerState>(TimerController.new);

`

---

## lib/features/today/today_providers.dart
- **Path:** lib/features/today/today_providers.dart

`dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/database.dart';
import '../../data/repositories/today_repository.dart';

final userSettingsStreamProvider = StreamProvider<UserSetting>((ref) {
  return ref.watch(todayRepositoryProvider).watchSettings();
});

final logicalTodayProvider = FutureProvider<String>((ref) async {
  return ref.watch(todayRepositoryProvider).computeLogicalToday();
});

final dayTasksStreamProvider =
    StreamProvider.family<List<TaskWithSubtasks>, String>((ref, date) {
  return ref.watch(todayRepositoryProvider).watchDayTasks(date);
});

final overdueTasksStreamProvider =
    StreamProvider.family<List<TaskWithSubtasks>, String>((ref, todayDate) {
  return ref.watch(todayRepositoryProvider).watchOverdueTasks(todayDate);
});

final overdueCountStreamProvider =
    StreamProvider.family<int, String>((ref, todayDate) {
  return ref.watch(todayRepositoryProvider).watchOverdueCount(todayDate);
});

final hubCountsStreamProvider = StreamProvider.family<
    ({int today, int upcoming, int inbox, int completed}), String>(
  (ref, todayDate) {
    return ref.watch(todayRepositoryProvider).watchHubCounts(todayDate);
  },
);

final upcomingTasksStreamProvider =
    StreamProvider.family<List<TaskWithSubtasks>, String>((ref, todayDate) {
  return ref.watch(todayRepositoryProvider).watchUpcomingTasks(todayDate);
});

final completedTasksStreamProvider =
    StreamProvider<List<TaskWithSubtasks>>((ref) {
  return ref.watch(todayRepositoryProvider).watchCompletedTasks();
});

final projectTasksStreamProvider =
    StreamProvider.family<List<TaskWithSubtasks>, String>((ref, projectId) {
  return ref.watch(todayRepositoryProvider).watchProjectTasks(projectId);
});

final dailyLogStreamProvider =
    StreamProvider.family<DailyLog?, String>((ref, date) {
  return ref.watch(todayRepositoryProvider).watchDailyLog(date);
});

final dayTimeWasteStreamProvider =
    StreamProvider.family<List<TimeWasteEntry>, String>((ref, date) {
  return ref.watch(todayRepositoryProvider).watchDayTimeWaste(date);
});

final currentStreakStreamProvider =
    StreamProvider.family<int, String>((ref, todayDate) {
  return ref.watch(todayRepositoryProvider).watchCurrentStreak(todayDate);
});

final recurringTemplatesStreamProvider =
    StreamProvider<List<RecurringTemplateWithSubtasks>>((ref) {
  return ref.watch(todayRepositoryProvider).watchRecurringTemplates();
});

final bucketTasksStreamProvider = StreamProvider.family<
    List<TaskWithSubtasks>, ({String bucket, String? plannedWeekStart})>(
  (ref, arg) {
    return ref.watch(todayRepositoryProvider).watchBucketTasks(
          arg.bucket,
          plannedWeekStart: arg.plannedWeekStart,
        );
  },
);

final previousWeekLeftoversStreamProvider =
    StreamProvider.family<List<TaskWithSubtasks>, String>(
  (ref, currentWeekStart) {
    return ref
        .watch(todayRepositoryProvider)
        .watchPreviousWeekLeftovers(currentWeekStart);
  },
);

final weekScheduledTasksStreamProvider = StreamProvider.family<
    Map<String, List<TaskWithSubtasks>>, ({String startDate, String endDate})>(
  (ref, arg) {
    return ref
        .watch(todayRepositoryProvider)
        .watchWeekScheduledTasks(arg.startDate, arg.endDate);
  },
);

final weeklyReviewStreamProvider =
    StreamProvider.family<WeeklyReview?, String>((ref, weekStartDate) {
  return ref.watch(todayRepositoryProvider).watchWeeklyReview(weekStartDate);
});

class TodayQuickAddTickNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void requestFocus() => state = state + 1;
}

final todayQuickAddTickProvider =
    NotifierProvider<TodayQuickAddTickNotifier, int>(
  TodayQuickAddTickNotifier.new,
);

`

---

## lib/features/today/today_screen.dart
- **Path:** lib/features/today/today_screen.dart

`dart
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/theme/project_visuals.dart';
import '../../core/utils/logical_date.dart';
import '../../core/utils/pomodoro_math.dart';
import '../../data/local/database.dart';
import '../../data/repositories/calendar_events_repository.dart';
import '../../data/repositories/pomodoro_repository.dart';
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
import 'today_providers.dart';
import 'widgets/evening_closure_wizard.dart';
import 'widgets/numbered_notes_card.dart';
import 'widgets/today_header_card.dart';
import 'widgets/today_sheets.dart';
import 'widgets/weekly_review_sheet.dart';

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
        if (_initializedDate != todayDate) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _ensureInitialized(todayDate);
          });
        }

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
        final eventsAsync = ref.watch(calendarEventsForDateProvider(todayDate));
        final projectsAsync = ref.watch(projectsWithStatsStreamProvider(false));
        final settings = ref.watch(userSettingsStreamProvider).value;

        ref.listen<int>(todayQuickAddTickProvider, (prev, next) {
          if (mounted) {
            _inlineAddFocus.requestFocus();
          }
        });

        final tasks = tasksAsync.value ?? const <TaskWithSubtasks>[];
        final todayEvents = eventsAsync.value ?? const <CalendarEvent>[];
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
        final weekStartDay = settings?.weekStartDay ?? 6;
        final weeklyReviewDay = settings?.weeklyReviewDay ?? 5;
        final currentWeekStart = LogicalDate.weekStartFor(
          todayDate,
          weekStartDay: weekStartDay,
        );
        final weeklyReviewAsync =
            ref.watch(weeklyReviewStreamProvider(currentWeekStart));
        final showWeeklyReviewBanner =
            LogicalDate.isoWeekday(todayDate) == weeklyReviewDay &&
                weeklyReviewAsync.hasValue &&
                weeklyReviewAsync.value == null;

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
              todayEvents: todayEvents,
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
              showWeeklyReviewBanner: showWeeklyReviewBanner,
              onOpenWeeklyReview: () => showWeeklyReviewSheet(
                context,
                todayDate: todayDate,
                weekStartDate: currentWeekStart,
              ),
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
              onToggleTopPriority: (taskId, nextTop) =>
                  _handleToggleTopPriority(taskId, nextTop),
              onQuickMove: (task) => _handleQuickMove(task, todayDate),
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
              onOpenEvents: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EventsScreen(logicalTodayDate: todayDate),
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
    if (parentTaskId != null) {
      final title = await showAddTaskDialog(
        context,
        isSubtask: true,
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
      return;
    }

    final weekStartDay =
        ref.read(userSettingsStreamProvider).value?.weekStartDay ?? 6;
    await showUnifiedQuickAddSheet(
      context,
      ref,
      todayDate: todayDate,
      weekStartDay: weekStartDay,
      initialKind: QuickAddKind.task,
      initialDestination: QuickAddDestination.today,
    );
  }

  Future<void> _handleToggleTopPriority(
    String taskId,
    bool nextTopPriority,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      final updated = await ref.read(todayRepositoryProvider).setTaskTopPriority(
            taskId: taskId,
            isTopPriority: nextTopPriority,
          );
      if (nextTopPriority && !updated && mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(content: Text(l10n.todayTopPriorityMaxSnackbar)),
          );
        return;
      }
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    } on FrozenDayException {
      _showFrozenError();
    }
  }

  Future<void> _handleQuickMove(TaskItem task, String todayDate) async {
    final weekStartDay =
        ref.read(userSettingsStreamProvider).value?.weekStartDay ?? 6;
    await showQuickMoveSheet(
      context,
      ref,
      task: task,
      todayDate: todayDate,
      weekStartDay: weekStartDay,
    );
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
    await showEveningClosureWizard(
      context,
      todayDate: todayDate,
      log: log,
    );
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
    required this.todayEvents,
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
    required this.showWeeklyReviewBanner,
    required this.onOpenWeeklyReview,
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
    required this.onToggleTopPriority,
    required this.onQuickMove,
    required this.onOpenTimeWaste,
    required this.onToggleOffDay,
    required this.onSaveNotes,
    required this.onOpenQuickCapture,
    required this.onCloseDay,
    required this.onOpenRecurring,
    required this.onOpenEvents,
  });

  final String todayDate;
  final List<TaskWithSubtasks> tasks;
  final List<CalendarEvent> todayEvents;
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
  final bool showWeeklyReviewBanner;
  final VoidCallback onOpenWeeklyReview;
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
  final void Function(String taskId, bool nextTopPriority) onToggleTopPriority;
  final void Function(TaskItem task) onQuickMove;
  final VoidCallback onOpenTimeWaste;
  final VoidCallback onToggleOffDay;
  final Future<void> Function(String text) onSaveNotes;
  final VoidCallback onOpenQuickCapture;
  final VoidCallback onCloseDay;
  final VoidCallback onOpenRecurring;
  final VoidCallback onOpenEvents;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    final incompleteTasks = [
      for (final t in tasks) if (!t.effectiveCompleted) t,
    ];
    final topPriorityTasks = [
      for (final t in incompleteTasks) if (t.task.isTopPriority) t,
    ];
    final regularIncompleteTasks = [
      for (final t in incompleteTasks) if (!t.task.isTopPriority) t,
    ];
    final completedTasks = [
      for (final t in tasks) if (t.effectiveCompleted) t,
    ];
    final totalEstMin = incompleteTasks.fold<int>(
      0,
      (sum, t) => sum + t.effectiveEstimatedMinutes,
    );
    final hasEvaluatedScores = log?.productivityScore != null ||
        log?.antiWasteScore != null ||
        (log?.highlight != null && log!.highlight!.isNotEmpty);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;

        Widget buildTaskCard(TaskWithSubtasks item) {
          final card = _TaskItemCard(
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
            onToggleTopPriority: onToggleTopPriority,
            onQuickMove: onQuickMove,
          );
          if (item.effectiveCompleted) return card;
          return Dismissible(
            key: ValueKey('today-swipe-${item.task.id}'),
            direction: DismissDirection.horizontal,
            confirmDismiss: (_) async {
              onQuickMove(item.task);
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
            secondaryBackground: Container(
              alignment: AlignmentDirectional.centerEnd,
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
            child: card,
          );
        }

        Widget buildTopPrioritiesHeader() => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: tokens.warningAmberColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.todayTopPrioritiesTitle,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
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
                      (o.task.date ?? '')
                          .compareTo(LogicalDate.addDays(todayDate, -7)) <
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
                                overdue.task.date ?? '',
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
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ActionChip(
                  avatar: Icon(
                    Icons.hourglass_bottom_rounded,
                    color: tokens.warningAmberColor,
                    size: 18,
                  ),
                  label: Text(l10n.todayWastedTimeButton),
                  onPressed: onOpenTimeWaste,
                ),
                ActionChip(
                  avatar: Icon(
                    Icons.edit_note_rounded,
                    color: theme.colorScheme.primary,
                    size: 18,
                  ),
                  label: Text(l10n.todayQuickCaptureTitle),
                  onPressed: onOpenQuickCapture,
                ),
                if (showWeeklyReviewBanner)
                  ActionChip(
                    avatar: Icon(
                      Icons.auto_graph_rounded,
                      color: theme.colorScheme.primary,
                      size: 18,
                    ),
                    label: Text(l10n.weeklyReviewBannerTitle),
                    onPressed: onOpenWeeklyReview,
                  ),
              ],
            ),
          ],
        );

        final tasksCard = RepaintBoundary(
          child: Card(
          child: Padding(
            padding: EdgeInsets.all(tokens.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                tasksHeaderWidget,
                if (topPriorityTasks.isNotEmpty) ...[
                  buildTopPrioritiesHeader(),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: topPriorityTasks.length,
                    separatorBuilder: (_, _) =>
                        SizedBox(height: tokens.itemSpacing * 0.75),
                    itemBuilder: (_, i) => buildTaskCard(topPriorityTasks[i]),
                  ),
                  if (regularIncompleteTasks.isNotEmpty) ...[
                    SizedBox(height: tokens.itemSpacing),
                    const Divider(height: 1),
                    SizedBox(height: tokens.itemSpacing),
                  ],
                ],
                if (regularIncompleteTasks.isNotEmpty)
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: regularIncompleteTasks.length,
                    separatorBuilder: (_, _) =>
                        SizedBox(height: tokens.itemSpacing * 0.75),
                    itemBuilder: (_, i) =>
                        buildTaskCard(regularIncompleteTasks[i]),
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
        ),
        );

        final rightColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasEvaluatedScores) ...[
              RepaintBoundary(child: _DailyScoresSummaryCard(log: log)),
              SizedBox(height: tokens.itemSpacing),
            ],
            RepaintBoundary(
              child: NumberedNotesCard(
                logicalDate: todayDate,
                notesText: log?.notesText ?? '',
                extractedTags: log?.extractedTags ?? const [],
                onSaveNotes: onSaveNotes,
                onOpenQuickCapture: onOpenQuickCapture,
              ),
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
            RepaintBoundary(
              child: TodayHeaderCard(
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
            ),
            if (todayEvents.isNotEmpty) ...[
              SizedBox(height: tokens.itemSpacing),
              RepaintBoundary(
                child: _TodayEventsBar(
                  events: todayEvents,
                  onManageTap: onOpenEvents,
                ),
              ),
            ],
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
                        if (topPriorityTasks.isNotEmpty) ...[
                          SliverToBoxAdapter(
                            child: wrapCentered(buildTopPrioritiesHeader()),
                          ),
                          SliverList.builder(
                            itemCount: topPriorityTasks.length,
                            itemBuilder: (_, i) => wrapCentered(
                              Padding(
                                padding: EdgeInsets.only(
                                  bottom: tokens.itemSpacing * 0.75,
                                ),
                                child: buildTaskCard(topPriorityTasks[i]),
                              ),
                            ),
                          ),
                          if (regularIncompleteTasks.isNotEmpty)
                            SliverToBoxAdapter(
                              child: wrapCentered(
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: tokens.itemSpacing * 0.75,
                                  ),
                                  child: const Divider(height: 1),
                                ),
                              ),
                            ),
                        ],
                        if (regularIncompleteTasks.isNotEmpty)
                          SliverList.builder(
                            itemCount: regularIncompleteTasks.length,
                            itemBuilder: (_, i) => wrapCentered(
                              Padding(
                                padding: EdgeInsets.only(
                                  bottom: tokens.itemSpacing * 0.75,
                                ),
                                child:
                                    buildTaskCard(regularIncompleteTasks[i]),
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
    required this.onToggleTopPriority,
    required this.onQuickMove,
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
  final void Function(String taskId, bool nextTopPriority) onToggleTopPriority;
  final void Function(TaskItem task) onQuickMove;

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
              if (!completed)
                IconButton(
                  tooltip: task.isTopPriority
                      ? l10n.todayTopPriorityUnpinTooltip
                      : l10n.todayTopPriorityPinTooltip,
                  constraints:
                      const BoxConstraints(minWidth: 44, minHeight: 44),
                  icon: Icon(
                    task.isTopPriority
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: task.isTopPriority
                        ? tokens.warningAmberColor
                        : theme.colorScheme.onSurfaceVariant,
                    size: 22,
                  ),
                  onPressed: isFrozen
                      ? null
                      : () => onToggleTopPriority(task.id, !task.isTopPriority),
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
                  if (v == 'move') onQuickMove(task);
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
                      value: 'move',
                      child: Text(l10n.quickMoveTooltip),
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


class _TodayEventsBar extends StatelessWidget {
  const _TodayEventsBar({
    required this.events,
    required this.onManageTap,
  });

  final List<CalendarEvent> events;
  final VoidCallback onManageTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.cardPadding * 0.85),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.event_note_rounded,
                  size: 18,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.todayEventsBarTitle(events.length),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onManageTap,
                  child: Text(l10n.eventsScreenTitle),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: events.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final ev = events[index];
                  return InkWell(
                    onTap: onManageTap,
                    borderRadius: BorderRadius.circular(tokens.chipRadius),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondary
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(tokens.chipRadius),
                        border: Border.all(
                          color: theme.colorScheme.secondary
                              .withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              '${ev.startTime}–${ev.endTime}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 160),
                            child: Text(
                              ev.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

`

---

