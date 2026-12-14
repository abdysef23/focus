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
import '../shared/keyboard_spacer.dart';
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
    final compactBackdropOutlinedStyle = hasBackdrop
        ? OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.black.withValues(alpha: 0.38),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.52)),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          )
        : OutlinedButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          );
    final primaryButtonStyle = hasBackdrop
        ? FilledButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.92),
            foregroundColor: const Color(0xFF121619),
            minimumSize: const Size(190, 52),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 14,
            ),
          )
        : FilledButton.styleFrom(
            minimumSize: const Size(190, 52),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 14,
            ),
          );
    final secondaryFilledStyle = hasBackdrop
        ? FilledButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.92),
            foregroundColor: const Color(0xFF121619),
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
                            tooltip: l10n.settingsTitle,
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            icon: Icon(
                              Icons.tune_rounded,
                              color: foregroundColor,
                            ),
                            onPressed: () => _openTimerSettingsHubSheet(context),
                          ),
                        ],
                      ),
                    ),

                  // Task Selector Pill (disabled while a timer session is active)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: tokens.pagePadding,
                      vertical: isShort ? 4 : 8,
                    ),
                    child: Tooltip(
                      message: timerMeta.hasActiveSession
                          ? l10n.timerStopFirstToSwitchTask
                          : l10n.timerSwitchTaskTitle,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: timerMeta.hasActiveSession
                            ? null
                            : () => _openTaskPicker(context),
                        child: Opacity(
                          opacity: timerMeta.hasActiveSession ? 0.62 : 1.0,
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 48),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: hasBackdrop
                                  ? Colors.white.withValues(
                                      alpha: timerMeta.hasActiveSession
                                          ? 0.08
                                          : 0.14,
                                    )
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
                                      color: timerMeta.hasActiveSession
                                          ? mutedForegroundColor
                                          : foregroundColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  timerMeta.hasActiveSession
                                      ? Icons.lock_outline_rounded
                                      : Icons.unfold_more_rounded,
                                  size: 18,
                                  color: timerMeta.hasActiveSession
                                      ? mutedForegroundColor
                                      : foregroundColor,
                                ),
                              ],
                            ),
                          ),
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
                                    if (hasBackdrop)
                                      _GlassPresetPill(
                                        label: preset.label,
                                        selected: timerMeta.plannedMinutes ==
                                            preset.focusMin,
                                        onTap: () => controller
                                            .setPlannedMinutes(preset.focusMin),
                                      )
                                    else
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
                                style: primaryButtonStyle,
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
                                          style: secondaryFilledStyle,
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
                                          style: secondaryFilledStyle,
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
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  FilledButton.icon(
                                    style: primaryButtonStyle,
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
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      if (timerMeta.mode == TimerMode.countdown)
                                        OutlinedButton(
                                          style: compactBackdropOutlinedStyle,
                                          onPressed: () =>
                                              controller.extendSession(5),
                                          child: Text(
                                            l10n.timerExtendFiveMinButton,
                                          ),
                                        ),
                                      if (timerMeta.phase !=
                                          TimerSessionPhase.focus)
                                        OutlinedButton(
                                          style: compactBackdropOutlinedStyle,
                                          onPressed: () =>
                                              controller.skipBreak(),
                                          child: Text(
                                            l10n.timerSkipBreakButton,
                                          ),
                                        )
                                      else
                                        OutlinedButton.icon(
                                          style: compactBackdropOutlinedStyle,
                                          onPressed: () => _handleFinishEarly(
                                            context,
                                            ref.read(timerControllerProvider),
                                          ),
                                          icon: const Icon(
                                            Icons.stop_rounded,
                                            size: 18,
                                          ),
                                          label: Text(l10n.timerFinishSave),
                                        ),
                                      IconButton(
                                        tooltip: l10n.timerDiscard,
                                        constraints: const BoxConstraints(
                                          minWidth: 44,
                                          minHeight: 44,
                                        ),
                                        style: hasBackdrop
                                            ? IconButton.styleFrom(
                                                foregroundColor:
                                                    mutedForegroundColor,
                                                backgroundColor: Colors.black
                                                    .withValues(alpha: 0.30),
                                              )
                                            : null,
                                        onPressed: () =>
                                            _confirmDiscardSession(context),
                                        icon: const Icon(Icons.close_rounded),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Bottom 2-Action Bar: Mode toggle (disabled while active) + White Noise (always enabled)
                  if (!isShort)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        tokens.pagePadding,
                        4,
                        tokens.pagePadding,
                        12,
                      ),
                      child: Wrap(
                        spacing: 24,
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
    final controller = ref.read(timerControllerProvider.notifier);
    final initialMinutes = ref.read(timerControllerProvider).plannedMinutes;
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CustomDurationSheet(initialMinutes: initialMinutes),
    );
    if (picked != null && mounted) {
      controller.setPlannedMinutes(picked);
    }
  }

  Future<void> _openTaskPicker(BuildContext context) async {
    if (ref.read(timerControllerProvider).hasActiveSession) return;
    final picked = await showModalBottomSheet<_PickedTimerTask>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _TimerTaskPickerSheet(
        isRunningSession: false,
      ),
    );
    if (picked == null || !mounted) return;
    final current = ref.read(timerControllerProvider);
    if (current.hasActiveSession) return;
    ref.read(timerControllerProvider.notifier).selectTaskForIdle(
          taskId: picked.taskId,
          taskTitle: picked.title,
          projectId: picked.projectId,
          customPomodoroMin: picked.customPomodoroMin,
        );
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
    if (result == null || !mounted) return;

    await controller.finishAndSave(wasInterrupted: true);
    if (!mounted) return;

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
    if (submission == null || !mounted) return;

    try {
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
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _openTimerSettingsHubSheet(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final meta = ref.read(timerControllerProvider);
    final noiseState = ref.read(whiteNoiseControllerProvider);
    final controller = ref.read(timerControllerProvider.notifier);

    final action = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.wallpaper_rounded),
              title: Text(l10n.timerBackgroundTitle),
              onTap: () => Navigator.of(sheetCtx).pop('background'),
            ),
            ListTile(
              leading: Icon(
                noiseState.isPlaying
                    ? Icons.graphic_eq_rounded
                    : Icons.music_note_rounded,
              ),
              title: Text(l10n.timerWhiteNoiseTitle),
              onTap: () => Navigator.of(sheetCtx).pop('noise'),
            ),
            if (!meta.hasActiveSession && meta.mode == TimerMode.countdown)
              ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: Text(l10n.timerCustomDurationLabel(meta.plannedMinutes)),
                onTap: () => Navigator.of(sheetCtx).pop('duration'),
              ),
            ListTile(
              leading: const Icon(Icons.edit_calendar_outlined),
              title: Text(l10n.timerManualSessionButton),
              onTap: () => Navigator.of(sheetCtx).pop('manual'),
            ),
            if (!meta.hasActiveSession && meta.taskId != null)
              ListTile(
                leading: const Icon(Icons.clear_rounded),
                title: Text(l10n.todayNoProject),
                onTap: () => Navigator.of(sheetCtx).pop('clear_task'),
              ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;
    switch (action) {
      case 'background':
        await _openBackgroundPickerSheet(context);
      case 'noise':
        await _openWhiteNoiseSheet(context);
      case 'duration':
        await _openCustomDurationSheet(context);
      case 'manual':
        await _openManualSessionDialog(context);
      case 'clear_task':
        controller.selectTaskForIdle();
    }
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
                            maxHeight: (ringSize * 0.36).clamp(58.0, 96.0),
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
                  const SizedBox(height: 10),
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
            child: ClipRect(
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
                  itemExtent: 46,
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
      ),
    );
  }
}

class _GlassPresetPill extends StatelessWidget {
  const _GlassPresetPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: selected ? 0.28 : 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: Colors.white.withValues(alpha: selected ? 0.85 : 0.30),
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
                    if (title == null || title.isEmpty || !mounted) return;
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
                      if (mounted) {
                        ref
                            .read(syncControllerProvider.notifier)
                            .scheduleInactivitySync();
                      }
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
    final rows = <({TaskItem task, bool isSubtask, int est})>[];
    for (final item in items) {
      if (item.effectiveCompleted) continue;
      rows.add((
        task: item.task,
        isSubtask: false,
        est: item.effectiveEstimatedMinutes,
      ));
      for (final sub in item.subtasks) {
        if (!sub.isCompleted) {
          rows.add((
            task: sub,
            isSubtask: true,
            est: sub.estimatedMinutes,
          ));
        }
      }
    }
    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(l10n.todayEmptyTasksTitle, textAlign: TextAlign.center),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      itemCount: rows.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (ctx, i) {
        final row = rows[i];
        final t = row.task;
        final est = row.est;
        final poms = PomodoroMath.derivedPomodoroCount(
          minutes: est,
          unitMinutes: t.customPomodoroMin ?? unitMin,
        );
        return ListTile(
          dense: row.isSubtask,
          contentPadding: row.isSubtask
              ? const EdgeInsetsDirectional.only(start: 32, end: 16)
              : null,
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
                if (!mounted) return;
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
              } on StateError {
                if (!ctx.mounted) return;
                Navigator.of(ctx).pop();
              }
            },
          ),
        );
      },
    );
  }

  Future<String?> _quickAddPrompt(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (_) => const _TimerQuickAddDialog(),
    );
  }
}

class _CustomDurationSheet extends StatefulWidget {
  const _CustomDurationSheet({required this.initialMinutes});

  final int initialMinutes;

  @override
  State<_CustomDurationSheet> createState() => _CustomDurationSheetState();
}

class _CustomDurationSheetState extends State<_CustomDurationSheet> {
  late int _minutes;
  late final TextEditingController _numCtrl;

  @override
  void initState() {
    super.initState();
    _minutes = widget.initialMinutes.clamp(1, 180);
    _numCtrl = TextEditingController(text: '$_minutes');
  }

  @override
  void dispose() {
    _numCtrl.dispose();
    super.dispose();
  }

  void _updateMinutes(int next) {
    final clamped = next.clamp(1, 180);
    setState(() {
      _minutes = clamped;
      _numCtrl.text = '$clamped';
    });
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
            l10n.timerCustomDurationLabel(_minutes),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              OutlinedButton(
                onPressed: () => _updateMinutes(_minutes - 5),
                child: const Text('-5'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _numCtrl,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    labelText: l10n.timerMinutesInputLabel,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(tokens.chipRadius),
                    ),
                  ),
                  onChanged: (v) {
                    final parsed = int.tryParse(v.trim());
                    if (parsed != null && parsed >= 1 && parsed <= 180) {
                      setState(() => _minutes = parsed);
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => _updateMinutes(_minutes + 5),
                child: const Text('+5'),
              ),
            ],
          ),
          Slider(
            value: _minutes.toDouble(),
            min: 1,
            max: 180,
            divisions: 179,
            label: '$_minutes',
            onChanged: (v) => _updateMinutes(v.round()),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              final typed = int.tryParse(_numCtrl.text.trim());
              final finalMin = (typed ?? _minutes).clamp(1, 180);
              Navigator.of(context).pop(finalMin);
            },
            child: Text(l10n.saveAction),
          ),
          const KeyboardInsetSpacer(),
        ],
      ),
    );
  }
}

class _TimerQuickAddDialog extends StatefulWidget {
  const _TimerQuickAddDialog();

  @override
  State<_TimerQuickAddDialog> createState() => _TimerQuickAddDialogState();
}

class _TimerQuickAddDialogState extends State<_TimerQuickAddDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.todayAddTaskDialogTitle),
      content: DelayedFocusField(
        delay: const Duration(milliseconds: 220),
        builder: (ctx, focusNode) => TextField(
          controller: _ctrl,
          focusNode: focusNode,
          autofocus: false,
          decoration: InputDecoration(hintText: l10n.todayTaskTitleHint),
          onSubmitted: (v) => Navigator.of(ctx).pop(v.trim()),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_ctrl.text.trim()),
          child: Text(l10n.addAction),
        ),
      ],
    );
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
