import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasku/core/date_utils.dart';
import 'package:kasku/core/money_format.dart';
import 'package:kasku/features/entry/presentation/entry_flow.dart';
import 'package:kasku/features/insights/domain/chart_axis_ticks.dart';
import 'package:kasku/features/insights/domain/statistics_data.dart';
import 'package:kasku/features/insights/presentation/statistics_skeleton.dart';
import 'package:kasku/features/insights/providers/statistics_provider.dart';
import 'package:kasku/ml/balance_forecaster.dart';
import 'package:kasku/theme/breakpoints.dart';
import 'package:kasku/theme/palette.dart';
import 'package:kasku/theme/spacing.dart';
import 'package:kasku/theme/typography.dart';
import 'package:kasku/features/transactions/presentation/category_presentation.dart';
import 'package:kasku/ui/widgets/app_button.dart';
import 'package:kasku/ui/widgets/empty_state.dart';
import 'package:kasku/ui/widgets/error_state.dart';
import 'package:kasku/ui/widgets/section_heading.dart';
import 'package:kasku/ui/widgets/skeleton/busy_overlay.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(statisticsProvider);
    final phone = MediaQuery.sizeOf(context).width < Breakpoints.phone;

    return data.when(
      loading: () => const StatisticsSkeleton(),
      error: (error, stackTrace) => ErrorState(
        error: error,
        onRetry: () => ref.invalidate(statisticsProvider),
      ),
      data: (statistics) => BusyOverlay(
        loading: data.isLoading,
        skeleton: const StatisticsSkeleton(),
        child: _content(context, statistics, phone),
      ),
    );
  }

  Widget _content(BuildContext context, StatisticsData data, bool phone) =>
      SingleChildScrollView(
        padding: EdgeInsets.all(phone ? Spacing.pagePhone : Spacing.pageTablet),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(child: SectionHeading(title: 'STATISTIK')),
                if (!phone)
                  AppButton(
                    label: 'CATAT',
                    variant: AppButtonVariant.solid,
                    leadingIcon: LucideIcons.plus,
                    onPressed: () => showEntryPanel(context),
                  ),
              ],
            ),
            const SizedBox(height: Spacing.sectionGap),
            if (!data.hasTransactions)
              const EmptyState(
                title: 'BELUM ADA CATATAN',
                icon: LucideIcons.chartNoAxesColumnIncreasing,
              )
            else
              _charts(data, phone),
          ],
        ),
      );

  Widget _charts(StatisticsData data, bool phone) {
    final ticks = calculateChartAxisTicks(
      dataMaximumRp: data.maximumAmountRp,
      allowanceRp: data.monthlyAllowanceRp,
    );
    final first = _ChartCell(
      title: 'PENGELUARAN PER KATEGORI',
      height: phone ? Spacing.chartHeightPhone : Spacing.chartHeightTablet,
      border: Border(
        top: const BorderSide(color: Palette.line),
        left: const BorderSide(color: Palette.line),
        right: phone ? const BorderSide(color: Palette.line) : BorderSide.none,
        bottom: phone ? const BorderSide(color: Palette.line) : BorderSide.none,
      ),
      child: _categoryChart(data, ticks),
    );
    final second = _ChartCell(
      title: 'KUMULATIF & PROYEKSI',
      height: phone ? Spacing.chartHeightPhone : Spacing.chartHeightTablet,
      border: Border(
        top: const BorderSide(color: Palette.line),
        left: phone ? const BorderSide(color: Palette.line) : BorderSide.none,
        right: const BorderSide(color: Palette.line),
        bottom: const BorderSide(color: Palette.line),
      ),
      child: _cumulativeChart(data, ticks, phone),
    );

    if (phone) return Column(children: [first, second]);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        Expanded(child: second),
      ],
    );
  }

  Widget _categoryChart(StatisticsData data, ChartAxisTicks ticks) => BarChart(
    BarChartData(
      maxY: ticks.maximumRp.toDouble(),
      minY: 0,
      barGroups: [
        for (var index = 0; index < data.categorySpending.length; index++)
          BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: data.categorySpending[index].amountRp.toDouble(),
                width: Spacing.chartBarWidth,
                color: Palette.accent,
                borderRadius: BorderRadius.zero,
              ),
            ],
          ),
      ],
      barTouchData: BarTouchData(enabled: false),
      gridData: FlGridData(
        drawVerticalLine: false,
        horizontalInterval: ticks.intervalRp.toDouble(),
        getDrawingHorizontalLine: (_) =>
            FlLine(color: Palette.line, strokeWidth: Spacing.hairline),
      ),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: ticks.intervalRp.toDouble(),
            reservedSize: Spacing.chartAxisWidth,
            getTitlesWidget: (value, meta) =>
                _axisLabel(formatRupiahCompact(value.round()), meta: meta),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: Spacing.chartAxisHeight,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index < 0 || index >= data.categorySpending.length) {
                return const SizedBox.shrink();
              }
              return _axisLabel(
                _shortCategory(data.categorySpending[index]),
                meta: meta,
              );
            },
          ),
        ),
      ),
    ),
  );

  Widget _cumulativeChart(
    StatisticsData data,
    ChartAxisTicks ticks,
    bool phone,
  ) {
    final xAxisLabelLimit = phone
        ? Spacing.chartPhoneXAxisLabelLimit
        : Spacing.chartTabletXAxisLabelLimit;
    final actualSpots = [
      for (final point in data.cumulativeSpending)
        FlSpot(point.dayIndex.toDouble(), point.amountRp.toDouble()),
    ];
    if (actualSpots.length == 1) {
      actualSpots.add(FlSpot(1, actualSpots.first.y));
    }

    final projectedSpots = [
      for (final point in data.projectedSpending)
        FlSpot(point.dayIndex.toDouble(), point.amountRp.toDouble()),
    ];
    final runOutDate = data.runOutDate;
    final runOutIndex = runOutDate == null
        ? null
        : DateTime(
            runOutDate.year,
            runOutDate.month,
            runOutDate.day,
          ).difference(data.cycleStart).inDays.toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final plotWidth = math.max(
                1,
                constraints.maxWidth -
                    Spacing.chartAxisWidth -
                    Spacing.controlGap * 2,
              );
              final minimumLabelGap = MediaQuery.textScalerOf(context)
                  .scale(Spacing.chartXAxisMinimumLabelWidth);
              final intervalForLabelWidth =
                  (data.maximumDayIndex * minimumLabelGap / plotWidth).ceil();
              final intervalForLabelCount =
                  (data.maximumDayIndex / (xAxisLabelLimit - 1)).ceil();
              final xAxisInterval = math
                  .max(
                    math.max(1, intervalForLabelWidth),
                    intervalForLabelCount,
                  )
                  .toDouble();

              return LineChart(
                LineChartData(
                  minX: 0,
                  maxX: data.maximumDayIndex.toDouble(),
                  minY: 0,
                  maxY: ticks.maximumRp.toDouble(),
                  lineBarsData: [
                    LineChartBarData(
                      spots: actualSpots,
                      isCurved: false,
                      color: Palette.accent,
                      barWidth: Spacing.hairline,
                      dotData: const FlDotData(show: false),
                    ),
                    if (projectedSpots.length > 1)
                      LineChartBarData(
                        spots: projectedSpots,
                        isCurved: false,
                        color: Palette.muted,
                        barWidth: Spacing.hairline,
                        dashArray: const [
                          Spacing.chartDashLength,
                          Spacing.chartDashLength,
                        ],
                        dotData: const FlDotData(show: false),
                      ),
                  ],
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: data.monthlyAllowanceRp.toDouble(),
                        color: Palette.faint,
                        strokeWidth: Spacing.hairline,
                      ),
                    ],
                    verticalLines: runOutIndex == null
                        ? const []
                        : [
                            VerticalLine(
                              x: runOutIndex,
                              color: _statusColor(data.forecastStatus),
                              strokeWidth: Spacing.hairline,
                              dashArray: const [
                                Spacing.chartDashLength,
                                Spacing.chartDashLength,
                              ],
                            ),
                          ],
                  ),
                  gridData: FlGridData(
                    horizontalInterval: ticks.intervalRp.toDouble(),
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: Palette.line,
                      strokeWidth: Spacing.hairline,
                    ),
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  lineTouchData: LineTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: ticks.intervalRp.toDouble(),
                        reservedSize: Spacing.chartAxisWidth,
                        getTitlesWidget: (value, meta) => _axisLabel(
                          formatRupiahCompact(value.round()),
                          meta: meta,
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: xAxisInterval,
                        reservedSize: Spacing.chartAxisHeight,
                        minIncluded: false,
                        maxIncluded: false,
                        getTitlesWidget: (value, meta) {
                          final dayIndex = value.toInt();
                          if (dayIndex < 0 || dayIndex > data.maximumDayIndex) {
                            return const SizedBox.shrink();
                          }
                          return _axisLabel(
                            formatShortDate(
                              data.cycleStart.add(Duration(days: dayIndex)),
                            ),
                            meta: meta,
                            fitInside: true,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (data.forecastStatus == ForecastStatus.insufficient)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.controlGap),
            child: Text(
              'CATAT PENGELUARAN DI 3 HARI BERBEDA',
              style: AppTypography.label(color: Palette.muted),
            ),
          ),
      ],
    );
  }

  Widget _axisLabel(
    String text, {
    required TitleMeta meta,
    bool fitInside = false,
  }) => SideTitleWidget(
    meta: meta,
    space: Spacing.controlGap,
    fitInside: fitInside
        ? SideTitleFitInsideData.fromTitleMeta(
            meta,
            distanceFromEdge: Spacing.controlGap,
          )
        : SideTitleFitInsideData.disable(),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.mono(
        size: Spacing.fontMonoTag,
        color: Palette.muted,
      ),
    ),
  );

  String _shortCategory(CategorySpending spending) {
    final label = spending.category.label;
    return label.length <= 3 ? label : label.substring(0, 3);
  }

  Color _statusColor(ForecastStatus status) => switch (status) {
    ForecastStatus.safe => Palette.green,
    ForecastStatus.warning => Palette.amber,
    ForecastStatus.danger => Palette.red,
    ForecastStatus.insufficient => Palette.accent,
  };
}

class _ChartCell extends StatelessWidget {
  const _ChartCell({
    required this.title,
    required this.height,
    required this.border,
    required this.child,
  });

  final String title;
  final double height;
  final Border border;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(
      MediaQuery.sizeOf(context).width < Breakpoints.phone
          ? Spacing.cellPhone
          : Spacing.cellTablet,
    ),
    decoration: BoxDecoration(border: border),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: AppTypography.label()),
        const SizedBox(height: Spacing.sectionGap),
        SizedBox(height: height, child: child),
      ],
    ),
  );
}
