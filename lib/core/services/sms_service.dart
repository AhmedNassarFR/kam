import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../features/categories/data/models/category_model.dart';
import '../../features/categories/domain/repositories/i_category_repository.dart';
import '../../features/settings/domain/i_settings_repository.dart';
import '../../features/transactions/data/models/transaction_model.dart';
import '../../features/transactions/domain/repositories/i_transaction_repository.dart';
import '../constants/app_constants.dart';
import '../constants/app_enums.dart';
import '../di/injection.dart';
import '../sync/sync_queue_helper.dart';
import 'sms_transaction_parser.dart';

/// Turns bank SMS and InstaPay notifications into transactions.
///
/// Android queues every message on disk as it arrives, whether or not the app is
/// running. This class drains that queue and rescans the inbox whenever the app
/// comes to the front, so a message missed by one route is picked up by the other.
class SmsService {
  SmsService(this._prefs) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onPendingSms') await processPendingBackgroundSms();
    });
  }

  final SharedPreferences _prefs;
  static const _channel = MethodChannel('kam/sms_channel');

  static const _kSmsEnabled = 'pref_sms_enabled';
  static const _kSmsSenders = 'pref_sms_senders';
  static const _kExamples = 'pref_sms_examples';
  static const _kBackgroundServiceEnabled = 'pref_background_service_enabled';
  static const _kLastSmsSyncTimestamp = 'pref_last_sms_sync_timestamp';
  static const _kImported = 'pref_sms_imported';
  static const _importedLimit = 500;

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

  Future<int>? _draining;

  bool get isEnabled => _prefs.getBool(_kSmsEnabled) ?? false;

  bool get isBackgroundServiceEnabled => _prefs.getBool(_kBackgroundServiceEnabled) ?? true;

  List<String> get selectedSenders => _prefs.getStringList(_kSmsSenders) ?? defaultSenders;

  /// Messages the user marked as spending or income, newest last.
  List<SmsExample> get examples {
    final raw = _prefs.getString(_kExamples);
    if (raw == null) return const [];
    try {
      return [
        for (final item in jsonDecode(raw) as List)
          SmsExample.fromJson(Map<String, dynamic>.from(item as Map)),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> addExample(SmsExample example) =>
      _saveExamples([...examples.where((e) => e.body != example.body), example]);

  Future<void> removeExample(SmsExample example) =>
      _saveExamples(examples.where((e) => e.body != example.body).toList());

  Future<void> _saveExamples(List<SmsExample> list) async {
    await _prefs.setString(_kExamples, jsonEncode([for (final e in list) e.toJson()]));
    await syncSettingsToNative();
  }

  Future<void> setEnabled(bool enabled) async {
    await _prefs.setBool(_kSmsEnabled, enabled);
    // Start from now, so turning tracking on does not pull in old messages unasked.
    if (enabled && !_prefs.containsKey(_kLastSmsSyncTimestamp)) {
      await _prefs.setInt(_kLastSmsSyncTimestamp, DateTime.now().millisecondsSinceEpoch);
    }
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
      await setEnabled(true);
      return;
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
    final trimmed = sender.trim();
    if (trimmed.isEmpty || selectedSenders.contains(trimmed)) return;
    await setSelectedSenders([...selectedSenders, trimmed]);
  }

  Future<void> removeSender(String sender) =>
      setSelectedSenders(selectedSenders.where((s) => s != sender.trim()).toList());

  /// Copies what the Android receivers need, since they run without Flutter.
  Future<void> syncSettingsToNative() async {
    try {
      final settings = await getIt<ISettingsRepository>().get();
      await _channel.invokeMethod('syncSettingsToNative', {
        'smsEnabled': isEnabled,
        'bgServiceEnabled': isBackgroundServiceEnabled,
        'senders': selectedSenders,
        'examples': [
          for (final e in examples)
            {
              'words': SmsTransactionParser.words(e.body).toList(),
              'expense': e.kind == TransactionKind.expense,
              'amountIndex': e.amountIndex,
            },
        ],
        'language': settings.language == AppLanguage.arabic ? 'ar' : 'en',
        'currency': settings.currency,
      });
    } catch (e) {
      debugPrint('syncSettingsToNative failed: $e');
    }
  }

  Future<void> startBackgroundService() async {
    await syncSettingsToNative();
    await _invoke<void>('startBackgroundService');
  }

  Future<void> stopBackgroundService() => _invoke<void>('stopBackgroundService');

  Future<bool> isBackgroundServiceRunning() async =>
      await _invoke<bool>('isBackgroundServiceRunning') ?? false;

  /// Without this exemption Android may refuse to restart the service after the
  /// phone reboots or the app is swiped away.
  Future<bool> isIgnoringBatteryOptimizations() async =>
      await _invoke<bool>('isIgnoringBatteryOptimizations') ?? false;

  Future<void> requestIgnoreBatteryOptimizations() =>
      _invoke<void>('requestIgnoreBatteryOptimizations');

  Future<void> showTransactionPushNotification({
    required double amount,
    required String currency,
    required bool isExpense,
    required String details,
    required String language,
  }) =>
      _invoke<void>('showTransactionNotification', {
        'amount': amount,
        'isExpense': isExpense,
        'details': details,
      });

  Future<bool> requestPermissions() async {
    final statuses = await [Permission.sms, Permission.notification].request();
    return statuses[Permission.sms]?.isGranted ?? false;
  }

  Future<bool> isNotificationPermissionGranted() => Permission.notification.isGranted;

  Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    if (status.isPermanentlyDenied) await openAppSettings();
    return status.isGranted;
  }

  Future<bool> isNotificationListenerGranted() async =>
      await _invoke<bool>('isNotificationListenerGranted') ?? false;

  Future<void> requestNotificationListenerPermission() =>
      _invoke<void>('requestNotificationListenerPermission');

  /// Records everything Android queued while the app was closed or in the background.
  Future<int> processPendingBackgroundSms() {
    // Resume and the native "new message" ping can land together; one drain at a time.
    return _draining ??= _drainPending().whenComplete(() => _draining = null);
  }

  Future<int> _drainPending() async {
    if (!isEnabled) return 0;
    final pending = await _invoke<List<dynamic>>('getPendingSms');
    if (pending == null || pending.isEmpty) return 0;

    var imported = 0;
    for (final item in pending.cast<Map<dynamic, dynamic>>()) {
      final parsed = _parse(item);
      if (parsed == null) continue;
      try {
        final tx = await importSingleTransaction(
          parsed,
          showNotification: item['notified'] != true,
        );
        if (tx != null) imported++;
      } catch (e) {
        debugPrint('Could not import queued message: $e');
      }
    }
    // Only now is it safe to forget them; a crash above leaves the queue intact.
    await _invoke<void>('ackPendingSms', {'count': pending.length});
    return imported;
  }

  /// Reads bank messages that reached the inbox since the last check.
  Future<int> autoSyncRecentBankSms() async {
    if (!isEnabled || !await Permission.sms.isGranted) return 0;

    final now = DateTime.now().millisecondsSinceEpoch;
    final lastSync = _prefs.getInt(_kLastSmsSyncTimestamp);
    await _prefs.setInt(_kLastSmsSyncTimestamp, now);
    if (lastSync == null) return 0;

    final messages = await _invoke<List<dynamic>>('readBankSms', {
      'senders': selectedSenders,
      'limit': 100,
      // Overlap a little: a message can reach the inbox just after its timestamp.
      'sinceTimestamp': lastSync - const Duration(minutes: 5).inMilliseconds,
    });
    if (messages == null) return 0;

    return importTransactions([
      for (final item in messages.cast<Map<dynamic, dynamic>>()) ?_parse(item),
    ]);
  }

  Future<List<String>> getPhoneSmsSenders() async {
    if (!await requestPermissions()) return [];
    final senders = await _invoke<List<dynamic>>('getRecentSmsSenders');
    return [...?senders?.map((s) => s.toString())];
  }

  /// Parses inbox messages from the given senders without recording anything.
  Future<List<ParsedBankTransaction>> scanBankTransactions({
    List<String>? senders,
    int limit = 100,
  }) async {
    if (!await requestPermissions()) return [];
    final messages = await _invoke<List<dynamic>>('readBankSms', {
      'senders': senders ?? selectedSenders,
      'limit': limit,
    });
    if (messages == null) return [];
    return [
      for (final item in messages.cast<Map<dynamic, dynamic>>()) ?_parse(item),
    ];
  }

  Future<int> importTransactions(List<ParsedBankTransaction> list) async {
    var count = 0;
    for (final parsed in list) {
      if (await importSingleTransaction(parsed, showNotification: false) != null) count++;
    }
    return count;
  }

  /// Records [parsed] unless the same movement of money is already there.
  Future<TransactionModel?> importSingleTransaction(
    ParsedBankTransaction parsed, {
    bool showNotification = true,
  }) async {
    final fingerprint = _fingerprint(parsed.rawSender, parsed.rawBody);
    final imported = _prefs.getStringList(_kImported) ?? [];
    if (imported.contains(fingerprint)) return null;

    Future<void> remember() => _prefs.setStringList(
          _kImported,
          [...imported, fingerprint].reversed.take(_importedLimit).toList().reversed.toList(),
        );

    final txRepo = getIt<ITransactionRepository>();
    final duplicate = _findDuplicate(await txRepo.getRecent(limit: 200), parsed);
    if (duplicate != null) {
      await remember();
      await _enrich(txRepo, duplicate, parsed);
      return null;
    }

    final category = await _categoryFor(parsed);
    if (category == null) return null;

    final now = DateTime.now();
    final tx = TransactionModel(
      id: const Uuid().v4(),
      title: parsed.displayTitle,
      description: parsed.detailedDescription,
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
    await remember();
    await SyncQueueHelper.queue(
      operation: SyncOperation.create,
      collection: AppConstants.transactionsCollection,
      documentId: tx.id,
      payload: tx.toJson(),
    );

    if (showNotification) {
      final settings = await getIt<ISettingsRepository>().get();
      final arabic = settings.language == AppLanguage.arabic;
      await showTransactionPushNotification(
        amount: parsed.amount,
        currency: settings.currency,
        isExpense: parsed.kind == TransactionKind.expense,
        details: [
          arabic ? category.nameAr : category.name,
          parsed.merchant ?? parsed.rawSender,
        ].where((part) => part.isNotEmpty).join(' · '),
        language: arabic ? 'ar' : 'en',
      );
    }
    return tx;
  }

  ParsedBankTransaction? _parse(Map<dynamic, dynamic> message) {
    final timestamp = (message['date'] as num?)?.toInt();
    return SmsTransactionParser.parse(
      message['sender']?.toString() ?? '',
      message['body']?.toString() ?? '',
      timestamp == null ? null : DateTime.fromMillisecondsSinceEpoch(timestamp),
      examples,
    );
  }

  /// The same transfer can be reported twice: once by the InstaPay app and once by
  /// the bank's SMS, in different words. Two purchases of the same amount on the
  /// same day are not duplicates, so the match has to be narrow.
  TransactionModel? _findDuplicate(List<TransactionModel> recent, ParsedBankTransaction parsed) {
    final reference = parsed.referenceNumber;
    final parsedIsInstaPay = parsed.categoryType == SmsCategoryType.instaPayReceived ||
        parsed.categoryType == SmsCategoryType.instaPaySent;

    for (final existing in recent) {
      if (existing.isDeleted || existing.kind != parsed.kind) continue;

      final description = existing.description ?? '';
      if (reference != null && reference.isNotEmpty && description.contains(reference)) {
        return existing;
      }
      if ((existing.amount - parsed.amount).abs() > 0.01) continue;

      final apart = existing.date.difference(parsed.date).abs();
      if (apart < const Duration(minutes: 2)) return existing;

      final existingIsInstaPay = existing.title.contains('InstaPay') ||
          description.toLowerCase().contains('instapay');
      if (parsedIsInstaPay && existingIsInstaPay && apart < const Duration(minutes: 30)) {
        return existing;
      }
    }
    return null;
  }

  Future<CategoryModel?> _categoryFor(ParsedBankTransaction parsed) async {
    final wantedKind =
        parsed.kind == TransactionKind.expense ? CategoryKind.expense : CategoryKind.income;
    final sameKind = (await getIt<ICategoryRepository>().getAll())
        .where((c) => c.kind == wantedKind)
        .toList();
    if (sameKind.isEmpty) return null;

    final names = switch (parsed.categoryType) {
      SmsCategoryType.instaPayReceived => const ['InstaPay Received'],
      SmsCategoryType.instaPaySent => const ['InstaPay Sent'],
      SmsCategoryType.purchased => const ['Purchased', 'InstaPay Purchase'],
      SmsCategoryType.other => const <String>[],
    };
    return sameKind.where((c) => names.contains(c.name)).firstOrNull ??
        sameKind.where((c) => c.name.toLowerCase() == 'other' || c.nameAr == 'أخرى').firstOrNull ??
        sameKind.first;
  }

  /// The second report of a transfer often carries what the first lacked.
  Future<void> _enrich(
    ITransactionRepository txRepo,
    TransactionModel existing,
    ParsedBankTransaction parsed,
  ) async {
    final description = existing.description ?? '';
    final additions = [
      if (parsed.referenceNumber case final ref? when !description.contains(ref))
        'رقم المرجع: $ref',
      if (parsed.cardOrAccount case final account? when !description.contains(account))
        'البطاقة / الحساب: $account',
      if (parsed.availableBalance case final balance? when !description.contains('الرصيد المتاح'))
        'الرصيد المتاح: $balance',
    ];
    if (additions.isEmpty) return;

    final updated = existing.copyWith(
      description: [if (description.isNotEmpty) description, ...additions].join('\n'),
      updatedAt: DateTime.now(),
    );
    await txRepo.update(updated);
    await SyncQueueHelper.queue(
      operation: SyncOperation.update,
      collection: AppConstants.transactionsCollection,
      documentId: updated.id,
      payload: updated.toJson(),
    );
  }

  // FNV-1a rather than String.hashCode, which is not promised to be stable between runs.
  static String _fingerprint(String sender, String body) {
    var hash = 0x811c9dc5;
    for (final unit in '${sender.toLowerCase()}|$body'.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16);
  }

  Future<T?> _invoke<T>(String method, [Map<String, Object?>? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } catch (e) {
      debugPrint('$method failed: $e');
      return null;
    }
  }
}
