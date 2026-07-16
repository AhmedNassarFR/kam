import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../providers/reports_provider.dart';

/// Donut pie chart representing category expense breakdown with dynamic legends.
class PieChartWidget extends StatelessWidget {
  const PieChartWidget({
    super.key,
    required this.breakdown,
    required this.totalExpense,
  });

  final Map<String, CategorySummary> breakdown;
  final double totalExpense;

  @override
  Widget build(BuildContext context) {
    if (breakdown.isEmpty || totalExpense <= 0) {
      return Container(
        height: 180,
        alignment: Alignment.center,
        child: Text(
          'لا توجد مصروفات لعرضها في الرسم البياني الدائري',
          style: AppTextStyles.bodyMedium.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final sections = breakdown.values.map((summary) {
      final percentage = (summary.amount / totalExpense) * 100;
      final color = Color(summary.color);

      return PieChartSectionData(
        color: color,
        value: summary.amount,
        title: '${percentage.toStringAsFixed(0)}%',
        radius: 30,
        showTitle: true,
        titleStyle: AppTextStyles.labelSmall.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      );
    }).toList();

    return Column(
      children: [
        // ── Donut Chart ─────────────────────────────────────────────────────
        SizedBox(
          height: 180,
          child: Stack(
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 55,
                  sections: sections,
                ),
              ),
              // Center Label inside Donut hole
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'المصروفات',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.format(totalExpense, showSymbol: false),
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      'ج.م',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // ── Custom Legend Row ───────────────────────────────────────────────
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          alignment: WrapAlignment.center,
          children: breakdown.values.map((summary) {
            final color = Color(summary.color);

            // Decode Icon
            final iconCodePoint = int.tryParse(summary.icon);
            final iconData = iconCodePoint != null
                ? IconData(iconCodePoint, fontFamily: 'MaterialIcons')
                : Icons.category_rounded;

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  CurrencyFormatter.format(summary.amount),
                  style: AppTextStyles.labelSmall.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(width: AppSpacing.xs2),
                Text(
                  summary.name,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs2),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    iconData,
                    color: color,
                    size: 10,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}
