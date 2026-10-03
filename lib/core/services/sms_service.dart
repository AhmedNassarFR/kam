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
import '../../features/settings/domain/i_settings_repository.dart';
import 'sms_transaction_parser.dart';

/// Service managing bank SMS synchronization, background processing, and real-time transaction recording.
class SmsService {
  SmsService(this._prefs) {
    _initChannel();
  }

  final SharedPreferences _prefs;
  static const MethodChannel _channel = MethodChannel('kam/sms_channel');

  static const String _kSmsEnabled = 'pref_sms_enabled';
  static const String _kSmsSenders = 'pref_sms_senders';
  static const String _kBackgroundServiceEnabled = 'pref_background_service_enabled';
  static const String _kLastSmsSyncTimestamp = 'pref_last_sms_sync_timestamp';

  /// Default bank sender identifiers common across Egypt and Arab countries.
  static const List<String> defaultSenders = [
    '19623',
    '19888',
    '16607',
    '19700',
    '19555',
    '19988',
    '19033',
    '19322',
    '19666',
    'CIB',
    'NBE',
    'QNB',
    'BanqueMisr',
    'BM',
    'VodafoneCash',
    'OrangeCash',
    'EtisalatCash',
    'WEPay',
    'InstaPay',
    'AlRajhi',
    'SNB',
    'Alinma',
    'EmiratesNBD',
    'ADCB',
    'Fawry',
  ];

  bool get isEnabled => _prefs.getBool(_kSmsEnabled) ?? false;

  bool get isBackgroundServiceEnabled =>
      _prefs.getBool(_kBackgroundServiceEnabled) ?? true;

  List<String> get selectedSenders {
    return _prefs.getStringList(_kSmsSenders) ?? defaultSenders;
  }

  Future<void> setEnabled(bool enabled) async {
    await _prefs.setBool(_kSmsEnabled, enabled);
    await syncSettingsToNative();
    if (enabled && isBackgroundServiceEnabled) {
      await startBackgroundService();
    } else if (!enabled) {
      await stopBackgroundService();
    }
  }

  Future<void> setBackgroundServiceEnabled(bool enabled) async {
    await _prefs.setBool(_kBackgroundServiceEnabled, enabled);
    if (enabled && !isEnabled) {
      await _prefs.setBool(_kSmsEnabled, true);
    }
    await syncSettingsToNative();
    if (enabled) {
      await startBackgroundService();
    } else {
      await stopBackgroundService();
    }
  }

  Future<void> setSelectedSenders(List<String> senders) async {
    await _prefs.setStringList(_kSmsSenders, senders);
    await syncSettingsToNative();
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

  /// Syncs configuration (enabled status, background service, senders, language, currency)
  /// directly to native Android SharedPreferences so native SMS components have real-time access.
  Future<void> syncSettingsToNative() async {
    try {
      final settingsRepo = getIt<ISettingsRepository>();
      final settings = await settingsRepo.get();
      final lang = settings.language == AppLanguage.arabic ? 'ar' : 'en';
      final currency = settings.currency;

      await _channel.invokeMethod('syncSettingsToNative', {
        'smsEnabled': isEnabled,
        'bgServiceEnabled': isBackgroundServiceEnabled,
        'senders': selectedSenders,
        'language': lang,
        'currency': currency,
      });
    } catch (e) {
      debugPrint('Error syncing settings to native: $e');
    }
  }

  /// Starts the persistent Android Foreground Service.
  Future<void> startBackgroundService() async {
    try {
      await syncSettingsToNative();
      await _channel.invokeMethod('startBackgroundService');
    } catch (e) {
      debugPrint('Error starting background service: $e');
    }
  }

  /// Stops the persistent Android Foreground Service.
  Future<void> stopBackgroundService() async {
    try {
      await _channel.invokeMethod('stopBackgroundService');
    } catch (e) {
      debugPrint('Error stopping background service: $e');
    }
  }

  /// Checks whether the persistent background service is currently running.
  Future<bool> isBackgroundServiceRunning() async {
    try {
      final running = await _channel.invokeMethod<bool>('isBackgroundServiceRunning');
      return running ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Displays a rich push notification for a recorded transaction.
  Future<void> showTransactionPushNotification({
    required double amount,
    required String currency,
    required bool isExpense,
    required String details,
    required String language,
  }) async {
    try {
      await _channel.invokeMethod('showTransactionNotification', {
        'amount': amount.toStringAsFixed(2),
        'currency': currency,
        'isExpense': isExpense,
        'details': details,
        'language': language,
      });
    } catch (e) {
      debugPrint('Error showing transaction push notification: $e');
    }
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
                await importSingleTransaction(parsed, showNotification: true);
              }
            }
          }
        }
      } catch (e, stack) {
        debugPrint('Error in SmsService._initChannel: $e\n$stack');
      }
    });
  }

  /// Checks and requests both SMS reading and Notification permissions simultaneously.
  Future<bool> requestPermissions() async {
    final statuses = await [
      Permission.sms,
      Permission.notification,
    ].request();

    return statuses[Permission.sms]?.isGranted ?? false;
  }

  /// Checks if notification permission is currently granted.
  Future<bool> isNotificationPermissionGranted() async {
    return await Permission.notification.isGranted;
  }

  /// Requests notification permission explicitly, directing user to App Settings if permanently denied.
  Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }
    return status.isGranted;
  }

  /// Checks whether Android Notification Listener access is granted for InstaPay tracking.
  Future<bool> isNotificationListenerGranted() async {
    try {
      final granted = await _channel.invokeMethod<bool>('isNotificationListenerGranted');
      return granted ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Opens Android Settings to let the user enable Notification Listener access for InstaPay.
  Future<void> requestNotificationListenerPermission() async {
    try {
      await _channel.invokeMethod('requestNotificationListenerPermission');
    } catch (e) {
      debugPrint('Error opening notification listener settings: $e');
    }
  }

  /// Drains any SMS captured by the background broadcast receiver while the app was closed.
  Future<int> processPendingBackgroundSms() async {
    if (!isEnabled) return 0;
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
          final isBank = selectedSenders.any((s) =>
              lowerSender.contains(s.toLowerCase()) ||
              s.toLowerCase().contains(lowerSender));

          final parsed = SmsTransactionParser.parse(sender, body, date);
          if (parsed != null && (isBank || parsed.amount > 0)) {
            // Already notified via native receiver when captured in background
            final tx = await importSingleTransaction(parsed, showNotification: false);
            if (tx != null) {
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

  /// Alias for processPendingBackgroundSms
  Future<int> fetchAndProcessPendingBackgroundSms() => processPendingBackgroundSms();

  /// Performs an automatic delta sync of incoming bank SMS messages received since last check.
  Future<int> autoSyncRecentBankSms() async {
    if (!isEnabled) return 0;
    try {
      final hasPermission = await requestPermissions();
      if (!hasPermission) return 0;

      final lastSync = _prefs.getInt(_kLastSmsSyncTimestamp) ?? 0;
      final safetyTimestamp = lastSync > 300000 ? lastSync - 300000 : 0;
      final now = DateTime.now().millisecondsSinceEpoch;

      final rawList = await _channel.invokeMethod<List<dynamic>>('readBankSms', {
        'senders': selectedSenders,
        'limit': 50,
        'sinceTimestamp': safetyTimestamp,
      });

      await _prefs.setInt(_kLastSmsSyncTimestamp, now);

      if (rawList == null || rawList.isEmpty) return 0;

      var count = 0;
      for (final item in rawList) {
        if (item is Map) {
          final sender = item['sender']?.toString() ?? '';
          final body = item['body']?.toString() ?? '';
          final dateMs = item['date'] as int? ?? now;
          final date = DateTime.fromMillisecondsSinceEpoch(dateMs);

          final parsed = SmsTransactionParser.parse(sender, body, date);
          if (parsed != null) {
            final tx = await importSingleTransaction(parsed, showNotification: false);
            if (tx != null) count++;
          }
        }
      }
      return count;
    } catch (e) {
      debugPrint('Error in autoSyncRecentBankSms: $e');
      return 0;
    }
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

  /// Imports a single parsed transaction into Hive local storage and queues for sync.
  /// Includes deduplication protection to prevent duplicate entries from multiple scans.
  Future<TransactionModel?> importSingleTransaction(
    ParsedBankTransaction parsed, {
    bool showNotification = true,
  }) async {
    final txRepo = getIt<ITransactionRepository>();
    final recent = await txRepo.getRecent(limit: 100);

    // Comprehensive Deduplication check:
    // 1. Same reference number (e.g. Ref# fd34fb36 or 712114659735)
    // 2. Same amount, kind, and timestamp within 15 minutes (carrier/push delay)
    // 3. InstaPay correlation: Push notification vs Bank Instant SMS on same day with same amount
    // 4. Same amount, kind, same day, and same merchant/account
    TransactionModel? duplicateMatch;

    for (final existing in recent) {
      if (existing.isDeleted) continue;
      if (existing.kind != parsed.kind) continue;

      // 1. Check Ref Number match
      if (parsed.referenceNumber != null &&
          parsed.referenceNumber!.isNotEmpty &&
          existing.description?.contains(parsed.referenceNumber!) == true) {
        duplicateMatch = existing;
        break;
      }

      // Amount must match within 1 cent
      if ((existing.amount - parsed.amount).abs() > 0.01) continue;

      final diffSeconds = existing.date.difference(parsed.date).inSeconds.abs();
      final isSameDay = existing.date.year == parsed.date.year &&
          existing.date.month == parsed.date.month &&
          existing.date.day == parsed.date.day;

      // 2. Date match within 15 minutes
      if (diffSeconds < 900) {
        duplicateMatch = existing;
        break;
      }

      // 3. InstaPay correlation: Both are InstaPay / Instant transfers on the same day
      final existingIsInstaPay = existing.title.toLowerCase().contains('instapay') ||
          (existing.description?.toLowerCase().contains('instapay') ?? false) ||
          (existing.description?.contains('تحويل لحظي') ?? false) ||
          (existing.description?.contains('ipn') ?? false);

      final parsedIsInstaPay = parsed.categoryType == SmsCategoryType.instaPayReceived ||
          parsed.categoryType == SmsCategoryType.instaPaySent ||
          parsed.rawSender.toLowerCase().contains('instapay') ||
          parsed.rawBody.toLowerCase().contains('تحويل لحظي') ||
          parsed.rawBody.toLowerCase().contains('ipn');

      if (isSameDay && existingIsInstaPay && parsedIsInstaPay && diffSeconds < 14400) {
        duplicateMatch = existing;
        break;
      }

      // 4. Check same day and merchant/account
      if (isSameDay) {
        if (parsed.merchant != null &&
            parsed.merchant!.length > 3 &&
            existing.description?.toLowerCase().contains(parsed.merchant!.toLowerCase()) == true) {
          duplicateMatch = existing;
          break;
        }
        if (parsed.cardOrAccount != null &&
            parsed.cardOrAccount!.length > 3 &&
            existing.description?.contains(parsed.cardOrAccount!) == true) {
          duplicateMatch = existing;
          break;
        }
      }
    }

    if (duplicateMatch != null) {
      debugPrint('Skipping duplicate transaction: ${parsed.displayTitle} ${parsed.amount} (already recorded, ID: ${duplicateMatch.id})');
      // Enrich existing transaction with bank reference, account, or balance if missing
      await _enrichExistingTransaction(txRepo, duplicateMatch, parsed);
      return null;
    }

    final catRepo = getIt<ICategoryRepository>();
    final allCats = await catRepo.getAll();

    // Match default SMS categories or fallback to 'Other' / 'أخرى'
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

    await txRepo.create(tx);

    await SyncQueueHelper.queue(
      operation: SyncOperation.create,
      collection: AppConstants.transactionsCollection,
      documentId: txId,
      payload: tx.toJson(),
    );

    if (showNotification) {
      final settingsRepo = getIt<ISettingsRepository>();
      final settings = await settingsRepo.get();
      final lang = settings.language == AppLanguage.arabic ? 'ar' : 'en';

      final details = '${category.nameAr.isNotEmpty ? category.nameAr : category.name} • ${parsed.rawSender}';

      await showTransactionPushNotification(
        amount: parsed.amount,
        currency: settings.currency,
        isExpense: parsed.kind == TransactionKind.expense,
        details: details,
        language: lang,
      );
    }

    return tx;
  }

  /// Bulk imports multiple parsed transactions.
  Future<int> importTransactions(List<ParsedBankTransaction> list) async {
    var count = 0;
    for (final tx in list) {
      final result = await importSingleTransaction(tx, showNotification: false);
      if (result != null) {
        count++;
      }
    }
    return count;
  }

  /// Enriches an already existing transaction if new details (reference number, account, balance)
  /// are found in a subsequent bank SMS or push notification for the same transaction.
  Future<void> _enrichExistingTransaction(
    ITransactionRepository txRepo,
    TransactionModel existing,
    ParsedBankTransaction parsed,
  ) async {
    try {
      var updatedDesc = existing.description ?? '';
      var changed = false;

      if (parsed.referenceNumber != null &&
          parsed.referenceNumber!.isNotEmpty &&
          !updatedDesc.contains(parsed.referenceNumber!)) {
        updatedDesc += '\nرقم المرجع: ${parsed.referenceNumber}';
        changed = true;
      }

      if (parsed.cardOrAccount != null &&
          parsed.cardOrAccount!.isNotEmpty &&
          !updatedDesc.contains(parsed.cardOrAccount!)) {
        updatedDesc += '\nالبطاقة / الحساب: ${parsed.cardOrAccount}';
        changed = true;
      }

      if (parsed.availableBalance != null &&
          parsed.availableBalance!.isNotEmpty &&
          !updatedDesc.contains('الرصيد المتاح')) {
        updatedDesc += '\nالرصيد المتاح: ${parsed.availableBalance}';
        changed = true;
      }

      if (changed) {
        final updated = existing.copyWith(
          description: updatedDesc,
          updatedAt: DateTime.now(),
        );
        await txRepo.update(updated);
        await SyncQueueHelper.queue(
          operation: SyncOperation.update,
          collection: AppConstants.transactionsCollection,
          documentId: updated.id,
          payload: updated.toJson(),
        );
        debugPrint('Successfully enriched transaction ID: ${existing.id} with new bank metadata.');
      }
    } catch (e) {
      debugPrint('Error enriching duplicate transaction: $e');
    }
  }
}
