// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Kam';

  @override
  String get home => 'Home';

  @override
  String get reports => 'Reports';

  @override
  String get settings => 'Settings';

  @override
  String get balance => 'Balance';

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String get expenses => 'Expenses';

  @override
  String get savings => 'Savings';

  @override
  String get addExpense => 'Add Expense';

  @override
  String get addIncome => 'Add Income';

  @override
  String get title => 'Title';

  @override
  String get description => 'Description';

  @override
  String get amount => 'Amount';

  @override
  String get category => 'Category';

  @override
  String get date => 'Date';

  @override
  String get time => 'Time';

  @override
  String get receipt => 'Receipt';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get thisMonth => 'This Month';

  @override
  String get lastMonth => 'Last Month';

  @override
  String get thisYear => 'This Year';

  @override
  String get custom => 'Custom';

  @override
  String get categories => 'Categories';

  @override
  String get expenseCategories => 'Expense Categories';

  @override
  String get incomeCategories => 'Income Categories';

  @override
  String get currency => 'Currency';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get dark => 'Dark';

  @override
  String get light => 'Light';

  @override
  String get system => 'System';

  @override
  String get arabic => 'Arabic';

  @override
  String get english => 'English';

  @override
  String get syncNow => 'Sync Now';

  @override
  String get backup => 'Backup';

  @override
  String get restore => 'Restore';

  @override
  String get export => 'Export';

  @override
  String get exportPdf => 'Export PDF';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get exportExcel => 'Export Excel';

  @override
  String get noTransactions => 'No transactions yet';

  @override
  String get noTransactionsDesc => 'Start by recording your first transaction';

  @override
  String get deleteConfirmTitle => 'Delete transaction?';

  @override
  String get deleteConfirmDesc => 'This action cannot be undone';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get signOut => 'Sign Out';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get errorGeneric => 'Something went wrong, please try again';

  @override
  String get errorNoInternet => 'No internet connection';

  @override
  String get successSaved => 'Saved successfully';

  @override
  String get successDeleted => 'Deleted';

  @override
  String get settingsPreferences => 'Preferences & Appearance';

  @override
  String get day => 'Day';

  @override
  String get settingsDataSync => 'Data & Backup';

  @override
  String get settingsAbout => 'About App';

  @override
  String get defaultCurrency => 'Default Currency';

  @override
  String get appTheme => 'App Theme';

  @override
  String get appLanguage => 'App Language';

  @override
  String get firstDayOfMonth => 'First Day of Financial Month';

  @override
  String get firstDayOfMonthDesc =>
      'Select the day your monthly financial cycle starts';

  @override
  String get syncNowTitle => 'Sync Data Now';

  @override
  String lastSynced(Object time) {
    return 'Last synced: $time';
  }

  @override
  String get neverSynced => 'Never synced';

  @override
  String get exportReports => 'Export Financial Reports';

  @override
  String get exportJsonBackup => 'Export Backup (JSON)';

  @override
  String get importJsonBackup => 'Import Backup (JSON)';

  @override
  String get saveBackupFile => 'Save backup file';

  @override
  String get restoreFromBackupFile => 'Restore data from file';

  @override
  String get appVersion => 'App Version';

  @override
  String get guestUser => 'Guest User';

  @override
  String get anonymousSignIn => 'Anonymous Sign In';

  @override
  String get upgradeToPremium => 'Upgrade to Premium';

  @override
  String get syncSuccess => 'Synced successfully with the cloud';

  @override
  String get importBackupTitle => 'Import Backup';

  @override
  String get importBackupConfirm =>
      'Importing a backup will delete and replace all current transactions and categories. Do you want to continue?';

  @override
  String get importBackupSuccess =>
      'Backup imported and data restored successfully';

  @override
  String exportBackupFailed(Object error) {
    return 'Failed to export data: $error';
  }

  @override
  String importBackupFailed(Object error) {
    return 'Failed to import data: $error';
  }

  @override
  String get signOutConfirm => 'Are you sure you want to sign out?';

  @override
  String get exportData => 'Export Data';

  @override
  String get exporting => 'Exporting file...';

  @override
  String get exportPdfDesc =>
      'Formatted financial PDF report ready for sharing';

  @override
  String get exportExcelDesc => 'Excel spreadsheet for accounting software';

  @override
  String get exportCsvDesc => 'Plain text CSV file compatible with all systems';

  @override
  String get recentTransactions => 'Recent Transactions';

  @override
  String get all => 'All';

  @override
  String get welcome => 'Welcome';

  @override
  String get welcomeBack => 'Welcome Back 👋';

  @override
  String get valuedGuest => 'Valued Guest';

  @override
  String get newExpense => 'New Expense';

  @override
  String get newIncome => 'New Income';

  @override
  String get editTransaction => 'Edit Transaction';

  @override
  String get enterAmount => 'Please enter an amount';

  @override
  String get enterValidAmount =>
      'Please enter a valid amount greater than zero';

  @override
  String get selectCategory => 'Please select a category';

  @override
  String get optionalDetails => 'Additional details (Optional)';

  @override
  String get detailsHint => 'Add notes or more details here...';

  @override
  String get receiptAndAttachments => 'Receipt & Attachments';

  @override
  String get addReceipt => 'Add Receipt';

  @override
  String get camera => 'Take Photo with Camera';

  @override
  String get gallery => 'Choose from Gallery';

  @override
  String get manageCategories => 'Manage Categories';

  @override
  String get categoriesExpense => 'Expenses';

  @override
  String get categoriesIncome => 'Income';

  @override
  String get editCategory => 'Edit Category';

  @override
  String get newCategory => 'New Category';

  @override
  String get categoryNameAr => 'Category Name (Arabic)';

  @override
  String get categoryNameEn => 'Category Name (English)';

  @override
  String get saveCategory => 'Save Category';

  @override
  String get selectColor => 'Select Color';

  @override
  String get selectIcon => 'Select Icon';

  @override
  String get deleteCategoryTitle => 'Delete Category';

  @override
  String deleteCategoryConfirm(Object name) {
    return 'Are you sure you want to delete category \"$name\"? This might affect associated transactions.';
  }

  @override
  String get cannotDeleteDefault => 'Default categories cannot be deleted';

  @override
  String get more => 'More...';

  @override
  String get customDateRange => 'Custom 📅';

  @override
  String get yearly => 'Yearly';

  @override
  String get monthly => 'Monthly';

  @override
  String get weekly => 'Weekly';

  @override
  String get daily => 'Daily';

  @override
  String get netSavings => 'Net Savings';

  @override
  String get categoriesPie => 'Category Distribution';

  @override
  String get activityBar => 'Activity Bar Chart';

  @override
  String get searchHint => 'Search for description or amount...';

  @override
  String get totalBalance => 'Total Balance';

  @override
  String get showAll => 'Show All';

  @override
  String get recordFirstTransaction => 'Record First Transaction';

  @override
  String loginFailed(Object error) {
    return 'Login failed: $error';
  }

  @override
  String get welcomeToKam => 'Welcome to Kam';

  @override
  String get trackYourMoney =>
      'Track your money in seconds with absolute simplicity';

  @override
  String get signInToSave => 'Sign in to save your data and sync automatically';

  @override
  String get versionInfo => 'Version 1.0.0';

  @override
  String get selectDefaultCurrency => 'Select Default Currency';

  @override
  String get selectAppTheme => 'Select App Theme';

  @override
  String get selectAppLanguage => 'Select App Language';

  @override
  String get lightTheme => 'Light Theme';

  @override
  String get darkThemeDefault => 'Dark Theme (Default)';

  @override
  String get systemTheme => 'Follow System Settings';

  @override
  String dayOfMonth(Object day) {
    return 'Day $day of the month';
  }

  @override
  String get reportsAndStatistics => 'Reports & Statistics';

  @override
  String get noTransactionsToExport => 'No transactions to export';

  @override
  String get totalExpenses => 'Total Expenses';

  @override
  String get totalIncomeReport => 'Total Income';

  @override
  String get categoryDistribution => 'Category Distribution';

  @override
  String get activityChart => 'Activity Chart';

  @override
  String get transactionsAndDetails => 'Transactions & Details';

  @override
  String get sortByAmount => 'Sort by Amount';

  @override
  String get sortByDate => 'Sort by Date';

  @override
  String get expensesFilter => 'Expenses';

  @override
  String get incomeFilter => 'Income';

  @override
  String get noMatchingTransactions =>
      'No transactions match the selected filters.';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get saveExpense => 'Save Expense ✓';

  @override
  String get saveIncome => 'Save Income ✓';

  @override
  String get deleteTransaction => 'Delete Transaction';

  @override
  String get deleteTransactionConfirm =>
      'Are you sure you want to delete this transaction? This action cannot be undone.';

  @override
  String get transactionDescription => 'Description or transaction title';

  @override
  String get expenseHint => 'e.g. Morning Coffee';

  @override
  String get incomeHint => 'e.g. Monthly Salary';

  @override
  String get currencySymbol => 'EGP';

  @override
  String get noCategoriesYet => 'No categories yet.';

  @override
  String get categoryDeleted => 'Category deleted successfully';

  @override
  String errorLoadingCategories(Object error) {
    return 'Error loading categories: $error';
  }

  @override
  String get selectCategoryTitle => 'Select Category';

  @override
  String get addNewCategory => 'Add New Category';

  @override
  String errorLoadingData(Object error) {
    return 'Error loading data: $error';
  }

  @override
  String exportFailed(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get exportPdfReport => 'Export as PDF Report';

  @override
  String get exportExcelReport => 'Export as Excel (.xlsx)';

  @override
  String get exportCSVReport => 'Export as CSV';

  @override
  String get noExpensesForChart => 'No expenses to display in the pie chart';

  @override
  String get noDataForBarChart => 'Not enough data to display the bar chart';

  @override
  String get amountHint => 'e.g. 250';

  @override
  String get addReceiptTitle => 'Add Receipt Image';

  @override
  String get addReceiptHint => 'Add Receipt';

  @override
  String fieldRequired(Object fieldName) {
    return '$fieldName is required';
  }

  @override
  String get amountRequired => 'Amount is required';

  @override
  String get enterValidNumber => 'Please enter a valid number';

  @override
  String get amountMustBePositive => 'Amount must be greater than zero';

  @override
  String get amountTooLarge => 'Amount is too large';

  @override
  String get titleRequired => 'Title is required';

  @override
  String get titleTooLong => 'Title is too long (max 100 characters)';

  @override
  String get descriptionTooLong =>
      'Description is too long (max 500 characters)';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get emailInvalid => 'Invalid email address';

  @override
  String get selectCurrency => 'Select a currency';

  @override
  String get unknownCurrency => 'Unknown currency';

  @override
  String get fieldEmpty => 'Field is required';

  @override
  String get undo => 'Undo';

  @override
  String get transactionDeleted => 'Transaction deleted';

  @override
  String get smsTracking => 'Bank messages';

  @override
  String get smsTrackingDesc => 'Record spending and income from bank SMS';

  @override
  String get lockReason => 'Confirm it\'s you to open Kam';

  @override
  String get lockTitle => 'Kam is locked';

  @override
  String get lockSubtitle => 'Use your fingerprint or phone passcode';

  @override
  String get lockLockedOut => 'Too many attempts. Signing you out.';

  @override
  String lockAttemptsLeft(int remaining, int max) {
    return '$remaining of $max attempts left';
  }

  @override
  String get lockVerifying => 'Checking…';

  @override
  String get lockUnlock => 'Unlock';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockDesc => 'Ask for fingerprint or passcode when opening';

  @override
  String get appLockUnsupported =>
      'This phone has no fingerprint or screen lock set up';

  @override
  String get appLockEnableReason => 'Confirm it\'s you to turn on app lock';

  @override
  String get appLockDisableReason => 'Confirm it\'s you to turn off app lock';

  @override
  String get appLockEnabled => 'App lock is on';

  @override
  String get appLockDisabled => 'App lock is off';

  @override
  String get appLockFailed => 'Couldn\'t confirm it\'s you. Nothing changed.';

  @override
  String get smsPermissionNeeded => 'Allow reading SMS to turn this on';

  @override
  String smsImported(int count) {
    return '$count transactions added';
  }

  @override
  String get smsNothingNew => 'No new bank messages';

  @override
  String get smsNotificationsOffDesc =>
      'Off. You won\'t be told when a transaction is recorded.';

  @override
  String get smsTestExpenseDetails => 'Purchase • CIB';

  @override
  String get smsTestIncomeDetails => 'InstaPay received • InstaPay';

  @override
  String get smsNoSendersOnPhone =>
      'No messages found, or SMS access isn\'t allowed';

  @override
  String get smsRemoveSenderTitle => 'Remove sender?';

  @override
  String smsRemoveSenderConfirm(String sender) {
    return 'Messages from $sender will no longer be recorded.';
  }

  @override
  String smsSenderRemoved(String sender) {
    return '$sender removed';
  }

  @override
  String get smsRemoveExampleTitle => 'Delete example?';

  @override
  String get smsRemoveExampleConfirm =>
      'Messages worded like it go back to the built-in rules.';

  @override
  String get smsExampleRemoved => 'Example deleted';

  @override
  String get smsScanEmpty => 'No transactions found from your senders';

  @override
  String get smsAutoTrack => 'Automatic tracking';

  @override
  String get smsAutoTrackDesc =>
      'Record a transaction as soon as your bank\'s message arrives';

  @override
  String get smsBackgroundSection => 'Running in the background';

  @override
  String get smsKeepRunning => 'Keep watching when the app is closed';

  @override
  String get smsServiceRunning => 'Running now';

  @override
  String get smsServiceStopped => 'Not running';

  @override
  String get allowBackground => 'Allow running in background';

  @override
  String get allowBackgroundOn => 'Battery saving won\'t stop tracking';

  @override
  String get allowBackgroundOff =>
      'The phone may stop tracking to save battery';

  @override
  String get smsAllow => 'Allow';

  @override
  String get smsNotifications => 'Notifications';

  @override
  String get smsNotificationsOn =>
      'You\'re told when a transaction is recorded';

  @override
  String get smsInstaPay => 'InstaPay notifications';

  @override
  String get smsInstaPayDesc =>
      'Read money sent and received from the InstaPay app';

  @override
  String get smsSenders => 'Senders';

  @override
  String get smsSendersDesc => 'Only messages from these senders are recorded.';

  @override
  String get smsNoSenders => 'No senders yet';

  @override
  String get smsAddSender => 'Add sender';

  @override
  String get smsFromPhone => 'From my phone';

  @override
  String get smsSenderName => 'Sender name as it appears on the message';

  @override
  String get smsExamples => 'Example messages';

  @override
  String get smsExamplesDesc =>
      'Paste a message and say what it is. Messages worded like it are read the same way.';

  @override
  String get smsSpending => 'Spending';

  @override
  String get smsAddExample => 'Add example';

  @override
  String get smsExampleMessage => 'Message text';

  @override
  String get smsExampleHint => 'Paste the bank message here';

  @override
  String get smsPaste => 'Paste';

  @override
  String smsAmountRead(String amount) {
    return 'Amount read: $amount';
  }

  @override
  String get smsAmountNotFound =>
      'Couldn\'t find the amount. Type it as it appears in the message.';

  @override
  String get smsAmountNotInText => 'That number isn\'t in the message';

  @override
  String get smsPastMessages => 'Older messages';

  @override
  String get smsPastMessagesDesc =>
      'Look through your inbox for transactions that were never recorded.';

  @override
  String get smsScan => 'Scan inbox';

  @override
  String smsImportFound(int count) {
    return 'Add $count found';
  }

  @override
  String get smsTest => 'Send a test notification';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceMode => 'Mode';

  @override
  String get amoled => 'AMOLED black';

  @override
  String get accentColor => 'Accent colour';

  @override
  String get accentNone => 'None';

  @override
  String get accentIndigo => 'Indigo';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentTeal => 'Teal';

  @override
  String get accentRose => 'Rose';

  @override
  String get accentAmber => 'Amber';

  @override
  String get accentCustom => 'Custom colour';

  @override
  String get glassStrength => 'Card contrast';

  @override
  String get glassSubtle => 'Subtle';

  @override
  String get glassNormal => 'Normal';

  @override
  String get glassStrong => 'Strong';

  @override
  String get cornerGlow => 'Background glow';

  @override
  String get cornerGlowDesc => 'A soft tint of the accent in the corner';
}
