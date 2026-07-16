import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:kam/core/constants/app_constants.dart';
import 'package:kam/core/constants/app_enums.dart';
import 'package:kam/features/transactions/data/models/transaction_model.dart';
import 'package:kam/features/transactions/data/models/transaction_hive_adapter.dart';
import 'package:kam/features/transactions/data/repositories/transaction_local_repository.dart';

void main() {
  late Box<TransactionModel> box;
  late TransactionLocalRepository repository;

  setUpAll(() async {
    final tempDir = Directory.systemTemp.createTempSync();
    Hive.init(tempDir.path);
    try {
      Hive.registerAdapter(TransactionModelAdapter());
    } catch (_) {}
  });

  setUp(() async {
    box = await Hive.openBox<TransactionModel>(AppConstants.transactionsBox);
    repository = TransactionLocalRepository();
  });

  tearDown(() async {
    await box.clear();
    await box.close();
  });

  test('Create Transaction - saves to box', () async {
    final tx = TransactionModel(
      id: 'tx_1',
      title: 'Coffee',
      amount: 45.0,
      kind: TransactionKind.expense,
      categoryId: 'food_id',
      date: DateTime(2026, 7, 16),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await repository.create(tx);

    expect(box.get('tx_1'), isNotNull);
    expect(box.get('tx_1')!.title, 'Coffee');
    expect(box.get('tx_1')!.amount, 45.0);
  });

  test('Get Recent - returns sorted transactions descending by date', () async {
    final tx1 = TransactionModel(
      id: 'tx_1',
      title: 'Older Tx',
      amount: 100.0,
      kind: TransactionKind.expense,
      categoryId: 'food_id',
      date: DateTime(2026, 7, 10),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final tx2 = TransactionModel(
      id: 'tx_2',
      title: 'Newer Tx',
      amount: 200.0,
      kind: TransactionKind.income,
      categoryId: 'salary_id',
      date: DateTime(2026, 7, 15),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await repository.create(tx1);
    await repository.create(tx2);

    final recent = await repository.getRecent();

    expect(recent.length, 2);
    expect(recent[0].id, 'tx_2'); // tx_2 is newer
    expect(recent[1].id, 'tx_1');
  });

  test('Soft Delete Transaction - marks as deleted and unsynced', () async {
    final tx = TransactionModel(
      id: 'tx_delete_test',
      title: 'Utility Bill',
      amount: 120.0,
      kind: TransactionKind.expense,
      categoryId: 'bills_id',
      date: DateTime(2026, 7, 16),
      isSynced: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await repository.create(tx);
    await repository.delete('tx_delete_test');

    final deleted = await repository.getById('tx_delete_test');
    expect(deleted!.isDeleted, isTrue);
    expect(deleted.isSynced, isFalse); // Resets synced status for cloud upload
  });
}
