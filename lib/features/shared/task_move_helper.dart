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
