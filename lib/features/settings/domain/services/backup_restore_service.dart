import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/sync/sync_queue_helper.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../../../transactions/domain/repositories/i_transaction_repository.dart';
import '../../../categories/data/models/category_model.dart';
import '../../../categories/domain/repositories/i_category_repository.dart';

abstract final class BackupRestoreService {
  /// Export local data (transactions & categories) to a JSON file and share.
  static Future<void> exportBackup() async {
    final txRepo = getIt<ITransactionRepository>();
    final catRepo = getIt<ICategoryRepository>();

    final transactions = await txRepo.watchAll().first;
    final categories = await catRepo.getAll();

    final backupData = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'categories': categories.map((c) => c.toJson()).toList(),
      'transactions': transactions.map((t) => t.toJson()).toList(),
    };

    final jsonString = jsonEncode(backupData);
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/kam_backup.json');
    await file.writeAsString(jsonString);

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'نسخة احتياطية لتطبيق كام (Kam Backup)',
    );
  }

  /// Import local data from a selected JSON file, restoring all records.
  static Future<bool> importBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result == null || result.files.single.path == null) {
      return false;
    }

    final path = result.files.single.path!;
    final file = File(path);
    final jsonString = await file.readAsString();
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;

    if (decoded['version'] != 1) {
      throw Exception('نسخة احتياطية غير متوافقة أو تالفة');
    }

    final txRepo = getIt<ITransactionRepository>();
    final catRepo = getIt<ICategoryRepository>();

    // 1. Parse Categories
    final categoriesJson = decoded['categories'] as List<dynamic>;
    final importedCategories = categoriesJson
        .map((j) => CategoryModel.fromJson(j as Map<String, dynamic>))
        .toList();

    // 2. Parse Transactions
    final transactionsJson = decoded['transactions'] as List<dynamic>;
    final importedTransactions = transactionsJson
        .map((j) => TransactionModel.fromJson(j as Map<String, dynamic>))
        .toList();

    // 3. Clear and overwrite categories
    final existingCategories = await catRepo.getAll();
    for (final cat in existingCategories) {
      await catRepo.delete(cat.id);
    }
    for (final cat in importedCategories) {
      await catRepo.create(cat);
      // Log sync queues
      await SyncQueueHelper.queue(
        operation: SyncOperation.create,
        collection: AppConstants.categoriesCollection,
        documentId: cat.id,
        payload: cat.toJson(),
      );
    }

    // 4. Clear and overwrite transactions
    final existingTransactions = await txRepo.watchAll().first;
    for (final tx in existingTransactions) {
      await txRepo.delete(tx.id);
    }
    for (final tx in importedTransactions) {
      await txRepo.create(tx);
      // Log sync queues
      await SyncQueueHelper.queue(
        operation: SyncOperation.create,
        collection: AppConstants.transactionsCollection,
        documentId: tx.id,
        payload: tx.toJson(),
      );
    }

    return true;
  }
}
