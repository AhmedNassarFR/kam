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
    this.topCategoriesCount = 4,
  });

  final ReportsTimeRange timeRange;
  final DateTime? customStartDate;
  final DateTime? customEndDate;
  final TransactionKind? kind; // null = both/all
  final String? selectedCategoryId; // null = all
  final String searchQuery;
  final bool sortAscending;
  final bool sortByAmount; // false = sort by Date
  final int topCategoriesCount; // 0 = all without aggregating into Others

  ReportsFilter copyWith({
    ReportsTimeRange? timeRange,
    DateTime? customStartDate,
    DateTime? customEndDate,
    TransactionKind? Function()? kind,
    String? Function()? selectedCategoryId,
    String? searchQuery,
    bool? sortAscending,
    bool? sortByAmount,
    int? topCategoriesCount,
  }) {
    return ReportsFilter(
      timeRange: timeRange ?? this.timeRange,
      customStartDate: customStartDate ?? this.customStartDate,
      customEndDate: customEndDate ?? this.customEndDate,
      kind: kind != null ? kind() : this.kind,
      selectedCategoryId:
          selectedCategoryId != null ? selectedCategoryId() : this.selectedCategoryId,
      searchQuery: searchQuery ?? this.searchQuery,
      sortAscending: sortAscending ?? this.sortAscending,
      sortByAmount: sortByAmount ?? this.sortByAmount,
      topCategoriesCount: topCategoriesCount ?? this.topCategoriesCount,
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
        final end = customEndDate ?? DateTime(now.year, now.month, now.day, 23, 59, 59);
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
            topCategoriesCount: 4,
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

  void setTopCategoriesCount(int count) {
    state = state.copyWith(topCategoriesCount: count);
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
    StateNotifierProvider.autoDispose<ReportsFilterNotifier, ReportsFilter>((ref) {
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
  final Map<String, CategorySummary> categoryBreakdown; // categoryId -> summary (aggregated)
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
      var filtered = transactions.where((tx) {
        if (tx.isDeleted) return false;
        final inRange = (tx.date.isAfter(startDate) || tx.date.isAtSameMomentAs(startDate)) &&
            (tx.date.isBefore(endDate) || tx.date.isAtSameMomentAs(endDate));
        return inRange;
      }).toList();

      // 2. Filter by Transaction Kind
      if (filter.kind != null) {
        filtered = filtered.where((tx) => tx.kind == filter.kind).toList();
      }

      // 3. Filter by Category
      if (filter.selectedCategoryId != null) {
        filtered =
            filtered.where((tx) => tx.categoryId == filter.selectedCategoryId).toList();
      }

      // 4. Filter by Search Query
      if (filter.searchQuery.isNotEmpty) {
        final query = filter.searchQuery.toLowerCase();
        filtered = filtered.where((tx) {
          final tMatch = tx.title.toLowerCase().contains(query);
          final dMatch = tx.description?.toLowerCase().contains(query) ?? false;
          return tMatch || dMatch;
        }).toList();
      }

      // 5. Sorting
      filtered.sort((a, b) {
        int comparison;
        if (filter.sortByAmount) {
          comparison = a.amount.compareTo(b.amount);
        } else {
          comparison = a.date.compareTo(b.date);
        }
        return filter.sortAscending ? comparison : -comparison;
      });

      // 6. Summaries & Breakdown Calculations
      double income = 0.0;
      double expense = 0.0;
      final fullCategoryMap = <String, CategorySummary>{};
      final timelineMap = <String, TimelineDataPoint>{};

      for (final tx in filtered) {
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

      // Group categories based on the relevant view (if kind is income, group income, otherwise expense)
      final relevantKind = filter.kind ?? TransactionKind.expense;
      for (final tx in filtered.where((t) => t.kind == relevantKind)) {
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
      final topCat = sortedCategories.isNotEmpty ? sortedCategories.first : null;
      final relevantTotal = relevantKind == TransactionKind.expense ? expense : income;
      final topCatPercentage = (topCat != null && relevantTotal > 0)
          ? ((topCat.amount / relevantTotal) * 100)
          : 0.0;

      // Aggregate into Top N + Others if requested
      final aggregatedCategoryMap = <String, CategorySummary>{};
      final n = filter.topCategoriesCount;

      if (n > 0 && sortedCategories.length > n) {
        for (var i = 0; i < n; i++) {
          aggregatedCategoryMap[sortedCategories[i].categoryId] = sortedCategories[i];
        }
        double otherSum = 0.0;
        for (var i = n; i < sortedCategories.length; i++) {
          otherSum += sortedCategories[i].amount;
        }
        if (otherSum > 0) {
          aggregatedCategoryMap['other_aggregated'] = CategorySummary(
            categoryId: 'other_aggregated',
            name: 'أخرى (باقي الفئات)',
            color: 0xFF8A94A6,
            icon: Icons.more_horiz.codePoint.toString(),
            amount: otherSum,
          );
        }
      } else {
        for (final cat in sortedCategories) {
          aggregatedCategoryMap[cat.categoryId] = cat;
        }
      }

      // Sort timeline data points by date ascending
      final timelineList = timelineMap.values.toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      // Calculate days in range, daily average, savings rate
      final diffDays = endDate.difference(startDate).inDays;
      final daysInRange = diffDays <= 0 ? 1 : diffDays + 1;
      final dailyAverage = expense > 0 ? (expense / daysInRange) : 0.0;
      final savingsRate = income > 0 ? (((income - expense) / income) * 100) : 0.0;

      return ReportsState(
        transactions: filtered,
        totalIncome: income,
        totalExpense: expense,
        count: filtered.length,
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
