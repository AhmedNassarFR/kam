import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/spacing.dart';
import '../providers/reports_provider.dart';

/// Grouped bar chart rendering daily/weekly Income vs Expense bars using fl_chart.
class BarChartWidget extends StatelessWidget {
  const BarChartWidget({super.key, required this.timelineData});

  final List<TimelineDataPoint> timelineData;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    if (timelineData.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: Text(
          localizations.noExpensesForChart,
          style: AppTextStyles.bodyMedium.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final dataPoints = timelineData.length > 7
        ? timelineData.sublist(timelineData.length - 7)
        : timelineData;

    final barGroups = List.generate(dataPoints.length, (index) {
      final pt = dataPoints[index];
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: pt.expense,
            color: AppColors.expense,
            width: 8,
            borderRadius: const BorderRadius.all(Radius.circular(4)),
          ),
          BarChartRodData(
            toY: pt.income,
            color: AppColors.income,
            width: 8,
            borderRadius: const BorderRadius.all(Radius.circular(4)),
          ),
        ],
      );
    });

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLegendItem(
              context,
              localizations.expenses,
              AppColors.expense,
            ),
            const SizedBox(width: AppSpacing.xl),
            _buildLegendItem(context, localizations.income, AppColors.income),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        SizedBox(
          height: 220,
          child: RepaintBoundary(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: _calculateMaxY(dataPoints),
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) =>
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final isIncome = rodIndex == 1;
                      return BarTooltipItem(
                        '${isIncome ? localizations.income : localizations.expense}\n${rod.toY.toStringAsFixed(1)} ${localizations.currencySymbol}',
                        AppTextStyles.labelSmall.copyWith(
                          color: isIncome
                              ? AppColors.income
                              : AppColors.expense,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= dataPoints.length) {
                          return const SizedBox.shrink();
                        }
                        final date = dataPoints[idx].date;
                        final label = DateFormat('dd/MM').format(date);
                        return SideTitleWidget(
                          meta: meta,
                          space: 8,
                          child: Text(
                            label,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                              fontSize: 10,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: barGroups,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(BuildContext context, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ],
    );
  }

  double _calculateMaxY(List<TimelineDataPoint> points) {
    double max = 100.0;
    for (final pt in points) {
      if (pt.income > max) max = pt.income;
      if (pt.expense > max) max = pt.expense;
    }
    return max * 1.15;
  }
}
