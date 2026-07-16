import '../../data/models/transaction_model.dart';
import '../../../../core/constants/app_enums.dart';

/// Abstract contract for transaction persistence.
/// Both local (Hive) and remote (Firestore) implementations conform to this.
abstract class ITransactionRepository {
  /// Stream of all non-deleted transactions, ordered by date descending.
  Stream<List<TransactionModel>> watchAll();

  /// Stream filtered to a single [TransactionKind].
  Stream<List<TransactionModel>> watchByKind(TransactionKind kind);

  /// Stream filtered by date range.
  Stream<List<TransactionModel>> watchByDateRange(
    DateTime from,
    DateTime to,
  );

  /// Returns the most recent [limit] transactions.
  Future<List<TransactionModel>> getRecent({int limit = 20});

  /// Returns a single transaction by [id], or null if not found.
  Future<TransactionModel?> getById(String id);

  /// Persists a new transaction. Returns the saved model.
  Future<TransactionModel> create(TransactionModel transaction);

  /// Updates an existing transaction. Returns the updated model.
  Future<TransactionModel> update(TransactionModel transaction);

  /// Soft-deletes a transaction (sets [isDeleted] = true).
  Future<void> delete(String id);

  /// Hard-deletes all synced transactions older than [before].
  /// Used for data pruning only.
  Future<void> purgeSynced({required DateTime before});

  /// Returns all transactions that have not yet been synced.
  Future<List<TransactionModel>> getUnsynced();

  /// Marks a list of transactions as synced.
  Future<void> markSynced(List<String> ids);

  /// Returns aggregate sums for a date range.
  Future<TransactionSummary> getSummary({
    required DateTime from,
    required DateTime to,
  });

  /// Closes any open streams / resources.
  Future<void> dispose();
}

/// Lightweight summary returned by [ITransactionRepository.getSummary].
class TransactionSummary {
  const TransactionSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.count,
  });

  final double totalIncome;
  final double totalExpense;
  final int count;

  double get balance => totalIncome - totalExpense;
}
