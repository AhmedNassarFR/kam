import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../home/presentation/providers/home_provider.dart';

/// Predefined filter ranges.
enum ReportsTimeRange {
  today,
  weekly,
  monthly,
  lastTwoMonths,
  lastThreeMonths,
  yearly,
  custom,
}

/// Filter state structure.
class ReportsFilter {
  const ReportsFilter({
    required this.timeRange,
    this.customStartDate,
    this.customEndDate,
    required this.kind,
    this.selectedCategoryId,
    required this.searchQuery,
    required this.sortAscending,
    required this.sortByAmount,
    this.visibleCategoryIds,
  });

  final ReportsTimeRange timeRange;
  final DateTime? customStartDate;
  final DateTime? customEndDate;
  final TransactionKind? kind; // null = both/all
  final String? selectedCategoryId; // null = all for transactions list
  final String searchQuery;
  final bool sortAscending;
  final bool sortByAmount; // false = sort by Date
  final Set<String>?
  visibleCategoryIds; // null = all categories displayed individually; non-null = only chosen categories displayed, rest folded into "Others"

  ReportsFilter copyWith({
    ReportsTimeRange? timeRange,
    DateTime? customStartDate,
    DateTime? customEndDate,
    TransactionKind? Function()? kind,
    String? Function()? selectedCategoryId,
    String? searchQuery,
    bool? sortAscending,
    bool? sortByAmount,
    Set<String>? Function()? visibleCategoryIds,
  }) {
    return ReportsFilter(
      timeRange: timeRange ?? this.timeRange,
      customStartDate: customStartDate ?? this.customStartDate,
      customEndDate: customEndDate ?? this.customEndDate,
      kind: kind != null ? kind() : this.kind,
      selectedCategoryId: selectedCategoryId != null
          ? selectedCategoryId()
          : this.selectedCategoryId,
      searchQuery: searchQuery ?? this.searchQuery,
      sortAscending: sortAscending ?? this.sortAscending,
      sortByAmount: sortByAmount ?? this.sortByAmount,
      visibleCategoryIds: visibleCategoryIds != null
          ? visibleCategoryIds()
          : this.visibleCategoryIds,
    );
  }

  /// Calculates actual start/end dates for this filter
  (DateTime start, DateTime end) getDates() {
    final now = DateTime.now();
    switch (timeRange) {
      case ReportsTimeRange.today:
        final start = DateTime(now.year, now.month, now.day);
        final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        return (start, end);
      case ReportsTimeRange.weekly:
        // Start of week (Monday)
        final dayOffset = now.weekday - 1;
        final start = DateTime(now.year, now.month, now.day - dayOffset);
        final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        return (start, end);
      case ReportsTimeRange.monthly:
        final start = DateTime(now.year, now.month, 1);
        final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        return (start, end);
      case ReportsTimeRange.lastTwoMonths:
        var m = now.month - 1;
        var y = now.year;
        while (m <= 0) {
          m += 12;
          y -= 1;
        }
        final start = DateTime(y, m, 1);
        final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        return (start, end);
      case ReportsTimeRange.lastThreeMonths:
        var m = now.month - 2;
        var y = now.year;
        while (m <= 0) {
          m += 12;
          y -= 1;
        }
        final start = DateTime(y, m, 1);
        final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        return (start, end);
      case ReportsTimeRange.yearly:
        final start = DateTime(now.year, 1, 1);
        final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        return (start, end);
      case ReportsTimeRange.custom:
        final start = customStartDate ?? DateTime(now.year, now.month, 1);
        final end =
            customEndDate ?? DateTime(now.year, now.month, now.day, 23, 59, 59);
        return (start, end);
    }
  }
}

/// Filter Notifier.
class ReportsFilterNotifier extends StateNotifier<ReportsFilter> {
  ReportsFilterNotifier()
    : super(
        const ReportsFilter(
          timeRange: ReportsTimeRange.monthly,
          kind: null,
          selectedCategoryId: null,
          searchQuery: '',
          sortAscending: false,
          sortByAmount: false,
          visibleCategoryIds: null,
        ),
      );

  void setTimeRange(ReportsTimeRange range) {
    state = state.copyWith(timeRange: range);
  }

  void setCustomDates(DateTime start, DateTime end) {
    state = state.copyWith(
      timeRange: ReportsTimeRange.custom,
      customStartDate: start,
      customEndDate: end,
    );
  }

  void setKind(TransactionKind? kind) {
    state = state.copyWith(kind: () => kind);
  }

  void setCategory(String? categoryId) {
    state = state.copyWith(selectedCategoryId: () => categoryId);
  }

  void setVisibleCategoryIds(Set<String>? ids) {
    state = state.copyWith(visibleCategoryIds: () => ids);
  }

  void toggleVisibleCategory(
    String categoryId,
    Set<String> allAvailableCategoryIds,
  ) {
    final current =
        state.visibleCategoryIds ?? Set<String>.from(allAvailableCategoryIds);
    final next = Set<String>.from(current);
    if (next.contains(categoryId)) {
      next.remove(categoryId);
    } else {
      next.add(categoryId);
    }
    state = state.copyWith(visibleCategoryIds: () => next);
  }

  void selectAllVisibleCategories() {
    state = state.copyWith(visibleCategoryIds: () => null);
  }

  void deselectAllVisibleCategories() {
    state = state.copyWith(visibleCategoryIds: () => <String>{});
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void toggleSortOrder() {
    state = state.copyWith(sortAscending: !state.sortAscending);
  }

  void toggleSortCriterion() {
    state = state.copyWith(sortByAmount: !state.sortByAmount);
  }
}

/// Filter state provider.
final reportsFilterProvider =
    StateNotifierProvider.autoDispose<ReportsFilterNotifier, ReportsFilter>((
      ref,
    ) {
      return ReportsFilterNotifier();
    });

/// State structure holding computed reporting metrics.
class ReportsState {
  const ReportsState({
    required this.transactions,
    required this.totalIncome,
    required this.totalExpense,
    required this.count,
    required this.categoryBreakdown,
    required this.allCategoriesBreakdown,
    required this.timelineData,
    required this.isLoading,
    required this.dailyAverageExpense,
    this.topCategoryName,
    required this.topCategoryPercentage,
    required this.savingsRate,
    required this.daysInRange,
  });

  final List<TransactionModel> transactions;
  final double totalIncome;
  final double totalExpense;
  final int count;
  final Map<String, CategorySummary>
  categoryBreakdown; // categoryId -> summary (aggregated)
  final Map<String, CategorySummary> allCategoriesBreakdown; // unaggregated
  final List<TimelineDataPoint> timelineData;
  final bool isLoading;
  final double dailyAverageExpense;
  final String? topCategoryName;
  final double topCategoryPercentage;
  final double savingsRate;
  final int daysInRange;

  double get balance => totalIncome - totalExpense;
}

class CategorySummary {
  const CategorySummary({
    required this.categoryId,
    required this.name,
    required this.color,
    required this.icon,
    required this.amount,
  });

  final String categoryId;
  final String name;
  final int color;
  final String icon;
  final double amount;
}

class TimelineDataPoint {
  const TimelineDataPoint({
    required this.date,
    required this.income,
    required this.expense,
  });

  final DateTime date;
  final double income;
  final double expense;
}

/// Computed Reports provider.
final reportsStateProvider = Provider.autoDispose<ReportsState>((ref) {
  final transactionsAsync = ref.watch(transactionsStreamProvider);
  final filter = ref.watch(reportsFilterProvider);

  return transactionsAsync.when(
    data: (transactions) {
      final (startDate, endDate) = filter.getDates();

      // 1. Filter by Date Range and soft delete
      final inRangeTransactions = transactions.where((tx) {
        if (tx.isDeleted) return false;
        final inRange =
            (tx.date.isAfter(startDate) ||
                tx.date.isAtSameMomentAs(startDate)) &&
            (tx.date.isBefore(endDate) || tx.date.isAtSameMomentAs(endDate));
        return inRange;
      }).toList();

      // 2. Filter by Transaction Kind for reports (if user selected expense or income)
      final periodTransactions = filter.kind != null
          ? inRangeTransactions.where((tx) => tx.kind == filter.kind).toList()
          : inRangeTransactions;

      // 3. Summaries & Breakdown Calculations
      double income = 0.0;
      double expense = 0.0;
      final fullCategoryMap = <String, CategorySummary>{};
      final timelineMap = <String, TimelineDataPoint>{};

      for (final tx in inRangeTransactions) {
        final isExp = tx.kind == TransactionKind.expense;
        if (isExp) {
          expense += tx.amount;
        } else {
          income += tx.amount;
        }

        // Timeline data point (group by yyyy-MM-dd)
        final dayKey = '${tx.date.year}-${tx.date.month}-${tx.date.day}';
        final existingPt = timelineMap[dayKey];
        timelineMap[dayKey] = TimelineDataPoint(
          date: DateTime(tx.date.year, tx.date.month, tx.date.day),
          income: (existingPt?.income ?? 0.0) + (isExp ? 0.0 : tx.amount),
          expense: (existingPt?.expense ?? 0.0) + (isExp ? tx.amount : 0.0),
        );
      }

      // Group categories for the pie chart view (expenses by default, or income if kind is income)
      final relevantKind = filter.kind ?? TransactionKind.expense;
      for (final tx in inRangeTransactions.where(
        (t) => t.kind == relevantKind,
      )) {
        final catId = tx.categoryId;
        final existing = fullCategoryMap[catId];
        fullCategoryMap[catId] = CategorySummary(
          categoryId: catId,
          name: tx.categoryName ?? 'أخرى',
          color: tx.categoryColor ?? 0xFF6C63FF,
          icon: tx.categoryIcon ?? Icons.category.codePoint.toString(),
          amount: (existing?.amount ?? 0.0) + tx.amount,
        );
      }

      // Sort categories descending by amount
      final sortedCategories = fullCategoryMap.values.toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));

      // Determine top category info
      final topCat = sortedCategories.isNotEmpty
          ? sortedCategories.first
          : null;
      final relevantTotal = relevantKind == TransactionKind.expense
          ? expense
          : income;
      final topCatPercentage = (topCat != null && relevantTotal > 0)
          ? ((topCat.amount / relevantTotal) * 100)
          : 0.0;

      // Aggregate into user-chosen categories + Others
      final aggregatedCategoryMap = <String, CategorySummary>{};
      if (filter.visibleCategoryIds == null) {
        // All categories are shown individually
        for (final cat in sortedCategories) {
          aggregatedCategoryMap[cat.categoryId] = cat;
        }
      } else {
        final chosen = filter.visibleCategoryIds!;
        double unchosenSum = 0.0;

        for (final cat in sortedCategories) {
          if (chosen.contains(cat.categoryId)) {
            aggregatedCategoryMap[cat.categoryId] = cat;
          } else {
            unchosenSum += cat.amount;
          }
        }

        if (unchosenSum > 0) {
          aggregatedCategoryMap['other_aggregated'] = CategorySummary(
            categoryId: 'other_aggregated',
            name: 'أخرى (باقي الفئات)',
            color: 0xFF8A94A6,
            icon: Icons.more_horiz.codePoint.toString(),
            amount: unchosenSum,
          );
        }
      }

      // 4. Filter transactions for the listing at the bottom:
      var listTransactions = List<TransactionModel>.from(periodTransactions);

      // Filter list by selected category
      if (filter.selectedCategoryId != null) {
        listTransactions = listTransactions
            .where((tx) => tx.categoryId == filter.selectedCategoryId)
            .toList();
      }

      // Filter list by search query
      if (filter.searchQuery.isNotEmpty) {
        final query = filter.searchQuery.toLowerCase();
        listTransactions = listTransactions.where((tx) {
          final tMatch = tx.title.toLowerCase().contains(query);
          final dMatch = tx.description?.toLowerCase().contains(query) ?? false;
          return tMatch || dMatch;
        }).toList();
      }

      // Sort list
      listTransactions.sort((a, b) {
        int comparison;
        if (filter.sortByAmount) {
          comparison = a.amount.compareTo(b.amount);
        } else {
          comparison = a.date.compareTo(b.date);
        }
        return filter.sortAscending ? comparison : -comparison;
      });

      // Sort timeline data points by date ascending
      final timelineList = timelineMap.values.toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      // Calculate days in range, daily average, savings rate
      final diffDays = endDate.difference(startDate).inDays;
      final daysInRange = diffDays <= 0 ? 1 : diffDays + 1;
      final dailyAverage = expense > 0 ? (expense / daysInRange) : 0.0;
      final savingsRate = income > 0
          ? (((income - expense) / income) * 100)
          : 0.0;

      return ReportsState(
        transactions: listTransactions,
        totalIncome: income,
        totalExpense: expense,
        count: listTransactions.length,
        categoryBreakdown: aggregatedCategoryMap,
        allCategoriesBreakdown: fullCategoryMap,
        timelineData: timelineList,
        isLoading: false,
        dailyAverageExpense: dailyAverage,
        topCategoryName: topCat?.name,
        topCategoryPercentage: topCatPercentage,
        savingsRate: savingsRate,
        daysInRange: daysInRange,
      );
    },
    loading: () => const ReportsState(
      transactions: [],
      totalIncome: 0,
      totalExpense: 0,
      count: 0,
      categoryBreakdown: {},
      allCategoriesBreakdown: {},
      timelineData: [],
      isLoading: true,
      dailyAverageExpense: 0,
      topCategoryPercentage: 0,
      savingsRate: 0,
      daysInRange: 1,
    ),
    error: (err, _) => const ReportsState(
      transactions: [],
      totalIncome: 0,
      totalExpense: 0,
      count: 0,
      categoryBreakdown: {},
      allCategoriesBreakdown: {},
      timelineData: [],
      isLoading: false,
      dailyAverageExpense: 0,
      topCategoryPercentage: 0,
      savingsRate: 0,
      daysInRange: 1,
    ),
  );
});
