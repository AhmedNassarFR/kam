import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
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

  @override
  void initState() {
    super.initState();
    _chartTabController = TabController(length: 2, vsync: this);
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
      locale: const Locale('ar'),
    );

    if (pickedRange != null) {
      ref.read(reportsFilterProvider.notifier).setCustomDates(
            pickedRange.start,
            pickedRange.end,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(reportsFilterProvider);
    final reportsState = ref.watch(reportsStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('التقارير والإحصائيات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_rounded),
            onPressed: () {
              if (reportsState.transactions.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('لا توجد معاملات لتصديرها'),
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
                        reverse: true, // RTL flow
                        child: Row(
                          children: [
                            // Custom Date range selector chip
                            FilterChip(
                              label: Text(
                                filter.timeRange == ReportsTimeRange.custom &&
                                        filter.customStartDate != null
                                    ? '${DateFormatter.formatDate(filter.customStartDate!, locale: 'ar')} - ${DateFormatter.formatDate(filter.customEndDate!, locale: 'ar')}'
                                    : 'مخصص 📅',
                              ),
                              selected: filter.timeRange == ReportsTimeRange.custom,
                              onSelected: (_) => _selectCustomDateRange(context),
                            ),
                            const SizedBox(width: AppSpacing.sm),

                            FilterChip(
                              label: const Text('سنوي'),
                              selected: filter.timeRange == ReportsTimeRange.yearly,
                              onSelected: (_) => ref
                                  .read(reportsFilterProvider.notifier)
                                  .setTimeRange(ReportsTimeRange.yearly),
                            ),
                            const SizedBox(width: AppSpacing.sm),

                            FilterChip(
                              label: const Text('شهري'),
                              selected: filter.timeRange == ReportsTimeRange.monthly,
                              onSelected: (_) => ref
                                  .read(reportsFilterProvider.notifier)
                                  .setTimeRange(ReportsTimeRange.monthly),
                            ),
                            const SizedBox(width: AppSpacing.sm),

                            FilterChip(
                              label: const Text('أسبوعي'),
                              selected: filter.timeRange == ReportsTimeRange.weekly,
                              onSelected: (_) => ref
                                  .read(reportsFilterProvider.notifier)
                                  .setTimeRange(ReportsTimeRange.weekly),
                            ),
                            const SizedBox(width: AppSpacing.sm),

                            FilterChip(
                              label: const Text('يومي'),
                              selected: filter.timeRange == ReportsTimeRange.today,
                              onSelected: (_) => ref
                                  .read(reportsFilterProvider.notifier)
                                  .setTimeRange(ReportsTimeRange.today),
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
                                        'إجمالي المصروفات',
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
                                        textDirection: TextDirection.rtl,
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
                                        'إجمالي الدخل',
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
                                        textDirection: TextDirection.rtl,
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
                                  textDirection: TextDirection.rtl,
                                ),
                                Text(
                                  'صافي التوفير بالفترة',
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

                  // ── Chart Tab Bar ──────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.lg,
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
                          tabs: const [
                            Tab(text: 'التصنيفات الدائرية'),
                            Tab(text: 'النشاط والأعمدة'),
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
                        child: SizedBox(
                          height: 280,
                          child: TabBarView(
                            controller: _chartTabController,
                            children: [
                              PieChartWidget(
                                breakdown: reportsState.categoryBreakdown,
                                totalExpense: reportsState.totalExpense,
                              ),
                              BarChartWidget(
                                timelineData: reportsState.timelineData,
                              ),
                            ],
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
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'المعاملات والتفاصيل',
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Search TextField
                          AppTextField(
                            controller: _searchController,
                            hint: 'ابحث عن وصف أو قيمة المعاملة...',
                            prefixIcon: Icons.search_rounded,
                            onChanged: (val) => ref
                                .read(reportsFilterProvider.notifier)
                                .setSearchQuery(val),
                          ),
                          const SizedBox(height: AppSpacing.sm),

                          // Sort Action Bar
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Left: Action icons to toggle sort criteria
                              Row(
                                children: [
                                  // Asc/Desc toggler
                                  IconButton(
                                    icon: Icon(
                                      filter.sortAscending
                                          ? Icons.arrow_upward_rounded
                                          : Icons.arrow_downward_rounded,
                                      size: 20,
                                    ),
                                    onPressed: () => ref
                                        .read(reportsFilterProvider.notifier)
                                        .toggleSortOrder(),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),

                                  // Date/Amount toggler chip
                                  ChoiceChip(
                                    label: Text(
                                      filter.sortByAmount ? 'ترتيب بالمبلغ' : 'ترتيب بالتاريخ',
                                      style: AppTextStyles.labelSmall,
                                    ),
                                    selected: true,
                                    onSelected: (_) => ref
                                        .read(reportsFilterProvider.notifier)
                                        .toggleSortCriterion(),
                                  ),
                                ],
                              ),

                              // Right: Income/Expense/All toggler filter
                              Row(
                                children: [
                                  ChoiceChip(
                                    label: const Text('مصروفات'),
                                    selected: filter.kind == TransactionKind.expense,
                                    onSelected: (selected) {
                                      ref
                                          .read(reportsFilterProvider.notifier)
                                          .setKind(selected ? TransactionKind.expense : null);
                                    },
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  ChoiceChip(
                                    label: const Text('دخل'),
                                    selected: filter.kind == TransactionKind.income,
                                    onSelected: (selected) {
                                      ref
                                          .read(reportsFilterProvider.notifier)
                                          .setKind(selected ? TransactionKind.income : null);
                                    },
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  ChoiceChip(
                                    label: const Text('الكل'),
                                    selected: filter.kind == null,
                                    onSelected: (selected) {
                                      if (selected) {
                                        ref
                                            .read(reportsFilterProvider.notifier)
                                            .setKind(null);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Listing Filtered Transactions ─────────────────────────
                  reportsState.transactions.isEmpty
                      ? const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(AppSpacing.xl),
                              child: Text('لا توجد معاملات تطابق الفلاتر المحددة.'),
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
