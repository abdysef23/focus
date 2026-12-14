import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_directions.dart';
import '../../core/theme/project_visuals.dart';
import '../../core/utils/logical_date.dart';
import '../../core/utils/waste_reason_helper.dart';
import '../../data/repositories/analytics_repository.dart';
import '../../l10n/app_localizations.dart';
import '../today/today_providers.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  AnalyticsPeriodType _periodType = AnalyticsPeriodType.week;
  String? _anchorDate;
  String? _customStart;
  String? _customEnd;

  (String start, String end) _resolveBounds({
    required String todayDate,
    required int weekStartDay,
  }) {
    final anchor = _anchorDate ?? todayDate;
    return switch (_periodType) {
      AnalyticsPeriodType.today => (anchor, anchor),
      AnalyticsPeriodType.week => AnalyticsRepository.computeWeekBounds(
          anchorDate: anchor,
          weekStartDay: weekStartDay,
        ),
      AnalyticsPeriodType.month =>
        AnalyticsRepository.computeMonthBounds(anchor),
      AnalyticsPeriodType.custom => (
          _customStart ?? LogicalDate.addDays(todayDate, -6),
          _customEnd ?? todayDate,
        ),
    };
  }

  void _shiftPeriod(int direction, String todayDate) {
    final anchor = _anchorDate ?? todayDate;
    setState(() {
      switch (_periodType) {
        case AnalyticsPeriodType.today:
          _anchorDate = LogicalDate.addDays(anchor, direction);
        case AnalyticsPeriodType.week:
          _anchorDate = LogicalDate.addDays(anchor, direction * 7);
        case AnalyticsPeriodType.month:
          _anchorDate = AnalyticsRepository.shiftMonth(anchor, direction);
        case AnalyticsPeriodType.custom:
          break;
      }
    });
  }

  Future<void> _pickCustomRange(String todayDate) async {
    final initialStartUtc = LogicalDate.parseYmdUtc(
      _customStart ?? LogicalDate.addDays(todayDate, -6),
    );
    final initialEndUtc = LogicalDate.parseYmdUtc(_customEnd ?? todayDate);
    final initialStart = DateTime(
      initialStartUtc.year,
      initialStartUtc.month,
      initialStartUtc.day,
    );
    final initialEnd = DateTime(
      initialEndUtc.year,
      initialEndUtc.month,
      initialEndUtc.day,
    );

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _periodType = AnalyticsPeriodType.custom;
      _customStart = LogicalDate.formatYmd(picked.start);
      _customEnd = LogicalDate.formatYmd(picked.end);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final todayAsync = ref.watch(logicalTodayProvider);
    final settingsAsync = ref.watch(userSettingsStreamProvider);

    return todayAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text(err.toString())),
      data: (todayDate) {
        final weekStartDay = settingsAsync.value?.weekStartDay ?? 6;
        final (startDate, endDate) = _resolveBounds(
          todayDate: todayDate,
          weekStartDay: weekStartDay,
        );
        final analyticsAsync = ref.watch(
          periodAnalyticsProvider((
            startDate: startDate,
            endDate: endDate,
            todayDate: todayDate,
          )),
        );
        final heatmapPoints =
            ref.watch(yearlyHeatmapProvider(todayDate)).value ??
                const <String, AnalyticsDayPoint>{};
        final data = analyticsAsync.value;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: EdgeInsets.all(tokens.pagePadding),
              children: [
                // Period Selector & Navigation
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(tokens.cardPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SegmentedButton<AnalyticsPeriodType>(
                          showSelectedIcon: false,
                          segments: [
                                ButtonSegment(
                                  value: AnalyticsPeriodType.today,
                                  label: Text(l10n.analyticsPeriodToday),
                                ),
                                ButtonSegment(
                                  value: AnalyticsPeriodType.week,
                                  label: Text(l10n.analyticsPeriodWeek),
                                ),
                                ButtonSegment(
                                  value: AnalyticsPeriodType.month,
                                  label: Text(l10n.analyticsPeriodMonth),
                                ),
                                ButtonSegment(
                                  value: AnalyticsPeriodType.custom,
                                  label: Text(l10n.analyticsPeriodCustom),
                                ),
                              ],
                              selected: {_periodType},
                              onSelectionChanged: (sel) {
                                final next = sel.first;
                                if (next == AnalyticsPeriodType.custom) {
                                  _pickCustomRange(todayDate);
                                } else {
                                  setState(() {
                                    _periodType = next;
                                    _anchorDate ??= todayDate;
                                  });
                                }
                              },
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                if (_periodType != AnalyticsPeriodType.custom)
                                  IconButton(
                                    onPressed: () =>
                                        _shiftPeriod(-1, todayDate),
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    icon: Icon(
                                      Directionality.of(context) ==
                                              TextDirection.rtl
                                          ? Icons.chevron_right_rounded
                                          : Icons.chevron_left_rounded,
                                    ),
                                  ),
                                Expanded(
                                  child: Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      startDate == endDate
                                          ? startDate
                                          : '$startDate → $endDate',
                                      textAlign: TextAlign.center,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                if (_periodType != AnalyticsPeriodType.custom)
                                  IconButton(
                                    onPressed: () => _shiftPeriod(1, todayDate),
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    icon: Icon(
                                      Directionality.of(context) ==
                                              TextDirection.rtl
                                          ? Icons.chevron_left_rounded
                                          : Icons.chevron_right_rounded,
                                    ),
                                  )
                                else
                                  IconButton(
                                    tooltip: l10n.analyticsSelectRangeTooltip,
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    onPressed: () =>
                                        _pickCustomRange(todayDate),
                                    icon: const Icon(Icons.date_range_rounded),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: tokens.itemSpacing),

                    if (analyticsAsync.hasError && data == null)
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Text(
                            analyticsAsync.error.toString(),
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ),
                      )
                    else if (data == null)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else ...[
                      // KPI Summary Responsive Grid
                      // Grouped Summary KPIs & Empty Period State
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.analyticsFocusSummaryGroup,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: tokens.itemSpacing),
                              if (data.totalTasks == 0 &&
                                  data.totalFocusMinutes == 0 &&
                                  data.totalWastedMinutes == 0 &&
                                  data.avgProductivity == null &&
                                  data.avgAntiWaste == null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    l10n.analyticsEmptyOverview,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                )
                              else
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    final columns =
                                        constraints.maxWidth < 600 ? 2 : 3;
                                    final cardWidth = (constraints.maxWidth -
                                            tokens.itemSpacing * (columns - 1)) /
                                        columns;
                                    final kpis = [
                                      _KpiCard(
                                        title:
                                            l10n.analyticsCumulativeCompletion,
                                        value: '${data.cumulativePercent}%',
                                        subtitle: l10n.todayTasksSummary(
                                          data.completedTasks,
                                          data.totalTasks,
                                        ),
                                        color: theme.colorScheme.primary,
                                      ),
                                      _KpiCard(
                                        title: l10n.analyticsAvgProductivity,
                                        value: data.avgProductivity == null
                                            ? '—'
                                            : '${data.avgProductivity!.toStringAsFixed(1)} / 10',
                                        subtitle: l10n.analyticsOffDaysExcluded(
                                          data.offDaysCount,
                                        ),
                                        color: theme.colorScheme.secondary,
                                      ),
                                      _KpiCard(
                                        title: l10n.analyticsAvgAntiWaste,
                                        value: data.avgAntiWaste == null
                                            ? '—'
                                            : '${data.avgAntiWaste!.toStringAsFixed(1)} / 10',
                                        subtitle:
                                            l10n.analyticsPeriodWasteSummary(
                                          data.totalWastedMinutes,
                                        ),
                                        color: tokens.successColor,
                                      ),
                                      _KpiCard(
                                        title: l10n.analyticsTotalFocusHours,
                                        value: _formatHoursMinutes(
                                          l10n,
                                          data.totalFocusMinutes,
                                        ),
                                        subtitle:
                                            l10n.analyticsCompletedPomodoros(
                                          data.completedPomodoros,
                                        ),
                                        color: theme.colorScheme.primary,
                                      ),
                                      _KpiCard(
                                        title: l10n.analyticsNetFocusRatio,
                                        value: '${data.netFocusPercent}%',
                                        subtitle:
                                            '${l10n.analyticsMinutesUnit(data.totalFocusMinutes)} / ${l10n.analyticsMinutesUnit(data.totalFocusMinutes + data.totalWastedMinutes)}',
                                        color: tokens.successColor,
                                      ),
                                    ];
                                    return Wrap(
                                      spacing: tokens.itemSpacing,
                                      runSpacing: tokens.itemSpacing,
                                      children: [
                                        for (final card in kpis)
                                          SizedBox(
                                            width: cardWidth,
                                            child: card,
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

                      // Project Time Distribution (Donut Chart)
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.analyticsProjectDonutTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: tokens.itemSpacing),
                              if (data.projectBreakdown.isEmpty)
                                Text(
                                  l10n.analyticsNoFocusData,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                )
                              else
                                _ProjectDonutSection(
                                  breakdown: data.projectBreakdown,
                                  totalMinutes: data.totalFocusMinutes,
                                ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: tokens.itemSpacing),

                      // Unified Gantt Timeline (Focus merged + Time Waste union)
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.analyticsGanttTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: tokens.itemSpacing),
                              if (data.ganttDays.isEmpty)
                                Text(
                                  l10n.analyticsGanttEmpty,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                )
                              else ...[
                                _UnifiedGanttSection(
                                  days: data.ganttDays,
                                  formatUnion: (m) =>
                                      _formatHoursMinutes(l10n, m),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 16,
                                  runSpacing: 6,
                                  children: [
                                    _LegendItem(
                                      color: theme.colorScheme.primary,
                                      label: l10n.analyticsGanttFocusLegend,
                                    ),
                                    _LegendItem(
                                      color: tokens.warningAmberColor,
                                      label: l10n.analyticsGanttWasteLegend,
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: tokens.itemSpacing),

                      // Estimation Accuracy per Project
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.analyticsEstimationTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: tokens.itemSpacing),
                              if (data.estimationAccuracy.isEmpty)
                                Text(
                                  l10n.analyticsEstimationEmpty,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                )
                              else
                                _EstimationAccuracySection(
                                  items: data.estimationAccuracy,
                                ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: tokens.itemSpacing),

                      // Daily Completion Bar Chart
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.analyticsDailyChartTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: tokens.itemSpacing),
                              SizedBox(
                                height: 174,
                                child: _CompletionBarChart(
                                  points: data.dayPoints,
                                  barColor: theme.colorScheme.primary,
                                  offDayColor: tokens.warningAmberColor
                                      .withValues(alpha: 0.45),
                                  trackColor: tokens.subtleSurface,
                                  labelStyle: theme.textTheme.labelSmall
                                      ?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 16,
                                runSpacing: 6,
                                children: [
                                  _LegendItem(
                                    color: theme.colorScheme.primary,
                                    label: l10n.analyticsLegendCompleted,
                                  ),
                                  _LegendItem(
                                    color: tokens.warningAmberColor
                                        .withValues(alpha: 0.5),
                                    label: l10n.analyticsLegendOffDay,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: tokens.itemSpacing),

                      // Time Thieves & Peak Distraction Hour
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.analyticsWasteSectionTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: tokens.itemSpacing * 0.75),
                              if (data.peakDistractionHour != null)
                                Container(
                                  padding: EdgeInsets.all(
                                    tokens.cardPadding * 0.85,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.warningAmberColor
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(
                                      tokens.chipRadius,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.access_time_filled_rounded,
                                        color: tokens.warningAmberColor,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          '${l10n.analyticsPeakHourTitle}: ${l10n.analyticsPeakHourValue(_formatHour(context, data.peakDistractionHour!.hour), data.peakDistractionHour!.totalMinutes)}',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 10),
                              if (data.topWasteReasons.isEmpty)
                                Text(
                                  l10n.analyticsNoWasteData,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                )
                              else
                                for (final item in data.topWasteReasons)
                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            WasteReasonHelper.localizedLabel(
                                              l10n,
                                              item.reason,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          l10n.analyticsMinutesUnit(
                                            item.totalMinutes,
                                          ),
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: tokens.warningAmberColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: tokens.itemSpacing),

                      // Yearly Productivity Heatmap (26 weeks)
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.analyticsYearlyHeatmapTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: tokens.itemSpacing),
                              _YearlyHeatmap(
                                todayDate: todayDate,
                                pointsByDate: heatmapPoints,
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 12,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    l10n.analyticsHeatmapLegendLow,
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  for (final c in _heatmapScaleColors(
                                    tokens,
                                    theme.colorScheme.error,
                                  ))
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
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _LegendItem(
                                    color: tokens.warningAmberColor
                                        .withValues(alpha: 0.35),
                                    label: l10n.analyticsLegendOffDay,
                                  ),
                                ],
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
    );
  }

  List<Color> _heatmapScaleColors(AppDesignTokens tokens, Color errorColor) => [
        errorColor.withValues(alpha: 0.7),
        tokens.warningAmberColor.withValues(alpha: 0.8),
        tokens.successColor.withValues(alpha: 0.65),
        tokens.successColor,
      ];

  String _formatHour(BuildContext context, int hour) {
    final dt = DateTime(2026, 1, 1, hour);
    final locale = Localizations.localeOf(context).languageCode;
    return DateFormat.j(locale).format(dt);
  }

  String _formatHoursMinutes(AppLocalizations l10n, int totalMinutes) {
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    if (h == 0) return l10n.analyticsMinutesUnit(m);
    return l10n.analyticsHoursMinutesUnit(h, m);
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(tokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _CompletionBarChart extends StatelessWidget {
  const _CompletionBarChart({
    required this.points,
    required this.barColor,
    required this.offDayColor,
    required this.trackColor,
    required this.labelStyle,
  });

  final List<AnalyticsDayPoint> points;
  final Color barColor;
  final Color offDayColor;
  final Color trackColor;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final step = points.length > 14 ? (points.length / 7).ceil() : 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CustomPaint(
            painter: _CompletionBarPainter(
              points: points,
              barColor: barColor,
              offDayColor: offDayColor,
              trackColor: trackColor,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        if (points.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < points.length; i++)
                Expanded(
                  child: Text(
                    i % step == 0 || i == points.length - 1
                        ? points[i].date.substring(8)
                        : '',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: labelStyle,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CompletionBarPainter extends CustomPainter {
  const _CompletionBarPainter({
    required this.points,
    required this.barColor,
    required this.offDayColor,
    required this.trackColor,
  });

  final List<AnalyticsDayPoint> points;
  final Color barColor;
  final Color offDayColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final count = points.length;
    final slotWidth = size.width / count;
    final barWidth = (slotWidth * 0.65).clamp(4.0, 28.0);

    final trackPaint = Paint()..color = trackColor;
    final activePaint = Paint()..color = barColor;
    final offPaint = Paint()..color = offDayColor;
    final hatchPaint = Paint()
      ..color = offDayColor.withValues(alpha: 0.9)
      ..strokeWidth = 1.5;

    for (var i = 0; i < count; i++) {
      final p = points[i];
      final x = i * slotWidth + (slotWidth - barWidth) / 2;
      final trackRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, 0, barWidth, size.height),
        const Radius.circular(4),
      );
      canvas.drawRRect(trackRect, trackPaint);

      if (p.isOffDay) {
        final markerHeight = 14.0.clamp(0.0, size.height);
        final rect = Rect.fromLTWH(
          x,
          size.height - markerHeight,
          barWidth,
          markerHeight,
        );
        final markerRRect =
            RRect.fromRectAndRadius(rect, const Radius.circular(4));
        canvas.drawRRect(markerRRect, offPaint);
        canvas.save();
        canvas.clipRRect(markerRRect);
        for (var dx = -markerHeight; dx < barWidth + markerHeight; dx += 5) {
          canvas.drawLine(
            Offset(x + dx, size.height),
            Offset(x + dx + markerHeight, size.height - markerHeight),
            hatchPaint,
          );
        }
        canvas.restore();
        continue;
      }

      final ratio = p.completionRatio.clamp(0.0, 1.0);
      if (ratio > 0) {
        final h = size.height * ratio;
        final barRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, size.height - h, barWidth, h),
          const Radius.circular(4),
        );
        canvas.drawRRect(barRect, activePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CompletionBarPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.barColor != barColor ||
      oldDelegate.offDayColor != offDayColor ||
      oldDelegate.trackColor != trackColor;
}

class _YearlyHeatmap extends StatefulWidget {
  const _YearlyHeatmap({
    required this.todayDate,
    required this.pointsByDate,
  });

  final String todayDate;
  final Map<String, AnalyticsDayPoint> pointsByDate;

  @override
  State<_YearlyHeatmap> createState() => _YearlyHeatmapState();
}

class _YearlyHeatmapState extends State<_YearlyHeatmap> {
  static const double _cellSize = 14.0;
  static const double _cellGap = 4.0;
  static const int _weeks = 26;
  static const int _daysPerWeek = 7;

  String? _selectedInfo;

  void _handleTap(Offset localPosition, String startDate) {
    const pitch = _cellSize + _cellGap;
    final week = (localPosition.dx / pitch).floor();
    final day = (localPosition.dy / pitch).floor();
    if (week < 0 || week >= _weeks || day < 0 || day >= _daysPerWeek) return;
    final date = LogicalDate.addDays(startDate, week * _daysPerWeek + day);
    final point = widget.pointsByDate[date];
    setState(() {
      _selectedInfo = point == null
          ? date
          : '$date · ${point.completedTasks}/${point.totalTasks}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final startDate = LogicalDate.addDays(widget.todayDate, -181);
    const totalWidth = _weeks * (_cellSize + _cellGap) - _cellGap;
    const totalHeight = _daysPerWeek * (_cellSize + _cellGap) - _cellGap;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) => _handleTap(details.localPosition, startDate),
            child: RepaintBoundary(
              child: CustomPaint(
                size: const Size(totalWidth, totalHeight),
                painter: _YearlyHeatmapPainter(
                  startDate: startDate,
                  pointsByDate: widget.pointsByDate,
                  tokens: tokens,
                  errorColor: theme.colorScheme.error,
                ),
              ),
            ),
          ),
        ),
        if (_selectedInfo != null) ...[
          const SizedBox(height: 8),
          Container(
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
        ],
      ],
    );
  }
}

class _YearlyHeatmapPainter extends CustomPainter {
  const _YearlyHeatmapPainter({
    required this.startDate,
    required this.pointsByDate,
    required this.tokens,
    required this.errorColor,
  });

  final String startDate;
  final Map<String, AnalyticsDayPoint> pointsByDate;
  final AppDesignTokens tokens;
  final Color errorColor;

  static const double _cellSize = 14.0;
  static const double _cellGap = 4.0;
  static const int _weeks = 26;
  static const int _daysPerWeek = 7;

  @override
  void paint(Canvas canvas, Size size) {
    const pitch = _cellSize + _cellGap;
    final paint = Paint()..style = PaintingStyle.fill;
    final radius = const Radius.circular(3);

    for (var week = 0; week < _weeks; week++) {
      for (var day = 0; day < _daysPerWeek; day++) {
        final offset = week * _daysPerWeek + day;
        final date = LogicalDate.addDays(startDate, offset);
        final point = pointsByDate[date];
        paint.color = _cellColor(point);
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(week * pitch, day * pitch, _cellSize, _cellSize),
          radius,
        );
        canvas.drawRRect(rect, paint);
      }
    }
  }

  Color _cellColor(AnalyticsDayPoint? point) {
    if (point == null) return tokens.subtleSurface;
    if (point.isOffDay) return tokens.warningAmberColor.withValues(alpha: 0.35);
    if (point.totalTasks == 0) return tokens.subtleSurface;
    final ratio = point.completionRatio;
    if (ratio < 0.35) return errorColor.withValues(alpha: 0.7);
    if (ratio < 0.70) return tokens.warningAmberColor.withValues(alpha: 0.8);
    if (ratio < 0.95) return tokens.successColor.withValues(alpha: 0.65);
    return tokens.successColor;
  }

  @override
  bool shouldRepaint(covariant _YearlyHeatmapPainter oldDelegate) =>
      oldDelegate.startDate != startDate ||
      oldDelegate.pointsByDate != pointsByDate ||
      oldDelegate.errorColor != errorColor ||
      oldDelegate.tokens != tokens;
}

class _ProjectDonutSection extends StatelessWidget {
  const _ProjectDonutSection({
    required this.breakdown,
    required this.totalMinutes,
  });

  final List<ProjectFocusBreakdown> breakdown;
  final int totalMinutes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 420;
        final donut = SizedBox(
          width: 156,
          height: 156,
          child: CustomPaint(
            painter: _DonutChartPainter(
              slices: breakdown,
              trackColor: tokens.subtleSurface,
            ),
            child: Center(
              child: Text(
                l10n.analyticsMinutesUnit(totalMinutes),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        );

        final legend = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in breakdown)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ProjectVisuals.parseColor(item.colorHex),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.projectName ?? l10n.analyticsUnassignedProject,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${l10n.analyticsMinutesUnit(item.focusMinutes)} (${(item.ratio * 100).round()}%)',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );

        if (isNarrow) {
          return Column(
            children: [
              donut,
              const SizedBox(height: 16),
              legend,
            ],
          );
        }

        return Row(
          children: [
            donut,
            const SizedBox(width: 24),
            Expanded(child: legend),
          ],
        );
      },
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  const _DonutChartPainter({
    required this.slices,
    required this.trackColor,
  });

  final List<ProjectFocusBreakdown> slices;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 22.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    var startAngle = -math.pi / 2;
    for (final slice in slices) {
      final sweep = 2 * math.pi * slice.ratio.clamp(0.0, 1.0);
      if (sweep <= 0) continue;
      canvas.drawArc(
        rect,
        startAngle,
        sweep,
        false,
        Paint()
          ..color = ProjectVisuals.parseColor(slice.colorHex)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.slices != slices || oldDelegate.trackColor != trackColor;
}


class _UnifiedGanttSection extends StatelessWidget {
  const _UnifiedGanttSection({
    required this.days,
    required this.formatUnion,
  });

  final List<GanttDaySummary> days;
  final String Function(int minutes) formatUnion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;
    final visible = days.length <= 7 ? days : days.sublist(days.length - 7);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 86, end: 58),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final lbl in const ['00:00', '06:00', '12:00', '18:00', '24:00'])
                  Text(
                    lbl,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        for (final day in visible) ...[
          Row(
            children: [
              SizedBox(
                width: 82,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    day.date.length >= 5 ? day.date.substring(5) : day.date,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SizedBox(
                  height: 18,
                  child: CustomPaint(
                    painter: _GanttDayPainter(
                      day: day,
                      trackColor: tokens.subtleSurface,
                      focusColor: theme.colorScheme.primary,
                      wasteColor: tokens.warningAmberColor,
                      borderColor: tokens.borderColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 56,
                child: Text(
                  formatUnion(day.unionMinutes),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}

class _GanttDayPainter extends CustomPainter {
  const _GanttDayPainter({
    required this.day,
    required this.trackColor,
    required this.focusColor,
    required this.wasteColor,
    required this.borderColor,
  });

  final GanttDaySummary day;
  final Color trackColor;
  final Color focusColor;
  final Color wasteColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bgRRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(6),
    );
    canvas.drawRRect(bgRRect, Paint()..color = trackColor);
    canvas.drawRRect(
      bgRRect,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    void paintBlocks(List<GanttBlock> blocks, Color color, double top, double h) {
      final paint = Paint()..color = color;
      for (final b in blocks) {
        final left = (b.startMinuteOfDay / 1440.0) * size.width;
        final rawW = ((b.endMinuteOfDay - b.startMinuteOfDay) / 1440.0) * size.width;
        final width = math.max(3.0, rawW).clamp(0.0, size.width - left);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(left, top, width, h),
            const Radius.circular(3),
          ),
          paint,
        );
      }
    }

    paintBlocks(day.focusBlocks, focusColor, 2, size.height - 4);
    paintBlocks(day.wasteBlocks, wasteColor.withValues(alpha: 0.85), 5, size.height - 10);
  }

  @override
  bool shouldRepaint(covariant _GanttDayPainter oldDelegate) =>
      oldDelegate.day != day ||
      oldDelegate.focusColor != focusColor ||
      oldDelegate.wasteColor != wasteColor;
}

class _EstimationAccuracySection extends StatelessWidget {
  const _EstimationAccuracySection({required this.items});

  final List<ProjectEstimationAccuracy> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = theme.extension<AppDesignTokens>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Builder(
            builder: (context) {
              final item = items[i];
              final dotColor = ProjectVisuals.parseColor(item.colorHex);
              final ratio = (item.accuracyPercent / 100.0).clamp(0.0, 1.0);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.projectName ?? l10n.todayNoProject,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '${item.accuracyPercent}%',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: item.accuracyPercent >= 75
                                ? tokens.successColor
                                : tokens.warningAmberColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: ratio,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(4),
                    color: dotColor,
                    backgroundColor: tokens.subtleSurface,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.analyticsEstimationDetail(
                      item.estimatedMinutes,
                      item.actualFocusMinutes,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            },
          ),
          if (i < items.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}
