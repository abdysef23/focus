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
                                  value: projects
                                          .any((p) => p.id == _quickProjectId)
                                      ? _quickProjectId
                                      : null,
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
