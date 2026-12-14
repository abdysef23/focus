import 'dart:math' as math;

import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/design_directions.dart';
import '../../../core/utils/logical_date.dart';
import '../../../l10n/app_localizations.dart';

class TodayHeaderCard extends StatelessWidget {
  const TodayHeaderCard({
    super.key,
    required this.logicalDate,
    required this.progress,
    required this.doneLeaves,
    required this.totalLeaves,
    required this.streakDays,
    required this.wastedMinutes,
    required this.focusMinutes,
    required this.netFocusPercent,
    required this.isOffDay,
    this.isFrozen = false,
    required this.onWastedTimeTap,
    required this.onToggleOffDay,
  });

  final String logicalDate;
  final double progress;
  final int doneLeaves;
  final int totalLeaves;
  final int streakDays;
  final int wastedMinutes;
  final int focusMinutes;
  final int netFocusPercent;
  final bool isOffDay;
  final bool isFrozen;
  final VoidCallback onWastedTimeTap;
  final VoidCallback onToggleOffDay;

  static final Map<String, DateFormat> _formatterCache = {};
  static final Map<String, String> _formattedDateCache = {};

  static String _cachedFormattedDate(String localeName, String logicalDate) {
    final key = '$localeName|$logicalDate';
    final cached = _formattedDateCache[key];
    if (cached != null) return cached;
    if (_formattedDateCache.length > 32) {
      _formattedDateCache.clear();
    }
    final formatter = _formatterCache.putIfAbsent(
      localeName,
      () => DateFormat.yMMMMEEEEd(localeName),
    );
    final formatted = formatter.format(LogicalDate.parseYmdUtc(logicalDate));
    _formattedDateCache[key] = formatted;
    return formatted;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final percent = (progress * 100).round();
    final remainingLeaves = math.max(0, totalLeaves - doneLeaves);

    final localeName = Localizations.localeOf(context).languageCode;
    final formattedDate = _cachedFormattedDate(localeName, logicalDate);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formattedDate,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: tokens.itemSpacing * 0.75),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _MetricPill(
                            icon: Icons.local_fire_department_rounded,
                            color: tokens.streakColor,
                            label: l10n.todayStreakLabel(streakDays),
                          ),
                          if (focusMinutes > 0 || wastedMinutes > 0)
                            _MetricPill(
                              icon: Icons.center_focus_strong_rounded,
                              color: theme.colorScheme.primary,
                              label: l10n.todayNetFocusLabel(netFocusPercent),
                            ),
                          InkWell(
                            borderRadius:
                                BorderRadius.circular(tokens.chipRadius),
                            onTap: isFrozen ? null : onToggleOffDay,
                            child: _MetricPill(
                              icon: isOffDay
                                  ? Icons.beach_access_rounded
                                  : Icons.work_outline_rounded,
                              color: isOffDay
                                  ? theme.colorScheme.secondary
                                  : theme.colorScheme.onSurfaceVariant,
                              label: isOffDay
                                  ? l10n.todayOffDayBadge
                                  : l10n.todayMarkOffDay,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _ProgressRing(
                  progress: progress,
                  percent: percent,
                  label: l10n.todayProgressRingLabel,
                ),
              ],
            ),
            SizedBox(height: tokens.itemSpacing),
            // 4-Stat Summary Bar (Image 2 layout reference with AppDesignTokens)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.cardPadding * 0.75,
                vertical: tokens.cardPadding * 0.65,
              ),
              decoration: BoxDecoration(
                color: tokens.subtleSurface,
                borderRadius: BorderRadius.circular(tokens.chipRadius),
                border: Border.all(color: tokens.borderColor),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final items = [
                    _QuadStatItem(
                      value: '$remainingLeaves',
                      label: l10n.todayStatRemaining,
                      color: theme.colorScheme.secondary,
                    ),
                    _QuadStatItem(
                      value: '$doneLeaves',
                      label: l10n.todayStatCompleted,
                      color: tokens.successColor,
                    ),
                    _QuadStatItem(
                      value: _formatHhMm(focusMinutes),
                      label: l10n.todayStatFocusTime,
                      color: theme.colorScheme.primary,
                    ),
                    _QuadStatItem(
                      value: _formatHhMm(wastedMinutes),
                      label: l10n.todayStatWasteTime,
                      color: tokens.warningAmberColor,
                      onTap: onWastedTimeTap,
                    ),
                  ];

                  if (constraints.maxWidth < 360) {
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: items[0]),
                            Expanded(child: items[1]),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(child: items[2]),
                            Expanded(child: items[3]),
                          ],
                        ),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      for (final item in items)
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: item,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatHhMm(int totalMinutes) {
    final safe = totalMinutes < 0 ? 0 : totalMinutes;
    final h = (safe ~/ 60).toString().padLeft(2, '0');
    final m = (safe % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class _QuadStatItem extends StatelessWidget {
  const _QuadStatItem({
    required this.value,
    required this.label,
    required this.color,
    this.onTap,
  });

  final String value;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: content,
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(tokens.chipRadius),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.progress,
    required this.percent,
    required this.label,
  });

  final double progress;
  final int percent;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return Semantics(
      label: '$label: $percent%',
      child: SizedBox(
        width: 82,
        height: 82,
        child: CustomPaint(
          painter: _RingPainter(
            progress: progress,
            trackColor: tokens.ringTrackColor,
            progressColor: theme.colorScheme.primary,
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$percent%',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    Text(
                      label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 10,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 8.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}
