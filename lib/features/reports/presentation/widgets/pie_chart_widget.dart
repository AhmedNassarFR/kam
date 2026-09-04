import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/utils/icon_resolver.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../providers/reports_provider.dart';

/// Donut pie chart representing category expense breakdown with customizable
/// Top-N grouping, interactive category selection, and detailed progress breakdown.
class PieChartWidget extends ConsumerWidget {
  const PieChartWidget({
    super.key,
    required this.breakdown,
    required this.totalExpense,
  });

  final Map<String, CategorySummary> breakdown;
  final double totalExpense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final filter = ref.watch(reportsFilterProvider);

    if (breakdown.isEmpty || totalExpense <= 0) {
      return Container(
        height: 180,
        alignment: Alignment.center,
        child: Text(
          localizations.noExpensesForChart,
          style: AppTextStyles.bodyMedium.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final sections = breakdown.values.map((summary) {
      final percentage = (summary.amount / totalExpense) * 100;
      final color = Color(summary.color);
      final isSelected = filter.selectedCategoryId == summary.categoryId;

      return PieChartSectionData(
        color: color,
        value: summary.amount,
        title: '${percentage.toStringAsFixed(0)}%',
        radius: isSelected ? 36 : 30,
        showTitle: true,
        titleStyle: AppTextStyles.labelSmall.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: isSelected ? 12 : 10,
        ),
      );
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Top N Aggregation Pill Selector ───────────────────────────────
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'عرض الفئات:' : 'Show Categories:',
                style: AppTextStyles.labelSmall.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildTopNPill(context, ref, count: 2, label: isArabic ? 'أعلى 2' : 'Top 2', current: filter.topCategoriesCount),
                    const SizedBox(width: AppSpacing.xs),
                    _buildTopNPill(context, ref, count: 3, label: isArabic ? 'أعلى 3' : 'Top 3', current: filter.topCategoriesCount),
                    const SizedBox(width: AppSpacing.xs),
                    _buildTopNPill(context, ref, count: 4, label: isArabic ? 'أعلى 4' : 'Top 4', current: filter.topCategoriesCount),
                    const SizedBox(width: AppSpacing.xs),
                    _buildTopNPill(context, ref, count: 5, label: isArabic ? 'أعلى 5' : 'Top 5', current: filter.topCategoriesCount),
                    const SizedBox(width: AppSpacing.xs),
                    _buildTopNPill(context, ref, count: 0, label: isArabic ? 'الكل' : 'All', current: filter.topCategoriesCount),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Donut Chart ───────────────────────────────────────────────────
        SizedBox(
          height: 180,
          child: Stack(
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 54,
                  sections: sections,
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      localizations.expenses,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.format(totalExpense, showSymbol: false),
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    Text(
                      localizations.currencySymbol,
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
        const SizedBox(height: AppSpacing.lg),

        // Active Category Filter Indicator (if any)
        if (filter.selectedCategoryId != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                Icon(Icons.filter_alt_rounded, size: 14, color: AppColors.primary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    isArabic
                        ? 'تم تصفية المعاملات حسب هذه الفئة'
                        : 'Transactions filtered by this category',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => ref.read(reportsFilterProvider.notifier).setCategory(null),
                  borderRadius: AppRadius.categoryBadge,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Text(
                      isArabic ? 'إلغاء التصفية' : 'Clear',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

        // ── Informational Category List ────────────────────────────────────
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: breakdown.values.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final summary = breakdown.values.elementAt(index);
            final color = Color(summary.color);
            final iconData = IconResolver.fromCodePointString(summary.icon);
            final percentage = totalExpense > 0 ? (summary.amount / totalExpense) * 100 : 0.0;
            final isSelected = filter.selectedCategoryId == summary.categoryId;
            final isAggregatedOther = summary.categoryId == 'other_aggregated';

            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isAggregatedOther
                    ? null
                    : () {
                        if (isSelected) {
                          ref.read(reportsFilterProvider.notifier).setCategory(null);
                        } else {
                          ref.read(reportsFilterProvider.notifier).setCategory(summary.categoryId);
                        }
                      },
                borderRadius: AppRadius.card,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs2 + 2,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? color.withValues(alpha: 0.12)
                        : Theme.of(context).colorScheme.surfaceContainerLowest,
                    borderRadius: AppRadius.card,
                    border: Border.all(
                      color: isSelected ? color : Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.4),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          // Leading Icon
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(iconData, color: color, size: 14),
                          ),
                          const SizedBox(width: AppSpacing.sm),

                          // Name
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    summary.name,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isSelected) ...[
                                  const SizedBox(width: AppSpacing.xs),
                                  Icon(Icons.check_circle_rounded, size: 13, color: color),
                                ],
                              ],
                            ),
                          ),

                          // Percentage
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: AppRadius.categoryBadge,
                            ),
                            child: Text(
                              '${percentage.toStringAsFixed(1)}%',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: color,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),

                          // Amount
                          Text(
                            CurrencyFormatter.format(summary.amount),
                            style: AppTextStyles.labelSmall.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            textDirection: TextDirection.ltr,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: (percentage / 100).clamp(0.0, 1.0),
                          minHeight: 4,
                          backgroundColor: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTopNPill(
    BuildContext context,
    WidgetRef ref, {
    required int count,
    required String label,
    required int current,
  }) {
    final isSelected = current == count;
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () {
        ref.read(reportsFilterProvider.notifier).setTopCategoriesCount(count);
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: isSelected ? Colors.white : colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
