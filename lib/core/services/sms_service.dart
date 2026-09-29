import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../constants/app_constants.dart';
import '../constants/app_enums.dart';
import '../di/injection.dart';
import '../sync/sync_queue_helper.dart';
import '../../features/transactions/data/models/transaction_model.dart';
import '../../features/transactions/domain/repositories/i_transaction_repository.dart';
import '../../features/categories/domain/repositories/i_category_repository.dart';
import '../../features/categories/data/models/category_model.dart';
import 'sms_transaction_parser.dart';

/// Service managing bank SMS synchronization and real-time transaction recording.
class SmsService {
  SmsService(this._prefs) {
    _initChannel();
  }

  final SharedPreferences _prefs;
  static const MethodChannel _channel = MethodChannel('kam/sms_channel');

  static const String _kSmsEnabled = 'pref_sms_enabled';
  static const String _kSmsSenders = 'pref_sms_senders';

  /// Default bank sender identifiers common across Egypt and Arab countries.
  static const List<String> defaultSenders = [
    'CIB',
    'NBE',
    'QNB',
    'BanqueMisr',
    'BM',
    'VodafoneCash',
    'InstaPay',
    'AlRajhi',
    'SNB',
    'Alinma',
    'EmiratesNBD',
    'ADCB',
    'Fawry',
  ];

  bool get isEnabled => _prefs.getBool(_kSmsEnabled) ?? false;

  List<String> get selectedSenders {
    return _prefs.getStringList(_kSmsSenders) ?? defaultSenders;
  }

  Future<void> setEnabled(bool enabled) async {
    await _prefs.setBool(_kSmsEnabled, enabled);
  }

  Future<void> setSelectedSenders(List<String> senders) async {
    await _prefs.setStringList(_kSmsSenders, senders);
  }

  Future<void> addSender(String sender) async {
    final list = List<String>.from(selectedSenders);
    final trimmed = sender.trim();
    if (trimmed.isNotEmpty && !list.contains(trimmed)) {
      list.add(trimmed);
      await setSelectedSenders(list);
    }
  }

  Future<void> removeSender(String sender) async {
    final list = List<String>.from(selectedSenders);
    list.remove(sender.trim());
    await setSelectedSenders(list);
  }

  void _initChannel() {
    _channel.setMethodCallHandler((call) async {
      try {
        if (call.method == 'onSmsReceived') {
          if (!isEnabled) return;
          final args = call.arguments as Map<dynamic, dynamic>?;
          if (args != null) {
            final sender = args['sender'] as String? ?? '';
            final body = args['body'] as String? ?? '';
            final timestamp =
                args['date'] as int? ?? DateTime.now().millisecondsSinceEpoch;
            final date = DateTime.fromMillisecondsSinceEpoch(timestamp);

            // Check if sender matches any configured bank
            final lowerSender = sender.toLowerCase();
            final isBank =
                selectedSenders.any((s) => lowerSender.contains(s.toLowerCase()));

            if (isBank) {
              final parsed = SmsTransactionParser.parse(sender, body, date);
              if (parsed != null) {
                await importSingleTransaction(parsed);
              }
            }
          }
        }
      } catch (e, stack) {
        debugPrint('Error in SmsService._initChannel: $e\n$stack');
      }
    });
  }

  /// Checks and requests SMS reading permissions.
  Future<bool> requestPermissions() async {
    final status = await Permission.sms.status;
    if (status.isGranted) return true;
    final result = await Permission.sms.request();
    return result.isGranted;
  }

  /// Fetches distinct sender addresses from recent SMS in the user's phone inbox.
  Future<List<String>> getPhoneSmsSenders() async {
    try {
      final hasPermission = await requestPermissions();
      if (!hasPermission) return [];

      final senders = await _channel.invokeMethod<List<dynamic>>('getRecentSmsSenders');
      if (senders == null) return [];
      return senders.map((s) => s.toString()).toList();
    } catch (e) {
      debugPrint('Error getting phone SMS senders: $e');
      return [];
    }
  }

  /// Scans inbox SMS messages matching configured bank senders and returns parsed transactions.
  Future<List<ParsedBankTransaction>> scanBankTransactions({
    List<String>? senders,
    int limit = 100,
  }) async {
    try {
      final hasPermission = await requestPermissions();
      if (!hasPermission) return [];

      final targetSenders = senders ?? selectedSenders;
      final rawList = await _channel.invokeMethod<List<dynamic>>('readBankSms', {
        'senders': targetSenders,
        'limit': limit,
      });

      if (rawList == null) return [];

      final parsedList = <ParsedBankTransaction>[];
      for (final item in rawList) {
        if (item is Map) {
          final sender = item['sender']?.toString() ?? '';
          final body = item['body']?.toString() ?? '';
          final dateMs = item['date'] as int? ?? DateTime.now().millisecondsSinceEpoch;
          final date = DateTime.fromMillisecondsSinceEpoch(dateMs);

          final parsed = SmsTransactionParser.parse(sender, body, date);
          if (parsed != null) {
            parsedList.add(parsed);
          }
        }
      }
      return parsedList;
    } catch (e) {
      debugPrint('Error scanning bank SMS: $e');
      return [];
    }
  }

  /// Checks and imports any pending SMS received while the app was closed or in background.
  Future<int> processPendingBackgroundSms() async {
    try {
      final hasPermission = await requestPermissions();
      if (!hasPermission) return 0;

      final pending = await _channel.invokeMethod<List<dynamic>>('getPendingSms');
      if (pending == null || pending.isEmpty) return 0;

      var importedCount = 0;
      for (final item in pending) {
        if (item is Map) {
          final sender = item['sender']?.toString() ?? '';
          final body = item['body']?.toString() ?? '';
          final dateMs = item['date'] as int? ?? DateTime.now().millisecondsSinceEpoch;
          final date = DateTime.fromMillisecondsSinceEpoch(dateMs);

          final lowerSender = sender.toLowerCase();
          final isBank = selectedSenders.any((s) => lowerSender.contains(s.toLowerCase()));
          if (isBank) {
            final parsed = SmsTransactionParser.parse(sender, body, date);
            if (parsed != null) {
              await importSingleTransaction(parsed);
              importedCount++;
            }
          }
        }
      }
      return importedCount;
    } catch (e) {
      debugPrint('Error processing pending background SMS: $e');
      return 0;
    }
  }

  /// Imports a single parsed transaction into Hive local storage and queues for sync.
  Future<TransactionModel> importSingleTransaction(ParsedBankTransaction parsed) async {
    final txRepo = getIt<ITransactionRepository>();
    final existing = await txRepo.getAll();
    final duplicate = existing.where((t) =>
        t.amount == parsed.amount &&
        t.kind == parsed.kind &&
        t.date.difference(parsed.date).inMinutes.abs() < 2).firstOrNull;
    if (duplicate != null) {
      debugPrint('Skipping duplicate transaction: ${parsed.displayTitle} ${parsed.amount}');
      return duplicate;
    }

    final catRepo = getIt<ICategoryRepository>();
    final allCats = await catRepo.getAll();

    // Match the 3 default SMS categories or fallback to 'Other' / 'أخرى'
    CategoryModel? category;

    switch (parsed.categoryType) {
      case SmsCategoryType.instaPayReceived:
        category = allCats
            .where((c) =>
                c.kind == CategoryKind.income &&
                (c.name == 'InstaPay Received' || c.nameAr == 'استلام إنستاباي'))
            .firstOrNull;
        break;
      case SmsCategoryType.instaPaySent:
        category = allCats
            .where((c) =>
                c.kind == CategoryKind.expense &&
                (c.name == 'InstaPay Sent' || c.nameAr == 'إرسال إنستاباي'))
            .firstOrNull;
        break;
      case SmsCategoryType.purchased:
        category = allCats
            .where((c) =>
                c.kind == CategoryKind.expense &&
                (c.name == 'Purchased' ||
                    c.name == 'InstaPay Purchase' ||
                    c.nameAr == 'مشتريات إنستاباي'))
            .firstOrNull;
        break;
      case SmsCategoryType.other:
        break;
    }

    category ??= allCats.firstWhere(
      (c) =>
          (c.nameAr == 'أخرى' || c.name.toLowerCase() == 'other') &&
          c.kind ==
              (parsed.kind == TransactionKind.expense
                  ? CategoryKind.expense
                  : CategoryKind.income),
      orElse: () => allCats.firstWhere(
        (c) =>
            c.kind ==
            (parsed.kind == TransactionKind.expense
                ? CategoryKind.expense
                : CategoryKind.income),
        orElse: () => allCats.first,
      ),
    );

    final txId = const Uuid().v4();
    final now = DateTime.now();

    final tx = TransactionModel(
      id: txId,
      title: parsed.displayTitle,
      description: parsed.detailedDescription.isNotEmpty
          ? parsed.detailedDescription
          : 'تم الرصد تلقائياً من رسالة بنك (${parsed.rawSender})',
      amount: parsed.amount,
      kind: parsed.kind,
      categoryId: category.id,
      categoryName: category.nameAr,
      categoryColor: category.colorValue,
      categoryIcon: category.icon,
      date: parsed.date,
      createdAt: now,
      updatedAt: now,
    );

    final txRepo = getIt<ITransactionRepository>();
    await txRepo.create(tx);

    await SyncQueueHelper.queue(
      operation: SyncOperation.create,
      collection: AppConstants.transactionsCollection,
      documentId: txId,
      payload: tx.toJson(),
    );

    return tx;
  }

  /// Bulk imports multiple parsed transactions.
  Future<int> importTransactions(List<ParsedBankTransaction> list) async {
    var count = 0;
    for (final tx in list) {
      await importSingleTransaction(tx);
      count++;
    }
    return count;
  }
}
