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
