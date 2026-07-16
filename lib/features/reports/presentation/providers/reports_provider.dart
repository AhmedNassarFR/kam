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
  });

  final ReportsTimeRange timeRange;
  final DateTime? customStartDate;
  final DateTime? customEndDate;
  final TransactionKind? kind; // null = both/all
  final String? selectedCategoryId; // null = all
  final String searchQuery;
  final bool sortAscending;
  final bool sortByAmount; // false = sort by Date

  ReportsFilter copyWith({
    ReportsTimeRange? timeRange,
    DateTime? customStartDate,
    DateTime? customEndDate,
    TransactionKind? Function()? kind,
    String? Function()? selectedCategoryId,
    String? searchQuery,
    bool? sortAscending,
    bool? sortByAmount,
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
    required this.timelineData,
    required this.isLoading,
  });

  final List<TransactionModel> transactions;
  final double totalIncome;
  final double totalExpense;
  final int count;
  final Map<String, CategorySummary> categoryBreakdown; // categoryId -> summary
  final List<TimelineDataPoint> timelineData;
  final bool isLoading;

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
      final categorySummaryMap = <String, CategorySummary>{};
      final timelineMap = <String, TimelineDataPoint>{};

      for (final tx in filtered) {
        final isExp = tx.kind == TransactionKind.expense;
        if (isExp) {
          expense += tx.amount;
        } else {
          income += tx.amount;
        }

        // Category breakdown (focused on expenses, or both depending on view)
        // Group by categoryId
        final catId = tx.categoryId;
        final existingSummary = categorySummaryMap[catId];
        categorySummaryMap[catId] = CategorySummary(
          categoryId: catId,
          name: tx.categoryName ?? 'أخرى',
          color: tx.categoryColor ?? 0xFF6C63FF,
          icon: tx.categoryIcon ?? Icons.category.codePoint.toString(),
          amount: (existingSummary?.amount ?? 0.0) + tx.amount,
        );

        // Timeline data point (group by yyyy-MM-dd)
        final dayKey = '${tx.date.year}-${tx.date.month}-${tx.date.day}';
        final existingPt = timelineMap[dayKey];
        timelineMap[dayKey] = TimelineDataPoint(
          date: DateTime(tx.date.year, tx.date.month, tx.date.day),
          income: (existingPt?.income ?? 0.0) + (isExp ? 0.0 : tx.amount),
          expense: (existingPt?.expense ?? 0.0) + (isExp ? tx.amount : 0.0),
        );
      }

      // Sort timeline data points by date ascending
      final timelineList = timelineMap.values.toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      return ReportsState(
        transactions: filtered,
        totalIncome: income,
        totalExpense: expense,
        count: filtered.length,
        categoryBreakdown: categorySummaryMap,
        timelineData: timelineList,
        isLoading: false,
      );
    },
    loading: () => ReportsState(
      transactions: [],
      totalIncome: 0,
      totalExpense: 0,
      count: 0,
      categoryBreakdown: const {},
      timelineData: const [],
      isLoading: true,
    ),
    error: (err, _) => ReportsState(
      transactions: [],
      totalIncome: 0,
      totalExpense: 0,
      count: 0,
      categoryBreakdown: const {},
      timelineData: const [],
      isLoading: false,
    ),
  );
});
