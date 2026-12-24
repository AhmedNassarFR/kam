import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../../../transactions/domain/repositories/i_transaction_repository.dart';

/// Stream provider for all active transactions from the database.
final transactionsStreamProvider =
    StreamProvider.autoDispose<List<TransactionModel>>((ref) {
      final repository = getIt<ITransactionRepository>();
      return repository.watchAll();
    });

/// State class for the HomeScreen representation.
class HomeState {
  const HomeState({
    required this.totalBalance,
    required this.totalIncome,
    required this.totalExpense,
    required this.recentTransactions,
    required this.isLoading,
  });

  final double totalBalance;
  final double totalIncome; // For the current month
  final double totalExpense; // For the current month
  final List<TransactionModel> recentTransactions;
  final bool isLoading;

  HomeState copyWith({
    double? totalBalance,
    double? totalIncome,
    double? totalExpense,
    List<TransactionModel>? recentTransactions,
    bool? isLoading,
  }) {
    return HomeState(
      totalBalance: totalBalance ?? this.totalBalance,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Provider that computes Home screen metrics reactively from transactions list.
final homeStateProvider = Provider.autoDispose<HomeState>((ref) {
  final transactionsAsync = ref.watch(transactionsStreamProvider);

  return transactionsAsync.when(
    data: (transactions) {
      final now = DateTime.now();
      final currentMonth = now.month;
      final currentYear = now.year;

      double balance = 0.0;
      double incomeThisMonth = 0.0;
      double expenseThisMonth = 0.0;

      for (final tx in transactions) {
        if (tx.isDeleted) continue;

        final isCurrentMonth =
            tx.date.month == currentMonth && tx.date.year == currentYear;

        if (tx.kind == TransactionKind.income) {
          balance += tx.amount;
          if (isCurrentMonth) {
            incomeThisMonth += tx.amount;
          }
        } else {
          balance -= tx.amount;
          if (isCurrentMonth) {
            expenseThisMonth += tx.amount;
          }
        }
      }

      // Slice the first 15 for recent transactions list
      final recent = transactions.take(15).toList();

      return HomeState(
        totalBalance: balance,
        totalIncome: incomeThisMonth,
        totalExpense: expenseThisMonth,
        recentTransactions: recent,
        isLoading: false,
      );
    },
    loading: () => const HomeState(
      totalBalance: 0.0,
      totalIncome: 0.0,
      totalExpense: 0.0,
      recentTransactions: [],
      isLoading: true,
    ),
    error: (err, stack) => const HomeState(
      totalBalance: 0.0,
      totalIncome: 0.0,
      totalExpense: 0.0,
      recentTransactions: [],
      isLoading: false,
    ),
  );
});
