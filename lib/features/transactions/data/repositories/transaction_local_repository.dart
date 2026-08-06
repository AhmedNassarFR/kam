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
    // Use a regular (non-broadcast) StreamController so the initial add inside
    // onListen is never silently dropped before the first subscriber attaches.
    late StreamController<List<TransactionModel>> controller;
    StreamSubscription<BoxEvent>? subscription;

    controller = StreamController<List<TransactionModel>>(
      onListen: () {
        // Emit the current snapshot immediately when the first listener attaches.
        controller.add(_allSorted());
        subscription = _box.watch().listen((_) {
          if (!controller.isClosed) {
            controller.add(_allSorted());
          }
        });
      },
      onCancel: () {
        subscription?.cancel();
        subscription = null;
      },
    );

    return controller.stream;
  }

  @override
  Stream<List<TransactionModel>> watchByKind(TransactionKind kind) {
    late StreamController<List<TransactionModel>> controller;
    StreamSubscription<BoxEvent>? subscription;

    controller = StreamController<List<TransactionModel>>(
      onListen: () {
        controller.add(_allSorted().where((t) => t.kind == kind).toList());
        subscription = _box.watch().listen((_) {
          if (!controller.isClosed) {
            controller.add(_allSorted().where((t) => t.kind == kind).toList());
          }
        });
      },
      onCancel: () {
        subscription?.cancel();
        subscription = null;
      },
    );

    return controller.stream;
  }

  @override
  Stream<List<TransactionModel>> watchByDateRange(DateTime from, DateTime to) {
    late StreamController<List<TransactionModel>> controller;
    StreamSubscription<BoxEvent>? subscription;

    List<TransactionModel> filtered() {
      return _allSorted().where((t) {
        final d = t.date;
        return !t.isDeleted &&
            (d.isAfter(from) || d.isAtSameMomentAs(from)) &&
            (d.isBefore(to) || d.isAtSameMomentAs(to));
      }).toList();
    }

    controller = StreamController<List<TransactionModel>>(
      onListen: () {
        controller.add(filtered());
        subscription = _box.watch().listen((_) {
          if (!controller.isClosed) {
            controller.add(filtered());
          }
        });
      },
      onCancel: () {
        subscription?.cancel();
        subscription = null;
      },
    );

    return controller.stream;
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
