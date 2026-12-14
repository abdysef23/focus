import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../data/repositories/today_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import '../shared/keyboard_spacer.dart';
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
            DelayedFocusField(
              delay: const Duration(milliseconds: 220),
              builder: (_, focusNode) => TextField(
                controller: _titleController,
                focusNode: focusNode,
                autofocus: false,
                decoration: InputDecoration(
                  hintText: l10n.recurringTitleHint,
                ),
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
