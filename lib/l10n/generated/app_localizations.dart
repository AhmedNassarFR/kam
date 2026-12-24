import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Kam'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savings;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @addIncome.
  ///
  /// In en, this message translates to:
  /// **'Add Income'**
  String get addIncome;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @lastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get lastMonth;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get thisYear;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @expenseCategories.
  ///
  /// In en, this message translates to:
  /// **'Expense Categories'**
  String get expenseCategories;

  /// No description provided for @incomeCategories.
  ///
  /// In en, this message translates to:
  /// **'Income Categories'**
  String get incomeCategories;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get syncNow;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get exportPdf;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @exportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export Excel'**
  String get exportExcel;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactions;

  /// No description provided for @noTransactionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Start by recording your first transaction'**
  String get noTransactionsDesc;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmDesc.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone'**
  String get deleteConfirmDesc;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong, please try again'**
  String get errorGeneric;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errorNoInternet;

  /// No description provided for @successSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved successfully'**
  String get successSaved;

  /// No description provided for @successDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get successDeleted;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences & Appearance'**
  String get settingsPreferences;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @settingsDataSync.
  ///
  /// In en, this message translates to:
  /// **'Data & Backup'**
  String get settingsDataSync;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About App'**
  String get settingsAbout;

  /// No description provided for @defaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default Currency'**
  String get defaultCurrency;

  /// No description provided for @appTheme.
  ///
  /// In en, this message translates to:
  /// **'App Theme'**
  String get appTheme;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @firstDayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'First Day of Financial Month'**
  String get firstDayOfMonth;

  /// No description provided for @firstDayOfMonthDesc.
  ///
  /// In en, this message translates to:
  /// **'Select the day your monthly financial cycle starts'**
  String get firstDayOfMonthDesc;

  /// No description provided for @syncNowTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Data Now'**
  String get syncNowTitle;

  /// No description provided for @lastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced: {time}'**
  String lastSynced(Object time);

  /// No description provided for @neverSynced.
  ///
  /// In en, this message translates to:
  /// **'Never synced'**
  String get neverSynced;

  /// No description provided for @exportReports.
  ///
  /// In en, this message translates to:
  /// **'Export Financial Reports'**
  String get exportReports;

  /// No description provided for @exportJsonBackup.
  ///
  /// In en, this message translates to:
  /// **'Export Backup (JSON)'**
  String get exportJsonBackup;

  /// No description provided for @importJsonBackup.
  ///
  /// In en, this message translates to:
  /// **'Import Backup (JSON)'**
  String get importJsonBackup;

  /// No description provided for @saveBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Save backup file'**
  String get saveBackupFile;

  /// No description provided for @restoreFromBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Restore data from file'**
  String get restoreFromBackupFile;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @guestUser.
  ///
  /// In en, this message translates to:
  /// **'Guest User'**
  String get guestUser;

  /// No description provided for @anonymousSignIn.
  ///
  /// In en, this message translates to:
  /// **'Anonymous Sign In'**
  String get anonymousSignIn;

  /// No description provided for @upgradeToPremium.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get upgradeToPremium;

  /// No description provided for @syncSuccess.
  ///
  /// In en, this message translates to:
  /// **'Synced successfully with the cloud'**
  String get syncSuccess;

  /// No description provided for @importBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Backup'**
  String get importBackupTitle;

  /// No description provided for @importBackupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Importing a backup will delete and replace all current transactions and categories. Do you want to continue?'**
  String get importBackupConfirm;

  /// No description provided for @importBackupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup imported and data restored successfully'**
  String get importBackupSuccess;

  /// No description provided for @exportBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to export data: {error}'**
  String exportBackupFailed(Object error);

  /// No description provided for @importBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to import data: {error}'**
  String importBackupFailed(Object error);

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get signOutConfirm;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get exportData;

  /// No description provided for @exporting.
  ///
  /// In en, this message translates to:
  /// **'Exporting file...'**
  String get exporting;

  /// No description provided for @exportPdfDesc.
  ///
  /// In en, this message translates to:
  /// **'Formatted financial PDF report ready for sharing'**
  String get exportPdfDesc;

  /// No description provided for @exportExcelDesc.
  ///
  /// In en, this message translates to:
  /// **'Excel spreadsheet for accounting software'**
  String get exportExcelDesc;

  /// No description provided for @exportCsvDesc.
  ///
  /// In en, this message translates to:
  /// **'Plain text CSV file compatible with all systems'**
  String get exportCsvDesc;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recentTransactions;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back 👋'**
  String get welcomeBack;

  /// No description provided for @valuedGuest.
  ///
  /// In en, this message translates to:
  /// **'Valued Guest'**
  String get valuedGuest;

  /// No description provided for @newExpense.
  ///
  /// In en, this message translates to:
  /// **'New Expense'**
  String get newExpense;

  /// No description provided for @newIncome.
  ///
  /// In en, this message translates to:
  /// **'New Income'**
  String get newIncome;

  /// No description provided for @editTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit Transaction'**
  String get editTransaction;

  /// No description provided for @enterAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount'**
  String get enterAmount;

  /// No description provided for @enterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount greater than zero'**
  String get enterValidAmount;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Please select a category'**
  String get selectCategory;

  /// No description provided for @optionalDetails.
  ///
  /// In en, this message translates to:
  /// **'Additional details (Optional)'**
  String get optionalDetails;

  /// No description provided for @detailsHint.
  ///
  /// In en, this message translates to:
  /// **'Add notes or more details here...'**
  String get detailsHint;

  /// No description provided for @receiptAndAttachments.
  ///
  /// In en, this message translates to:
  /// **'Receipt & Attachments'**
  String get receiptAndAttachments;

  /// No description provided for @addReceipt.
  ///
  /// In en, this message translates to:
  /// **'Add Receipt'**
  String get addReceipt;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Take Photo with Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get gallery;

  /// No description provided for @manageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage Categories'**
  String get manageCategories;

  /// No description provided for @categoriesExpense.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get categoriesExpense;

  /// No description provided for @categoriesIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categoriesIncome;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get editCategory;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get newCategory;

  /// No description provided for @categoryNameAr.
  ///
  /// In en, this message translates to:
  /// **'Category Name (Arabic)'**
  String get categoryNameAr;

  /// No description provided for @categoryNameEn.
  ///
  /// In en, this message translates to:
  /// **'Category Name (English)'**
  String get categoryNameEn;

  /// No description provided for @saveCategory.
  ///
  /// In en, this message translates to:
  /// **'Save Category'**
  String get saveCategory;

  /// No description provided for @selectColor.
  ///
  /// In en, this message translates to:
  /// **'Select Color'**
  String get selectColor;

  /// No description provided for @selectIcon.
  ///
  /// In en, this message translates to:
  /// **'Select Icon'**
  String get selectIcon;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get deleteCategoryTitle;

  /// No description provided for @deleteCategoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete category \"{name}\"? This might affect associated transactions.'**
  String deleteCategoryConfirm(Object name);

  /// No description provided for @cannotDeleteDefault.
  ///
  /// In en, this message translates to:
  /// **'Default categories cannot be deleted'**
  String get cannotDeleteDefault;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More...'**
  String get more;

  /// No description provided for @customDateRange.
  ///
  /// In en, this message translates to:
  /// **'Custom 📅'**
  String get customDateRange;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @netSavings.
  ///
  /// In en, this message translates to:
  /// **'Net Savings'**
  String get netSavings;

  /// No description provided for @categoriesPie.
  ///
  /// In en, this message translates to:
  /// **'Category Distribution'**
  String get categoriesPie;

  /// No description provided for @activityBar.
  ///
  /// In en, this message translates to:
  /// **'Activity Bar Chart'**
  String get activityBar;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for description or amount...'**
  String get searchHint;

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total Balance'**
  String get totalBalance;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show All'**
  String get showAll;

  /// No description provided for @recordFirstTransaction.
  ///
  /// In en, this message translates to:
  /// **'Record First Transaction'**
  String get recordFirstTransaction;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed: {error}'**
  String loginFailed(Object error);

  /// No description provided for @welcomeToKam.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Kam'**
  String get welcomeToKam;

  /// No description provided for @trackYourMoney.
  ///
  /// In en, this message translates to:
  /// **'Track your money in seconds with absolute simplicity'**
  String get trackYourMoney;

  /// No description provided for @signInToSave.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save your data and sync automatically'**
  String get signInToSave;

  /// No description provided for @versionInfo.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0'**
  String get versionInfo;

  /// No description provided for @selectDefaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select Default Currency'**
  String get selectDefaultCurrency;

  /// No description provided for @selectAppTheme.
  ///
  /// In en, this message translates to:
  /// **'Select App Theme'**
  String get selectAppTheme;

  /// No description provided for @selectAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select App Language'**
  String get selectAppLanguage;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light Theme'**
  String get lightTheme;

  /// No description provided for @darkThemeDefault.
  ///
  /// In en, this message translates to:
  /// **'Dark Theme (Default)'**
  String get darkThemeDefault;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'Follow System Settings'**
  String get systemTheme;

  /// No description provided for @dayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of the month'**
  String dayOfMonth(Object day);

  /// No description provided for @reportsAndStatistics.
  ///
  /// In en, this message translates to:
  /// **'Reports & Statistics'**
  String get reportsAndStatistics;

  /// No description provided for @noTransactionsToExport.
  ///
  /// In en, this message translates to:
  /// **'No transactions to export'**
  String get noTransactionsToExport;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpenses;

  /// No description provided for @totalIncomeReport.
  ///
  /// In en, this message translates to:
  /// **'Total Income'**
  String get totalIncomeReport;

  /// No description provided for @categoryDistribution.
  ///
  /// In en, this message translates to:
  /// **'Category Distribution'**
  String get categoryDistribution;

  /// No description provided for @activityChart.
  ///
  /// In en, this message translates to:
  /// **'Activity Chart'**
  String get activityChart;

  /// No description provided for @transactionsAndDetails.
  ///
  /// In en, this message translates to:
  /// **'Transactions & Details'**
  String get transactionsAndDetails;

  /// No description provided for @sortByAmount.
  ///
  /// In en, this message translates to:
  /// **'Sort by Amount'**
  String get sortByAmount;

  /// No description provided for @sortByDate.
  ///
  /// In en, this message translates to:
  /// **'Sort by Date'**
  String get sortByDate;

  /// No description provided for @expensesFilter.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesFilter;

  /// No description provided for @incomeFilter.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get incomeFilter;

  /// No description provided for @noMatchingTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions match the selected filters.'**
  String get noMatchingTransactions;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @saveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save Expense ✓'**
  String get saveExpense;

  /// No description provided for @saveIncome.
  ///
  /// In en, this message translates to:
  /// **'Save Income ✓'**
  String get saveIncome;

  /// No description provided for @deleteTransaction.
  ///
  /// In en, this message translates to:
  /// **'Delete Transaction'**
  String get deleteTransaction;

  /// No description provided for @deleteTransactionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this transaction? This action cannot be undone.'**
  String get deleteTransactionConfirm;

  /// No description provided for @transactionDescription.
  ///
  /// In en, this message translates to:
  /// **'Description or transaction title'**
  String get transactionDescription;

  /// No description provided for @expenseHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Morning Coffee'**
  String get expenseHint;

  /// No description provided for @incomeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Monthly Salary'**
  String get incomeHint;

  /// No description provided for @currencySymbol.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currencySymbol;

  /// No description provided for @noCategoriesYet.
  ///
  /// In en, this message translates to:
  /// **'No categories yet.'**
  String get noCategoriesYet;

  /// No description provided for @categoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Category deleted successfully'**
  String get categoryDeleted;

  /// No description provided for @errorLoadingCategories.
  ///
  /// In en, this message translates to:
  /// **'Error loading categories: {error}'**
  String errorLoadingCategories(Object error);

  /// No description provided for @selectCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategoryTitle;

  /// No description provided for @addNewCategory.
  ///
  /// In en, this message translates to:
  /// **'Add New Category'**
  String get addNewCategory;

  /// No description provided for @errorLoadingData.
  ///
  /// In en, this message translates to:
  /// **'Error loading data: {error}'**
  String errorLoadingData(Object error);

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(Object error);

  /// No description provided for @exportPdfReport.
  ///
  /// In en, this message translates to:
  /// **'Export as PDF Report'**
  String get exportPdfReport;

  /// No description provided for @exportExcelReport.
  ///
  /// In en, this message translates to:
  /// **'Export as Excel (.xlsx)'**
  String get exportExcelReport;

  /// No description provided for @exportCSVReport.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get exportCSVReport;

  /// No description provided for @noExpensesForChart.
  ///
  /// In en, this message translates to:
  /// **'No expenses to display in the pie chart'**
  String get noExpensesForChart;

  /// No description provided for @noDataForBarChart.
  ///
  /// In en, this message translates to:
  /// **'Not enough data to display the bar chart'**
  String get noDataForBarChart;

  /// No description provided for @amountHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 250'**
  String get amountHint;

  /// No description provided for @addReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Receipt Image'**
  String get addReceiptTitle;

  /// No description provided for @addReceiptHint.
  ///
  /// In en, this message translates to:
  /// **'Add Receipt'**
  String get addReceiptHint;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'{fieldName} is required'**
  String fieldRequired(Object fieldName);

  /// No description provided for @amountRequired.
  ///
  /// In en, this message translates to:
  /// **'Amount is required'**
  String get amountRequired;

  /// No description provided for @enterValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get enterValidNumber;

  /// No description provided for @amountMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Amount must be greater than zero'**
  String get amountMustBePositive;

  /// No description provided for @amountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Amount is too large'**
  String get amountTooLarge;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get titleRequired;

  /// No description provided for @titleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Title is too long (max 100 characters)'**
  String get titleTooLong;

  /// No description provided for @descriptionTooLong.
  ///
  /// In en, this message translates to:
  /// **'Description is too long (max 500 characters)'**
  String get descriptionTooLong;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get emailInvalid;

  /// No description provided for @selectCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select a currency'**
  String get selectCurrency;

  /// No description provided for @unknownCurrency.
  ///
  /// In en, this message translates to:
  /// **'Unknown currency'**
  String get unknownCurrency;

  /// No description provided for @fieldEmpty.
  ///
  /// In en, this message translates to:
  /// **'Field is required'**
  String get fieldEmpty;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @transactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get transactionDeleted;

  /// No description provided for @smsTracking.
  ///
  /// In en, this message translates to:
  /// **'Bank messages'**
  String get smsTracking;

  /// No description provided for @smsTrackingDesc.
  ///
  /// In en, this message translates to:
  /// **'Record spending and income from bank SMS'**
  String get smsTrackingDesc;

  /// No description provided for @lockReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to open Kam'**
  String get lockReason;

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'Kam is locked'**
  String get lockTitle;

  /// No description provided for @lockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or phone passcode'**
  String get lockSubtitle;

  /// No description provided for @lockLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Signing you out.'**
  String get lockLockedOut;

  /// No description provided for @lockAttemptsLeft.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {max} attempts left'**
  String lockAttemptsLeft(int remaining, int max);

  /// No description provided for @lockVerifying.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get lockVerifying;

  /// No description provided for @lockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get lockUnlock;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockDesc.
  ///
  /// In en, this message translates to:
  /// **'Ask for fingerprint or passcode when opening'**
  String get appLockDesc;

  /// No description provided for @appLockUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This phone has no fingerprint or screen lock set up'**
  String get appLockUnsupported;

  /// No description provided for @appLockEnableReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to turn on app lock'**
  String get appLockEnableReason;

  /// No description provided for @appLockDisableReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to turn off app lock'**
  String get appLockDisableReason;

  /// No description provided for @appLockEnabled.
  ///
  /// In en, this message translates to:
  /// **'App lock is on'**
  String get appLockEnabled;

  /// No description provided for @appLockDisabled.
  ///
  /// In en, this message translates to:
  /// **'App lock is off'**
  String get appLockDisabled;

  /// No description provided for @appLockFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t confirm it\'s you. Nothing changed.'**
  String get appLockFailed;

  /// No description provided for @smsPermissionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Allow reading SMS to turn this on'**
  String get smsPermissionNeeded;

  /// No description provided for @smsImported.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions added'**
  String smsImported(int count);

  /// No description provided for @smsNothingNew.
  ///
  /// In en, this message translates to:
  /// **'No new bank messages'**
  String get smsNothingNew;

  /// No description provided for @smsNotificationsOffDesc.
  ///
  /// In en, this message translates to:
  /// **'Off. You won\'t be told when a transaction is recorded.'**
  String get smsNotificationsOffDesc;

  /// No description provided for @smsTestExpenseDetails.
  ///
  /// In en, this message translates to:
  /// **'Purchase • CIB'**
  String get smsTestExpenseDetails;

  /// No description provided for @smsTestIncomeDetails.
  ///
  /// In en, this message translates to:
  /// **'InstaPay received • InstaPay'**
  String get smsTestIncomeDetails;

  /// No description provided for @smsNoSendersOnPhone.
  ///
  /// In en, this message translates to:
  /// **'No messages found, or SMS access isn\'t allowed'**
  String get smsNoSendersOnPhone;

  /// No description provided for @smsRemoveSenderTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove sender?'**
  String get smsRemoveSenderTitle;

  /// No description provided for @smsRemoveSenderConfirm.
  ///
  /// In en, this message translates to:
  /// **'Messages from {sender} will no longer be recorded.'**
  String smsRemoveSenderConfirm(String sender);

  /// No description provided for @smsSenderRemoved.
  ///
  /// In en, this message translates to:
  /// **'{sender} removed'**
  String smsSenderRemoved(String sender);

  /// No description provided for @smsRemoveExampleTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete example?'**
  String get smsRemoveExampleTitle;

  /// No description provided for @smsRemoveExampleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Messages worded like it go back to the built-in rules.'**
  String get smsRemoveExampleConfirm;

  /// No description provided for @smsExampleRemoved.
  ///
  /// In en, this message translates to:
  /// **'Example deleted'**
  String get smsExampleRemoved;

  /// No description provided for @smsScanEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions found from your senders'**
  String get smsScanEmpty;

  /// No description provided for @smsAutoTrack.
  ///
  /// In en, this message translates to:
  /// **'Automatic tracking'**
  String get smsAutoTrack;

  /// No description provided for @smsAutoTrackDesc.
  ///
  /// In en, this message translates to:
  /// **'Record a transaction as soon as your bank\'s message arrives'**
  String get smsAutoTrackDesc;

  /// No description provided for @smsBackgroundSection.
  ///
  /// In en, this message translates to:
  /// **'Running in the background'**
  String get smsBackgroundSection;

  /// No description provided for @smsKeepRunning.
  ///
  /// In en, this message translates to:
  /// **'Keep watching when the app is closed'**
  String get smsKeepRunning;

  /// No description provided for @smsServiceRunning.
  ///
  /// In en, this message translates to:
  /// **'Running now'**
  String get smsServiceRunning;

  /// No description provided for @smsServiceStopped.
  ///
  /// In en, this message translates to:
  /// **'Not running'**
  String get smsServiceStopped;

  /// No description provided for @allowBackground.
  ///
  /// In en, this message translates to:
  /// **'Allow running in background'**
  String get allowBackground;

  /// No description provided for @allowBackgroundOn.
  ///
  /// In en, this message translates to:
  /// **'Battery saving won\'t stop tracking'**
  String get allowBackgroundOn;

  /// No description provided for @allowBackgroundOff.
  ///
  /// In en, this message translates to:
  /// **'The phone may stop tracking to save battery'**
  String get allowBackgroundOff;

  /// No description provided for @smsAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get smsAllow;

  /// No description provided for @smsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get smsNotifications;

  /// No description provided for @smsNotificationsOn.
  ///
  /// In en, this message translates to:
  /// **'You\'re told when a transaction is recorded'**
  String get smsNotificationsOn;

  /// No description provided for @smsInstaPay.
  ///
  /// In en, this message translates to:
  /// **'InstaPay notifications'**
  String get smsInstaPay;

  /// No description provided for @smsInstaPayDesc.
  ///
  /// In en, this message translates to:
  /// **'Read money sent and received from the InstaPay app'**
  String get smsInstaPayDesc;

  /// No description provided for @smsSenders.
  ///
  /// In en, this message translates to:
  /// **'Senders'**
  String get smsSenders;

  /// No description provided for @smsSendersDesc.
  ///
  /// In en, this message translates to:
  /// **'Only messages from these senders are recorded.'**
  String get smsSendersDesc;

  /// No description provided for @smsNoSenders.
  ///
  /// In en, this message translates to:
  /// **'No senders yet'**
  String get smsNoSenders;

  /// No description provided for @smsAddSender.
  ///
  /// In en, this message translates to:
  /// **'Add sender'**
  String get smsAddSender;

  /// No description provided for @smsFromPhone.
  ///
  /// In en, this message translates to:
  /// **'From my phone'**
  String get smsFromPhone;

  /// No description provided for @smsSenderName.
  ///
  /// In en, this message translates to:
  /// **'Sender name as it appears on the message'**
  String get smsSenderName;

  /// No description provided for @smsExamples.
  ///
  /// In en, this message translates to:
  /// **'Example messages'**
  String get smsExamples;

  /// No description provided for @smsExamplesDesc.
  ///
  /// In en, this message translates to:
  /// **'Paste a message and say what it is. Messages worded like it are read the same way.'**
  String get smsExamplesDesc;

  /// No description provided for @smsSpending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get smsSpending;

  /// No description provided for @smsAddExample.
  ///
  /// In en, this message translates to:
  /// **'Add example'**
  String get smsAddExample;

  /// No description provided for @smsExampleMessage.
  ///
  /// In en, this message translates to:
  /// **'Message text'**
  String get smsExampleMessage;

  /// No description provided for @smsExampleHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the bank message here'**
  String get smsExampleHint;

  /// No description provided for @smsPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get smsPaste;

  /// No description provided for @smsAmountRead.
  ///
  /// In en, this message translates to:
  /// **'Amount read: {amount}'**
  String smsAmountRead(String amount);

  /// No description provided for @smsAmountNotFound.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find the amount. Type it as it appears in the message.'**
  String get smsAmountNotFound;

  /// No description provided for @smsAmountNotInText.
  ///
  /// In en, this message translates to:
  /// **'That number isn\'t in the message'**
  String get smsAmountNotInText;

  /// No description provided for @smsPastMessages.
  ///
  /// In en, this message translates to:
  /// **'Older messages'**
  String get smsPastMessages;

  /// No description provided for @smsPastMessagesDesc.
  ///
  /// In en, this message translates to:
  /// **'Look through your inbox for transactions that were never recorded.'**
  String get smsPastMessagesDesc;

  /// No description provided for @smsScan.
  ///
  /// In en, this message translates to:
  /// **'Scan inbox'**
  String get smsScan;

  /// No description provided for @smsImportFound.
  ///
  /// In en, this message translates to:
  /// **'Add {count} found'**
  String smsImportFound(int count);

  /// No description provided for @smsTest.
  ///
  /// In en, this message translates to:
  /// **'Send a test notification'**
  String get smsTest;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @appearanceMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get appearanceMode;

  /// No description provided for @amoled.
  ///
  /// In en, this message translates to:
  /// **'AMOLED black'**
  String get amoled;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent colour'**
  String get accentColor;

  /// No description provided for @accentNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get accentNone;

  /// No description provided for @accentIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get accentIndigo;

  /// No description provided for @accentBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentBlue;

  /// No description provided for @accentTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get accentTeal;

  /// No description provided for @accentRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get accentRose;

  /// No description provided for @accentAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get accentAmber;

  /// No description provided for @accentCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom colour'**
  String get accentCustom;

  /// No description provided for @glassStrength.
  ///
  /// In en, this message translates to:
  /// **'Card contrast'**
  String get glassStrength;

  /// No description provided for @glassSubtle.
  ///
  /// In en, this message translates to:
  /// **'Subtle'**
  String get glassSubtle;

  /// No description provided for @glassNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get glassNormal;

  /// No description provided for @glassStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get glassStrong;

  /// No description provided for @cornerGlow.
  ///
  /// In en, this message translates to:
  /// **'Background glow'**
  String get cornerGlow;

  /// No description provided for @cornerGlowDesc.
  ///
  /// In en, this message translates to:
  /// **'A soft tint of the accent in the corner'**
  String get cornerGlowDesc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
