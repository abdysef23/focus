import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/design_directions.dart';
import '../../../core/utils/logical_date.dart';
import '../../../data/local/database.dart';
import '../../../data/repositories/analytics_repository.dart';
import '../../../data/repositories/today_repository.dart';
import '../../../data/sync/sync_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../shared/keyboard_spacer.dart';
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

  Future<void> _runLeftoverAction(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      await action();
      ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
    } on FrozenDayException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l10n.todayFrozenErrorSnackbar)));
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

    return Padding(
      padding: EdgeInsets.all(tokens.pagePadding),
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
                            onPressed: () => _runLeftoverAction(
                              context,
                              () => ref
                                  .read(todayRepositoryProvider)
                                  .moveTaskBucket(
                                    taskId: item.task.id,
                                    targetBucket: 'scheduled',
                                    targetDate: widget.todayDate,
                                  ),
                            ),
                          ),
                          ActionChip(
                            label: Text(l10n.quickAddDestThisWeek),
                            onPressed: () => _runLeftoverAction(
                              context,
                              () => ref
                                  .read(todayRepositoryProvider)
                                  .moveTaskBucket(
                                    taskId: item.task.id,
                                    targetBucket: 'this_week',
                                    targetPlannedWeekStart:
                                        widget.weekStartDate,
                                  ),
                            ),
                          ),
                          ActionChip(
                            label: Text(l10n.quickAddDestSomeday),
                            onPressed: () => _runLeftoverAction(
                              context,
                              () => ref
                                  .read(todayRepositoryProvider)
                                  .moveTaskBucket(
                                    taskId: item.task.id,
                                    targetBucket: 'someday',
                                  ),
                            ),
                          ),
                          ActionChip(
                            label: Text(l10n.closureActionDelete),
                            onPressed: () => _runLeftoverAction(
                              context,
                              () => ref
                                  .read(todayRepositoryProvider)
                                  .softDeleteTask(item.task.id),
                            ),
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
            const KeyboardInsetSpacer(),
          ],
        ),
      ),
    );
  }
}
