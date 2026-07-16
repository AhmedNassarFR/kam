import 'dart:async';

import 'package:hive/hive.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_enums.dart';
import '../../domain/repositories/i_transaction_repository.dart';
import '../models/transaction_model.dart';

/// Local implementation of [ITransactionRepository] backed by Hive.
/// All writes go here first; the sync engine uploads to Firestore asynchronously.
class TransactionLocalRepository implements ITransactionRepository {
  TransactionLocalRepository() : _box = Hive.box<TransactionModel>(AppConstants.transactionsBox);

  final Box<TransactionModel> _box;

  // ── Stream helpers ────────────────────────────────────────────────────────

  @override
  Stream<List<TransactionModel>> watchAll() {
    return _box.watch().map((_) => _allSorted()).asBroadcastStream()
      ..listen((_) {}); // start immediately
  }

  @override
  Stream<List<TransactionModel>> watchByKind(TransactionKind kind) {
    return _box.watch().map(
      (_) => _allSorted().where((t) => t.kind == kind).toList(),
    );
  }

  @override
  Stream<List<TransactionModel>> watchByDateRange(DateTime from, DateTime to) {
    return _box.watch().map(
      (_) => _allSorted().where((t) {
        final d = t.date;
        return !t.isDeleted &&
            (d.isAfter(from) || d.isAtSameMomentAs(from)) &&
            (d.isBefore(to) || d.isAtSameMomentAs(to));
      }).toList(),
    );
  }

  // ── One-shot queries ──────────────────────────────────────────────────────

  @override
  Future<List<TransactionModel>> getRecent({int limit = AppConstants.recentTransactionCount}) async {
    return _allSorted().take(limit).toList();
  }

  @override
  Future<TransactionModel?> getById(String id) async {
    return _box.get(id);
  }

  // ── Writes ────────────────────────────────────────────────────────────────

  @override
  Future<TransactionModel> create(TransactionModel transaction) async {
    await _box.put(transaction.id, transaction);
    return transaction;
  }

  @override
  Future<TransactionModel> update(TransactionModel transaction) async {
    final updated = transaction.copyWith(
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    await _box.put(updated.id, updated);
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    final existing = _box.get(id);
    if (existing == null) return;
    await _box.put(
      id,
      existing.copyWith(
        isDeleted: true,
        isSynced: false,
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> purgeSynced({required DateTime before}) async {
    final toDelete = _box.values
        .where((t) => t.isSynced && t.isDeleted && t.updatedAt.isBefore(before))
        .map((t) => t.id)
        .toList();
    await _box.deleteAll(toDelete);
  }

  // ── Sync helpers ──────────────────────────────────────────────────────────

  @override
  Future<List<TransactionModel>> getUnsynced() async {
    return _box.values.where((t) => !t.isSynced).toList();
  }

  @override
  Future<void> markSynced(List<String> ids) async {
    final updates = <String, TransactionModel>{};
    for (final id in ids) {
      final t = _box.get(id);
      if (t != null) updates[id] = t.copyWith(isSynced: true);
    }
    await _box.putAll(updates);
  }

  // ── Aggregates ────────────────────────────────────────────────────────────

  @override
  Future<TransactionSummary> getSummary({
    required DateTime from,
    required DateTime to,
  }) async {
    final filtered = _box.values.where((t) {
      if (t.isDeleted) return false;
      final d = t.date;
      return (d.isAfter(from) || d.isAtSameMomentAs(from)) &&
          (d.isBefore(to) || d.isAtSameMomentAs(to));
    }).toList();

    double income = 0;
    double expense = 0;
    for (final t in filtered) {
      if (t.kind == TransactionKind.income) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }
    return TransactionSummary(
      totalIncome: income,
      totalExpense: expense,
      count: filtered.length,
    );
  }

  @override
  Future<void> dispose() async {}

  // ── Private helpers ────────────────────────────────────────────────────────

  List<TransactionModel> _allSorted() {
    return _box.values
        .where((t) => !t.isDeleted)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}
