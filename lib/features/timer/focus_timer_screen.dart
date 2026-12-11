import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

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

    // Watch only non-ticking fields so 1-second ticks do not rebuild the whole screen.
    final timerMeta = ref.watch(
      timerControllerProvider.select((s) => (
            status: s.status,
            mode: s.mode,
            taskId: s.taskId,
            taskTitle: s.taskTitle,
            projectId: s.projectId,
            plannedMinutes: s.plannedMinutes,
            hasActiveSession: s.hasActiveSession,
          )),
    );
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
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 28,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          Expanded(
                            child: Text(
                              l10n.timerScreenTitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          PopupMenuButton<String>(
                            icon: const Icon(Icons.more_horiz_rounded),
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onSelected: (value) async {
                              if (value == 'manual') {
                                await _openManualSessionDialog(context);
                              } else if (value == 'clear_task') {
                                controller.selectTaskForIdle();
                              }
                            },
                            itemBuilder: (_) => [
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
                          color: tokens.subtleSurface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: tokens.borderColor),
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
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.unfold_more_rounded, size: 18),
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
                              child: _TickingTimerRing(ringSize: ringSize),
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
                                      color: tokens.successColor,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 8,
                                    alignment: WrapAlignment.center,
                                    children: [
                                      FilledButton.icon(
                                        onPressed: () {
                                          controller.dismissFinished();
                                          controller.start();
                                        },
                                        icon: const Icon(Icons.replay_rounded),
                                        label: Text(l10n.timerStartAnother),
                                      ),
                                      OutlinedButton(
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
                                  OutlinedButton.icon(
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
                                    child: Text(l10n.timerDiscard),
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
                                onTap: timerMeta.hasActiveSession ||
                                        timerMeta.mode == TimerMode.stopwatch
                                    ? null
                                    : () => _openCustomDurationSheet(context),
                              ),
                              _BottomToolButton(
                                icon: Icons.swap_horiz_rounded,
                                label: l10n.timerSwitchTaskTitle,
                                onTap: () => _openTaskPicker(context),
                              ),
                              _BottomToolButton(
                                icon: Icons.edit_calendar_outlined,
                                label: l10n.timerManualSessionButton,
                                onTap: () => _openManualSessionDialog(context),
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

    if (widget.embedded) return content;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: content,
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
            padding: EdgeInsets.fromLTRB(
              tokens.pagePadding,
              tokens.pagePadding,
              tokens.pagePadding,
              MediaQuery.viewInsetsOf(ctx).bottom + tokens.pagePadding,
            ),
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
}

/// Isolated ticking ring + clock so 1-second timer ticks only repaint this
/// widget rather than rebuilding the whole [FocusTimerScreen].
class _TickingTimerRing extends ConsumerWidget {
  const _TickingTimerRing({required this.ringSize});

  final double ringSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final tick = ref.watch(
      timerControllerProvider.select((s) => (
            progress: s.progress,
            displaySeconds: s.displaySeconds,
            mode: s.mode,
            status: s.status,
          )),
    );
    final clockText = PomodoroMath.formatDurationClock(tick.displaySeconds);

    return SizedBox(
      width: ringSize,
      height: ringSize,
      child: CustomPaint(
        painter: _TickedTimerRingPainter(
          progress: tick.progress,
          trackColor: tokens.ringTrackColor,
          activeColor: tick.status == TimerStatus.finished
              ? tokens.successColor
              : theme.colorScheme.primary,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      clockText,
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tick.mode == TimerMode.countdown
                      ? l10n.timerModeCountdown
                      : l10n.timerModeStopwatch,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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

class _BottomToolButton extends StatelessWidget {
  const _BottomToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onTap != null;
    final fg = enabled
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onSurface.withValues(alpha: 0.38);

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
      padding: EdgeInsets.fromLTRB(
        tokens.pagePadding,
        tokens.pagePadding,
        tokens.pagePadding,
        MediaQuery.viewInsetsOf(context).bottom + tokens.pagePadding,
      ),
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
    List<InboxItem> items,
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
