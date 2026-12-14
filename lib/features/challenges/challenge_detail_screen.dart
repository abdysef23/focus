import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/utils/logical_date.dart';
import '../../data/local/database.dart';
import '../../data/repositories/challenges_repository.dart';
import '../../data/sync/sync_service.dart';
import '../../l10n/app_localizations.dart';
import 'challenges_providers.dart';

class ChallengeDetailScreen extends ConsumerStatefulWidget {
  const ChallengeDetailScreen({
    super.key,
    required this.challengeId,
    required this.todayDate,
  });

  final String challengeId;
  final String todayDate;

  @override
  ConsumerState<ChallengeDetailScreen> createState() =>
      _ChallengeDetailScreenState();
}

class _ChallengeDetailScreenState extends ConsumerState<ChallengeDetailScreen> {
  double _score = 8;
  final _reasonController = TextEditingController();
  bool _initializedFromExisting = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final detailAsync = ref.watch(
      challengeDetailProvider((
        challengeId: widget.challengeId,
        todayDate: widget.todayDate,
      )),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(detailAsync.value?.challenge.title ?? l10n.navChallenges),
        actions: [
          IconButton(
            tooltip: l10n.todayDeleteTaskTooltip,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              await ref
                  .read(challengesRepositoryProvider)
                  .softDeleteChallenge(widget.challengeId);
              ref.read(syncControllerProvider.notifier).scheduleInactivitySync();
              if (!context.mounted) return;
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context)
                ..clearSnackBars()
                ..showSnackBar(SnackBar(content: Text(l10n.challengesDeleted)));
            },
          ),
        ],
      ),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (detail) {
          if (detail == null) {
            return const SizedBox.shrink();
          }
          final challenge = detail.challenge;
          final todayLog = detail.logs
              .where((l) => l.date == widget.todayDate)
              .firstOrNull;
          if (!_initializedFromExisting && todayLog != null) {
            _initializedFromExisting = true;
            _score = todayLog.score.toDouble();
            _reasonController.text = todayLog.lowScoreReason ?? '';
          }

          final avgText = detail.averageScore == null
              ? '—'
              : detail.averageScore!.toStringAsFixed(1);
          final isBelowThreshold = _score.round() < challenge.streakThreshold;
          final suggestedScore = ref
              .watch(challengeSuggestedScoreProvider(widget.todayDate))
              .value;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: EdgeInsets.all(tokens.pagePadding),
                children: [
                  // Summary Header + Extend Action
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
                                  '${challenge.startDate} → ${challenge.endDate}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final extendedEnd = LogicalDate.addDays(
                                    challenge.endDate,
                                    7,
                                  );
                                  await ref
                                      .read(challengesRepositoryProvider)
                                      .extendChallenge(
                                        challengeId: challenge.id,
                                        newEndDate: extendedEnd,
                                      );
                                  ref
                                      .read(syncControllerProvider.notifier)
                                      .scheduleInactivitySync();
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context)
                                    ..clearSnackBars()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          l10n.challengesExtendedSnackbar,
                                        ),
                                      ),
                                    );
                                },
                                icon: const Icon(Icons.date_range_rounded,
                                    size: 18),
                                label: Text(l10n.challengesExtendButton),
                              ),
                            ],
                          ),
                          SizedBox(height: tokens.itemSpacing),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              Chip(
                                avatar: Icon(
                                  Icons.local_fire_department_rounded,
                                  color: tokens.streakColor,
                                ),
                                label: Text(
                                  l10n.todayStreakLabel(detail.currentStreak),
                                ),
                              ),
                              Chip(
                                avatar: Icon(
                                  Icons.insights_rounded,
                                  color: theme.colorScheme.primary,
                                ),
                                label: Text(
                                  l10n.challengesAverageLabel(avgText),
                                ),
                              ),
                              Chip(
                                label: Text(
                                  '${l10n.challengesThresholdLabel}: ${challenge.streakThreshold}',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: tokens.itemSpacing),

                  // Rate Today Card
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(tokens.cardPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                l10n.challengesRateTodayTitle(widget.todayDate),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${_score.round()} / 10',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          if (suggestedScore != null) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.subtleSurface,
                                borderRadius: BorderRadius.circular(
                                  tokens.chipRadius,
                                ),
                                border: Border.all(color: tokens.borderColor),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 18,
                                    color: theme.colorScheme.secondary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      l10n.challengesSuggestedScoreLabel(
                                        suggestedScore,
                                      ),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => setState(
                                      () => _score = suggestedScore.toDouble(),
                                    ),
                                    child: Text(l10n.challengesApplySuggestion),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          Slider(
                            value: _score,
                            min: 0,
                            max: 10,
                            divisions: 10,
                            label: '${_score.round()}',
                            onChanged: (v) => setState(() => _score = v),
                          ),
                          if (isBelowThreshold) ...[
                            TextField(
                              controller: _reasonController,
                              decoration: InputDecoration(
                                hintText: l10n.challengesLowScoreReasonHint,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    tokens.chipRadius,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          FilledButton(
                            onPressed: () async {
                              await ref
                                  .read(challengesRepositoryProvider)
                                  .logChallengeDay(
                                    challengeId: challenge.id,
                                    date: widget.todayDate,
                                    score: _score.round(),
                                    lowScoreReason: isBelowThreshold
                                        ? _reasonController.text
                                        : null,
                                  );
                              ref
                                  .read(syncControllerProvider.notifier)
                                  .scheduleInactivitySync();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context)
                                ..clearSnackBars()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.challengesRatingSaved),
                                  ),
                                );
                            },
                            child: Text(l10n.challengesSaveRatingButton),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: tokens.itemSpacing),

                  // Challenge Color Heatmap (Moderate Coral -> Amber -> Emerald)
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(tokens.cardPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.challengesHeatmapTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: tokens.itemSpacing),
                          _ChallengeHeatmapGrid(
                            startDate: challenge.startDate,
                            endDate: challenge.endDate,
                            logs: detail.logs,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: tokens.itemSpacing),

                  // Trend Line Chart
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(tokens.cardPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.challengesChartTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: tokens.itemSpacing),
                          SizedBox(
                            height: 160,
                            child: _ScoreTrendChart(
                              logs: detail.logs,
                              threshold: challenge.streakThreshold,
                              lineColor: theme.colorScheme.primary,
                              gridColor: tokens.borderColor,
                              thresholdColor: tokens.warningAmberColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ChallengeHeatmapGrid extends StatefulWidget {
  const _ChallengeHeatmapGrid({
    required this.startDate,
    required this.endDate,
    required this.logs,
  });

  final String startDate;
  final String endDate;
  final List<ChallengeLog> logs;

  @override
  State<_ChallengeHeatmapGrid> createState() => _ChallengeHeatmapGridState();
}

class _ChallengeHeatmapGridState extends State<_ChallengeHeatmapGrid> {
  static const double _cellSize = 24.0;
  static const double _cellGap = 6.0;

  String? _selectedInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final totalDays =
        (LogicalDate.daysBetween(widget.startDate, widget.endDate) + 1)
            .clamp(1, 365);
    final scoreByDate = {for (final l in widget.logs) l.date: l.score};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const pitch = _cellSize + _cellGap;
            final columns =
                ((constraints.maxWidth + _cellGap) / pitch).floor().clamp(1, 30);
            final rows = (totalDays / columns).ceil();
            final canvasHeight = rows * pitch - _cellGap;

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) {
                final col = (details.localPosition.dx / pitch).floor();
                final row = (details.localPosition.dy / pitch).floor();
                if (col < 0 || col >= columns || row < 0 || row >= rows) {
                  return;
                }
                final index = row * columns + col;
                if (index >= totalDays) return;
                final date = LogicalDate.addDays(widget.startDate, index);
                final score = scoreByDate[date];
                setState(() {
                  _selectedInfo =
                      score == null ? date : '$date · $score/10';
                });
              },
              child: RepaintBoundary(
                child: CustomPaint(
                  size: Size(constraints.maxWidth, canvasHeight),
                  painter: _ChallengeHeatmapPainter(
                    startDate: widget.startDate,
                    totalDays: totalDays,
                    columns: columns,
                    scoreByDate: scoreByDate,
                    tokens: tokens,
                    errorColor: theme.colorScheme.error,
                    labelStyle: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        if (_selectedInfo != null) ...[
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: tokens.subtleSurface,
                borderRadius: BorderRadius.circular(tokens.chipRadius),
                border: Border.all(color: tokens.borderColor),
              ),
              child: Text(
                _selectedInfo!,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.analyticsHeatmapLegendLow,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            for (final c in _legendColors(tokens, theme.colorScheme.error))
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: c,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            Text(
              l10n.analyticsHeatmapLegendHigh,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<Color> _legendColors(AppDesignTokens tokens, Color errorColor) => [
        errorColor.withValues(alpha: 0.72),
        tokens.warningAmberColor.withValues(alpha: 0.85),
        tokens.successColor.withValues(alpha: 0.65),
        tokens.successColor,
      ];
}

class _ChallengeHeatmapPainter extends CustomPainter {
  const _ChallengeHeatmapPainter({
    required this.startDate,
    required this.totalDays,
    required this.columns,
    required this.scoreByDate,
    required this.tokens,
    required this.errorColor,
    required this.labelStyle,
  });

  final String startDate;
  final int totalDays;
  final int columns;
  final Map<String, int> scoreByDate;
  final AppDesignTokens tokens;
  final Color errorColor;
  final TextStyle? labelStyle;

  static const double _cellSize = 24.0;
  static const double _cellGap = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    const pitch = _cellSize + _cellGap;
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = tokens.borderColor.withValues(alpha: 0.6);
    final radius = const Radius.circular(5);

    for (var i = 0; i < totalDays; i++) {
      final col = i % columns;
      final row = i ~/ columns;
      final x = col * pitch;
      final y = row * pitch;
      final date = LogicalDate.addDays(startDate, i);
      final score = scoreByDate[date];

      fillPaint.color = _heatmapColor(score);
      final rect = Rect.fromLTWH(x, y, _cellSize, _cellSize);
      final rrect = RRect.fromRectAndRadius(rect, radius);
      canvas.drawRRect(rrect, fillPaint);
      canvas.drawRRect(rrect, borderPaint);

      if (score != null) {
        final tp = TextPainter(
          text: TextSpan(text: '$score', style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(x + (_cellSize - tp.width) / 2, y + (_cellSize - tp.height) / 2),
        );
      }
    }
  }

  Color _heatmapColor(int? score) {
    if (score == null) return tokens.subtleSurface;
    if (score <= 3) return errorColor.withValues(alpha: 0.72);
    if (score <= 6) return tokens.warningAmberColor.withValues(alpha: 0.85);
    if (score <= 8) return tokens.successColor.withValues(alpha: 0.65);
    return tokens.successColor;
  }

  @override
  bool shouldRepaint(covariant _ChallengeHeatmapPainter oldDelegate) =>
      oldDelegate.startDate != startDate ||
      oldDelegate.totalDays != totalDays ||
      oldDelegate.columns != columns ||
      oldDelegate.scoreByDate != scoreByDate ||
      oldDelegate.tokens != tokens;
}

class _ScoreTrendChart extends StatelessWidget {
  const _ScoreTrendChart({
    required this.logs,
    required this.threshold,
    required this.lineColor,
    required this.gridColor,
    required this.thresholdColor,
  });

  final List<ChallengeLog> logs;
  final int threshold;
  final Color lineColor;
  final Color gridColor;
  final Color thresholdColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ScoreTrendPainter(
        logs: logs,
        threshold: threshold,
        lineColor: lineColor,
        gridColor: gridColor,
        thresholdColor: thresholdColor,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _ScoreTrendPainter extends CustomPainter {
  const _ScoreTrendPainter({
    required this.logs,
    required this.threshold,
    required this.lineColor,
    required this.gridColor,
    required this.thresholdColor,
  });

  final List<ChallengeLog> logs;
  final int threshold;
  final Color lineColor;
  final Color gridColor;
  final Color thresholdColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    // Horizontal grid lines (0, 5, 10)
    for (final ratio in [0.0, 0.5, 1.0]) {
      final y = size.height - ratio * size.height;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Threshold line
    final thresholdY = size.height - (threshold / 10.0) * size.height;
    final thresholdPaint = Paint()
      ..color = thresholdColor.withValues(alpha: 0.7)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(0, thresholdY),
      Offset(size.width, thresholdY),
      thresholdPaint,
    );

    if (logs.isEmpty) return;

    final path = Path();
    final dotPaint = Paint()..color = lineColor;
    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < logs.length; i++) {
      final x = logs.length == 1
          ? size.width / 2
          : (i / (logs.length - 1)) * size.width;
      final y = size.height - (logs[i].score / 10.0) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(Offset(x, y), 4, dotPaint);
    }

    if (logs.length > 1) {
      canvas.drawPath(path, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScoreTrendPainter oldDelegate) =>
      oldDelegate.logs != logs ||
      oldDelegate.threshold != threshold ||
      oldDelegate.lineColor != lineColor;
}
