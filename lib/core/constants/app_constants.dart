/// App-wide constants for KAM.
abstract final class AppConstants {
  // ── App Info ─────────────────────────────────────────────────────────────
  static const String appName = 'كام';
  static const String appNameEn = 'Kam';
  static const String appVersion = '1.0.0';

  // ── Hive Box Names ────────────────────────────────────────────────────────
  static const String transactionsBox = 'transactions_box';
  static const String categoriesBox = 'categories_box';
  static const String syncQueueBox = 'sync_queue_box';

  // ── SharedPreferences Keys ────────────────────────────────────────────────
  static const String prefCurrency = 'pref_currency';
  static const String prefTheme = 'pref_theme';
  static const String prefLanguage = 'pref_language';
  static const String prefFirstDayOfMonth = 'pref_first_day_of_month';
  static const String prefIsFirstLaunch = 'pref_is_first_launch';
  static const String prefUserId = 'pref_user_id';

  // ── Default Values ─────────────────────────────────────────────────────────
  static const String defaultCurrency = 'EGP';
  static const String defaultLanguage = 'ar';
  static const int defaultFirstDayOfMonth = 1;

  // ── Supported Currencies ──────────────────────────────────────────────────
  static const List<Map<String, String>> currencies = [
    {'code': 'EGP', 'symbol': 'ج.م', 'name': 'الجنيه المصري'},
    {'code': 'USD', 'symbol': '\$', 'name': 'US Dollar'},
    {'code': 'EUR', 'symbol': '€', 'name': 'Euro'},
    {'code': 'SAR', 'symbol': 'ر.س', 'name': 'الريال السعودي'},
    {'code': 'AED', 'symbol': 'د.إ', 'name': 'الدرهم الإماراتي'},
  ];

  // ── Hive Type IDs ─────────────────────────────────────────────────────────
  static const int transactionTypeId = 0;
  static const int categoryTypeId = 1;
  static const int syncQueueTypeId = 2;
  static const int transactionKindTypeId = 3;

  // ── Firebase Collections ─────────────────────────────────────────────────
  static const String usersCollection = 'users';
  static const String transactionsCollection = 'transactions';
  static const String categoriesCollection = 'categories';
  static const String settingsDocument = 'settings';
  static const String attachmentsFolder = 'attachments';

  // ── Sync ─────────────────────────────────────────────────────────────────
  static const int maxSyncRetries = 5;
  static const Duration syncRetryBase = Duration(seconds: 5);

  // ── Pagination ────────────────────────────────────────────────────────────
  static const int transactionPageSize = 50;
  static const int recentTransactionCount = 20;
}
