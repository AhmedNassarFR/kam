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
  String get settingsPreferences => 'Preferences & Apperance';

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
}
