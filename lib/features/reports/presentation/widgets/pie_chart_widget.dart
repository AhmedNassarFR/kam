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
    required this.allCategories,
    required this.totalExpense,
  });

  final Map<String, CategorySummary> breakdown;
  final Map<String, CategorySummary> allCategories;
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
        if (allCategories.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isArabic
                          ? 'تحديد فئات التقرير:'
                          : 'Select Report Categories:',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        InkWell(
                          onTap: () => ref
                              .read(reportsFilterProvider.notifier)
                              .selectAllVisibleCategories(),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Text(
                              isArabic ? 'تحديد الكل' : 'Select All',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: context.kam.accent,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '|',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.outlineVariant,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: () => ref
                              .read(reportsFilterProvider.notifier)
                              .deselectAllVisibleCategories(),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Text(
                              isArabic ? 'إلغاء التحديد' : 'Deselect All',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: allCategories.values.map((cat) {
                      final isChosen =
                          filter.visibleCategoryIds == null ||
                          filter.visibleCategoryIds!.contains(cat.categoryId);
                      final color = Color(cat.color);
                      final iconData = IconResolver.fromCodePointString(
                        cat.icon,
                      );

                      return Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.xs),
                        child: FilterChip(
                          avatar: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.2),
                            child: Icon(iconData, color: color, size: 12),
                          ),
                          label: Text(
                            cat.name,
                            style: AppTextStyles.labelSmall.copyWith(
                              fontWeight: isChosen
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isChosen
                                  ? color
                                  : Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          selected: isChosen,
                          selectedColor: color.withValues(alpha: 0.15),
                          checkmarkColor: color,
                          side: BorderSide(
                            color: isChosen
                                ? color
                                : Theme.of(context).colorScheme.outlineVariant,
                            width: isChosen ? 1.5 : 1,
                          ),
                          onSelected: (_) {
                            final allIds = allCategories.keys.toSet();
                            ref
                                .read(reportsFilterProvider.notifier)
                                .toggleVisibleCategory(cat.categoryId, allIds);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

        SizedBox(
          height: 180,
          child: Stack(
            children: [
              RepaintBoundary(
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 3,
                    centerSpaceRadius: 54,
                    sections: sections,
                  ),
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
                Icon(
                  Icons.filter_alt_rounded,
                  size: 14,
                  color: context.kam.accent,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    isArabic
                        ? 'تم تصفية المعاملات حسب هذه الفئة'
                        : 'Transactions filtered by this category',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: context.kam.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => ref
                      .read(reportsFilterProvider.notifier)
                      .setCategory(null),
                  borderRadius: AppRadius.smAll,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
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

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: breakdown.values.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final summary = breakdown.values.elementAt(index);
            final color = Color(summary.color);
            final iconData = IconResolver.fromCodePointString(summary.icon);
            final percentage = totalExpense > 0
                ? (summary.amount / totalExpense) * 100
                : 0.0;
            final isSelected = filter.selectedCategoryId == summary.categoryId;
            final isAggregatedOther = summary.categoryId == 'other_aggregated';

            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isAggregatedOther
                    ? null
                    : () {
                        if (isSelected) {
                          ref
                              .read(reportsFilterProvider.notifier)
                              .setCategory(null);
                        } else {
                          ref
                              .read(reportsFilterProvider.notifier)
                              .setCategory(summary.categoryId);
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
                      color: isSelected
                          ? color
                          : Theme.of(
                              context,
                            ).colorScheme.outlineVariant.withValues(alpha: 0.4),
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
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isSelected) ...[
                                  const SizedBox(width: AppSpacing.xs),
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 13,
                                    color: color,
                                  ),
                                ],
                              ],
                            ),
                          ),

                          // Percentage
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: AppRadius.smAll,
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
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.outlineVariant.withValues(alpha: 0.3),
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
}
