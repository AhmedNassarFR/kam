import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/icon_resolver.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/router/app_router.dart';
import '../../../home/presentation/widgets/transaction_tile.dart';
import '../providers/reports_provider.dart';
import '../widgets/pie_chart_widget.dart';
import '../widgets/bar_chart_widget.dart';
import '../widgets/export_bottom_sheet.dart';

/// Fully-featured reporting screen for KAM.
/// Shows filter ranges, aggregated metrics, donut & bar charts, and transaction log lists.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _chartTabController;
  final TextEditingController _searchController = TextEditingController();
  int _selectedChartTab = 0;

  @override
  void initState() {
    super.initState();
    _chartTabController = TabController(length: 2, vsync: this);
    _chartTabController.addListener(() {
      if (!_chartTabController.indexIsChanging &&
          _chartTabController.index != _selectedChartTab) {
        setState(() {
          _selectedChartTab = _chartTabController.index;
        });
      }
    });
  }

  @override
  void dispose() {
    _chartTabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _selectCustomDateRange(BuildContext context) async {
    final pickedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: Localizations.localeOf(context),
    );

    if (pickedRange != null) {
      ref.read(reportsFilterProvider.notifier).setCustomDates(
            pickedRange.start,
            pickedRange.end,
          );
    }
  }

  void _showCategoryFilterPicker(
    BuildContext context,
    WidgetRef ref,
    Map<String, CategorySummary> categories,
  ) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final currentSelected = ref.read(reportsFilterProvider).selectedCategoryId;

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  isArabic ? 'تصفية حسب الفئة' : 'Filter by Category',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                ListTile(
                  leading: const Icon(Icons.all_inclusive_rounded),
                  title: Text(isArabic ? 'جميع الفئات' : 'All Categories'),
                  selected: currentSelected == null,
                  trailing: currentSelected == null
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    ref.read(reportsFilterProvider.notifier).setCategory(null);
                    Navigator.pop(ctx);
                  },
                ),
                const Divider(),
                if (categories.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text(
                      isArabic
                          ? 'لا توجد فئات متاحة في الفترة المحددة'
                          : 'No categories available for selected range',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.45,
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      children: categories.values.map((summary) {
                        final isSel = currentSelected == summary.categoryId;
                        final color = Color(summary.color);
                        final iconData =
                            IconResolver.fromCodePointString(summary.icon);

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.15),
                            child: Icon(iconData, color: color, size: 18),
                          ),
                          title: Text(summary.name),
                          subtitle: Text(
                            CurrencyFormatter.format(summary.amount),
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.start,
                          ),
                          selected: isSel,
                          trailing: isSel
                              ? Icon(Icons.check, color: color)
                              : null,
                          onTap: () {
                            ref
                                .read(reportsFilterProvider.notifier)
                                .setCategory(summary.categoryId);
                            Navigator.pop(ctx);
                          },
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final currentLocale = Localizations.localeOf(context).languageCode;
    final filter = ref.watch(reportsFilterProvider);
    final reportsState = ref.watch(reportsStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.reportsAndStatistics),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_rounded),
            onPressed: () {
              if (reportsState.transactions.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(localizations.noTransactionsToExport),
                    backgroundColor: AppColors.warning,
                  ),
                );
                return;
              }
              showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                isScrollControlled: true,
                builder: (context) => ExportBottomSheet(
                  transactions: reportsState.transactions,
                ),
              );
            },
          ),
        ],
      ),
      body: reportsState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: CustomScrollView(
                slivers: [
                  // ── Time Filter Chip Row ──────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md,
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            FilterChip(
                              label: Text(localizations.daily),
                              selected: filter.timeRange == ReportsTimeRange.today,
                              onSelected: (_) => ref
                                  .read(reportsFilterProvider.notifier)
                                  .setTimeRange(ReportsTimeRange.today),
                            ),
                            const SizedBox(width: AppSpacing.sm),

                            FilterChip(
                              label: Text(localizations.weekly),
                              selected: filter.timeRange == ReportsTimeRange.weekly,
                              onSelected: (_) => ref
                                  .read(reportsFilterProvider.notifier)
                                  .setTimeRange(ReportsTimeRange.weekly),
                            ),
                            const SizedBox(width: AppSpacing.sm),

                            FilterChip(
                              label: Text(localizations.monthly),
                              selected: filter.timeRange == ReportsTimeRange.monthly,
                              onSelected: (_) => ref
                                  .read(reportsFilterProvider.notifier)
                                  .setTimeRange(ReportsTimeRange.monthly),
                            ),
                            const SizedBox(width: AppSpacing.sm),

                            // Customizable 2 Months Range
                            FilterChip(
                              label: Text(isArabic ? 'آخر شهرين' : 'Last 2 Months'),
                              selected: filter.timeRange == ReportsTimeRange.lastTwoMonths,
                              onSelected: (_) => ref
                                  .read(reportsFilterProvider.notifier)
                                  .setTimeRange(ReportsTimeRange.lastTwoMonths),
                            ),
                            const SizedBox(width: AppSpacing.sm),

                            // Customizable 3 Months Range
                            FilterChip(
                              label: Text(isArabic ? 'آخر 3 أشهر' : 'Last 3 Months'),
                              selected: filter.timeRange == ReportsTimeRange.lastThreeMonths,
                              onSelected: (_) => ref
                                  .read(reportsFilterProvider.notifier)
                                  .setTimeRange(ReportsTimeRange.lastThreeMonths),
                            ),
                            const SizedBox(width: AppSpacing.sm),

                            FilterChip(
                              label: Text(localizations.yearly),
                              selected: filter.timeRange == ReportsTimeRange.yearly,
                              onSelected: (_) => ref
                                  .read(reportsFilterProvider.notifier)
                                  .setTimeRange(ReportsTimeRange.yearly),
                            ),
                            const SizedBox(width: AppSpacing.sm),

                            FilterChip(
                              label: Text(
                                filter.timeRange == ReportsTimeRange.custom &&
                                        filter.customStartDate != null
                                    ? '${DateFormatter.formatDate(filter.customStartDate!, locale: currentLocale)} - ${DateFormatter.formatDate(filter.customEndDate!, locale: currentLocale)}'
                                    : localizations.customDateRange,
                              ),
                              selected: filter.timeRange == ReportsTimeRange.custom,
                              onSelected: (_) => _selectCustomDateRange(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ── Aggregated Stats Row ────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: AppCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                // Expenses Summary
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        localizations.totalExpenses,
                                        style: AppTextStyles.labelMedium.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        CurrencyFormatter.format(
                                            reportsState.totalExpense),
                                        style: AppTextStyles.titleMedium.copyWith(
                                          color: AppColors.expense,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textDirection: TextDirection.ltr,
                                      ),
                                    ],
                                  ),
                                ),

                                Container(
                                  width: 1,
                                  height: 40,
                                  color: Theme.of(context).colorScheme.outlineVariant,
                                ),

                                // Income Summary
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        localizations.totalIncomeReport,
                                        style: AppTextStyles.labelMedium.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        CurrencyFormatter.format(
                                            reportsState.totalIncome),
                                        style: AppTextStyles.titleMedium.copyWith(
                                          color: AppColors.income,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textDirection: TextDirection.ltr,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: AppSpacing.lg),

                            // Balance Display
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  CurrencyFormatter.formatSigned(reportsState.balance),
                                  style: AppTextStyles.titleLarge.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: reportsState.balance >= 0
                                        ? AppColors.income
                                        : AppColors.expense,
                                  ),
                                  textDirection: TextDirection.ltr,
                                ),
                                Text(
                                  localizations.netSavings,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ── Informational Insights Cards Row ────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          // Daily Average Spending
                          Expanded(
                            child: AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.md,
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.today_rounded,
                                    size: 20,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    CurrencyFormatter.format(
                                      reportsState.dailyAverageExpense,
                                      showSymbol: false,
                                    ),
                                    style: AppTextStyles.titleSmall.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    isArabic ? 'معدل يومي' : 'Daily Avg',
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),

                          // Top Expense Category
                          Expanded(
                            child: AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.md,
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.pie_chart_outline_rounded,
                                    size: 20,
                                    color: AppColors.expense,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    reportsState.topCategoryName ??
                                        (isArabic ? 'لا توجد' : 'None'),
                                    style: AppTextStyles.titleSmall.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    reportsState.topCategoryPercentage > 0
                                        ? '${reportsState.topCategoryPercentage.toStringAsFixed(0)}% من الصرف'
                                        : (isArabic ? 'أعلى فئة' : 'Top Category'),
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                      fontSize: 10,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),

                          // Savings Rate
                          Expanded(
                            child: AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.md,
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.savings_outlined,
                                    size: 20,
                                    color: reportsState.savingsRate >= 0
                                        ? AppColors.income
                                        : AppColors.expense,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${reportsState.savingsRate >= 0 ? '+' : ''}${reportsState.savingsRate.toStringAsFixed(0)}%',
                                    style: AppTextStyles.titleSmall.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: reportsState.savingsRate >= 0
                                          ? AppColors.income
                                          : AppColors.expense,
                                    ),
                                    maxLines: 1,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    isArabic ? 'نسبة الادخار' : 'Savings Rate',
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Chart Tab Bar ──────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerLow,
                          borderRadius: AppRadius.card,
                        ),
                        child: TabBar(
                          controller: _chartTabController,
                          indicatorColor: AppColors.primary,
                          labelColor: Theme.of(context).colorScheme.onSurface,
                          unselectedLabelColor:
                              Theme.of(context).colorScheme.onSurfaceVariant,
                          onTap: (index) {
                            setState(() {
                              _selectedChartTab = index;
                            });
                          },
                          tabs: [
                            Tab(text: localizations.categoryDistribution),
                            Tab(text: localizations.activityChart),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ── Chart Views Panel ──────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: AppCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: _selectedChartTab == 0
                            ? PieChartWidget(
                                breakdown: reportsState.categoryBreakdown,
                                allCategories: reportsState.allCategoriesBreakdown,
                                totalExpense: reportsState.totalExpense,
                              )
                            : SizedBox(
                                height: 260,
                                child: BarChartWidget(
                                  timelineData: reportsState.timelineData,
                                ),
                              ),
                      ),
                    ),
                  ),

                  // ── Filters & Search Header ────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: AppSpacing.lg,
                        right: AppSpacing.lg,
                        top: AppSpacing.xl2,
                        bottom: AppSpacing.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            localizations.transactionsAndDetails,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Search TextField
                          AppTextField(
                            controller: _searchController,
                            hint: localizations.searchHint,
                            prefixIcon: Icons.search_rounded,
                            onChanged: (val) => ref
                                .read(reportsFilterProvider.notifier)
                                .setSearchQuery(val),
                          ),
                          const SizedBox(height: AppSpacing.sm),

                          // Horizontally Scrollable Smooth Filter Bar (Fixes cramping!)
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                // Type Filters (الكل / مصروفات / دخل)
                                ChoiceChip(
                                  label: Text(localizations.all),
                                  selected: filter.kind == null,
                                  onSelected: (selected) {
                                    if (selected) {
                                      ref
                                          .read(reportsFilterProvider.notifier)
                                          .setKind(null);
                                    }
                                  },
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                ChoiceChip(
                                  label: Text(localizations.expensesFilter),
                                  selected: filter.kind == TransactionKind.expense,
                                  onSelected: (selected) {
                                    ref
                                        .read(reportsFilterProvider.notifier)
                                        .setKind(selected
                                            ? TransactionKind.expense
                                            : null);
                                  },
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                ChoiceChip(
                                  label: Text(localizations.incomeFilter),
                                  selected: filter.kind == TransactionKind.income,
                                  onSelected: (selected) {
                                    ref
                                        .read(reportsFilterProvider.notifier)
                                        .setKind(selected
                                            ? TransactionKind.income
                                            : null);
                                  },
                                ),
                                const SizedBox(width: AppSpacing.md),

                                // Separator
                                Container(
                                  width: 1,
                                  height: 24,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .outlineVariant,
                                ),
                                const SizedBox(width: AppSpacing.md),

                                // Category Filter Chip
                                FilterChip(
                                  avatar: Icon(
                                    filter.selectedCategoryId != null
                                        ? Icons.category_rounded
                                        : Icons.filter_list_rounded,
                                    size: 16,
                                  ),
                                  label: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        filter.selectedCategoryId != null
                                            ? (reportsState.allCategoriesBreakdown[
                                                        filter.selectedCategoryId]
                                                    ?.name ??
                                                (isArabic
                                                    ? 'فئة محددة'
                                                    : 'Filtered Category'))
                                            : (isArabic
                                                ? 'كل الفئات'
                                                : 'All Categories'),
                                        style: AppTextStyles.labelSmall,
                                      ),
                                      if (filter.selectedCategoryId != null) ...[
                                        const SizedBox(width: 4),
                                        const Icon(Icons.close_rounded, size: 14),
                                      ] else ...[
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.arrow_drop_down_rounded,
                                          size: 18,
                                        ),
                                      ],
                                    ],
                                  ),
                                  selected: filter.selectedCategoryId != null,
                                  onSelected: (_) {
                                    if (filter.selectedCategoryId != null) {
                                      ref
                                          .read(reportsFilterProvider.notifier)
                                          .setCategory(null);
                                    } else {
                                      _showCategoryFilterPicker(
                                        context,
                                        ref,
                                        reportsState.allCategoriesBreakdown,
                                      );
                                    }
                                  },
                                ),
                                const SizedBox(width: AppSpacing.md),

                                // Separator
                                Container(
                                  width: 1,
                                  height: 24,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .outlineVariant,
                                ),
                                const SizedBox(width: AppSpacing.md),

                                // Sort Criterion Chip
                                ChoiceChip(
                                  avatar: Icon(
                                    filter.sortByAmount
                                        ? Icons.attach_money_rounded
                                        : Icons.calendar_today_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    filter.sortByAmount
                                        ? localizations.sortByAmount
                                        : localizations.sortByDate,
                                    style: AppTextStyles.labelSmall,
                                  ),
                                  selected: true,
                                  onSelected: (_) => ref
                                      .read(reportsFilterProvider.notifier)
                                      .toggleSortCriterion(),
                                ),
                                const SizedBox(width: AppSpacing.xs),

                                // Sort Direction ActionChip
                                ActionChip(
                                  avatar: Icon(
                                    filter.sortAscending
                                        ? Icons.arrow_upward_rounded
                                        : Icons.arrow_downward_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    filter.sortAscending
                                        ? (isArabic ? 'تصاعدي' : 'Ascending')
                                        : (isArabic ? 'تنازلي' : 'Descending'),
                                    style: AppTextStyles.labelSmall,
                                  ),
                                  onPressed: () => ref
                                      .read(reportsFilterProvider.notifier)
                                      .toggleSortOrder(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Listing Filtered Transactions ─────────────────────────
                  reportsState.transactions.isEmpty
                      ? SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xl),
                              child: Text(localizations.noMatchingTransactions),
                            ),
                          ),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.sm,
                          ),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final tx = reportsState.transactions[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                  child: AppCard(
                                    padding: EdgeInsets.zero,
                                    child: TransactionTile(
                                      transaction: tx,
                                      onTap: () => context.push(
                                        AppRoutes.editTransaction,
                                        extra: tx.id,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              childCount: reportsState.transactions.length,
                            ),
                          ),
                        ),
                ],
              ),
            ),
    );
  }
}

