// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'كام';

  @override
  String get home => 'الرئيسية';

  @override
  String get reports => 'التقارير';

  @override
  String get settings => 'الإعدادات';

  @override
  String get balance => 'الرصيد';

  @override
  String get income => 'الدخل';

  @override
  String get expense => 'المصروف';

  @override
  String get expenses => 'المصروفات';

  @override
  String get savings => 'المدخرات';

  @override
  String get addExpense => 'مصروف جديد';

  @override
  String get addIncome => 'دخل جديد';

  @override
  String get title => 'العنوان';

  @override
  String get description => 'الوصف';

  @override
  String get amount => 'المبلغ';

  @override
  String get category => 'الفئة';

  @override
  String get date => 'التاريخ';

  @override
  String get time => 'الوقت';

  @override
  String get receipt => 'الإيصال';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get thisMonth => 'هذا الشهر';

  @override
  String get lastMonth => 'الشهر الماضي';

  @override
  String get thisYear => 'هذا العام';

  @override
  String get custom => 'مخصص';

  @override
  String get categories => 'الفئات';

  @override
  String get expenseCategories => 'فئات المصروفات';

  @override
  String get incomeCategories => 'فئات الدخل';

  @override
  String get currency => 'العملة';

  @override
  String get theme => 'المظهر';

  @override
  String get language => 'اللغة';

  @override
  String get dark => 'داكن';

  @override
  String get light => 'فاتح';

  @override
  String get system => 'النظام';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'الإنجليزية';

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String get backup => 'نسخ احتياطي';

  @override
  String get restore => 'استعادة';

  @override
  String get export => 'تصدير';

  @override
  String get exportPdf => 'تصدير PDF';

  @override
  String get exportCsv => 'تصدير CSV';

  @override
  String get exportExcel => 'تصدير Excel';

  @override
  String get noTransactions => 'لا توجد معاملات بعد';

  @override
  String get noTransactionsDesc => 'ابدأ بتسجيل أول معاملة لك';

  @override
  String get deleteConfirmTitle => 'حذف المعاملة؟';

  @override
  String get deleteConfirmDesc => 'لا يمكن التراجع عن هذا الإجراء';

  @override
  String get signInWithGoogle => 'تسجيل الدخول بـ Google';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get about => 'عن التطبيق';

  @override
  String get version => 'الإصدار';

  @override
  String get errorGeneric => 'حدث خطأ، يرجى المحاولة مرة أخرى';

  @override
  String get errorNoInternet => 'لا يوجد اتصال بالإنترنت';

  @override
  String get successSaved => 'تم الحفظ بنجاح';

  @override
  String get successDeleted => 'تم الحذف';

  @override
  String get settingsPreferences => 'التفضيلات والمظهر';

  @override
  String get day => 'يوم';

  @override
  String get settingsDataSync => 'البيانات والنسخ الاحتياطي';

  @override
  String get settingsAbout => 'حول التطبيق';

  @override
  String get defaultCurrency => 'العملة الافتراضية';

  @override
  String get appTheme => 'مظهر التطبيق';

  @override
  String get appLanguage => 'لغة التطبيق';

  @override
  String get firstDayOfMonth => 'بداية الدورة المالية';

  @override
  String get firstDayOfMonthDesc =>
      'حدد اليوم الأول لبداية احتساب ميزانيتك الشهرية وتلقي الرواتب.';

  @override
  String get syncNowTitle => 'مزامنة البيانات الآن';

  @override
  String lastSynced(Object time) {
    return 'آخر مزامنة: $time';
  }

  @override
  String get neverSynced => 'لم تتم المزامنة بعد';

  @override
  String get exportReports => 'تصدير التقارير المالية';

  @override
  String get exportJsonBackup => 'تصدير نسخة احتياطية (JSON)';

  @override
  String get importJsonBackup => 'استيراد نسخة احتياطية (JSON)';

  @override
  String get saveBackupFile => 'حفظ ملف النسخة الاحتياطية';

  @override
  String get restoreFromBackupFile => 'استعادة كافة البيانات من ملف';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get guestUser => 'مستخدم ضيف';

  @override
  String get anonymousSignIn => 'تسجيل دخول مجهول الهوية';

  @override
  String get upgradeToPremium => 'ترقية للنسخة المميزة';

  @override
  String get syncSuccess => 'تمت المزامنة بنجاح مع السحابة';

  @override
  String get importBackupTitle => 'استيراد البيانات';

  @override
  String get importBackupConfirm =>
      'استيراد نسخة احتياطية سيقوم بمسح كافة المعاملات والتصنيفات الحالية واستبدالها. هل تريد الاستمرار؟';

  @override
  String get importBackupSuccess =>
      'تم استيراد النسخة الاحتياطية واستعادة البيانات بنجاح';

  @override
  String exportBackupFailed(Object error) {
    return 'فشل تصدير البيانات: $error';
  }

  @override
  String importBackupFailed(Object error) {
    return 'فشل استيراد البيانات: $error';
  }

  @override
  String get signOutConfirm => 'هل أنت متأكد من رغبتك في تسجيل الخروج؟';

  @override
  String get exportData => 'تصدير البيانات';

  @override
  String get exporting => 'جاري إعداد الملف وتصديره...';

  @override
  String get exportPdfDesc => 'تقرير مالي منسق جاهز للطباعة والمشاركة';

  @override
  String get exportExcelDesc => 'جدول بيانات متكامل لبرامج الحسابات';

  @override
  String get exportCsvDesc => 'ملف نصي بسيط متوافق مع كافة الأنظمة';

  @override
  String get recentTransactions => 'المعاملات الأخيرة';

  @override
  String get all => 'الكل';

  @override
  String get welcome => 'مرحباً بك';

  @override
  String get welcomeBack => 'أهلاً بك 👋';

  @override
  String get valuedGuest => 'ضيفنا الكريم';

  @override
  String get newExpense => 'تسجيل مصروف';

  @override
  String get newIncome => 'تسجيل دخل';

  @override
  String get editTransaction => 'تعديل المعاملة';

  @override
  String get enterAmount => 'الرجاء إدخال المبلغ';

  @override
  String get enterValidAmount => 'الرجاء إدخال مبلغ صحيح أكبر من الصفر';

  @override
  String get selectCategory => 'الرجاء اختيار تصنيف المعاملة';

  @override
  String get optionalDetails => 'تفاصيل إضافية (اختياري)';

  @override
  String get detailsHint => 'أضف ملاحظات أو تفاصيل أكثر هنا...';

  @override
  String get receiptAndAttachments => 'الإيصال والمرفقات';

  @override
  String get addReceipt => 'إضافة إيصال';

  @override
  String get camera => 'التقاط صورة بالكاميرا';

  @override
  String get gallery => 'اختيار من المعرض';

  @override
  String get manageCategories => 'إدارة التصنيفات';

  @override
  String get categoriesExpense => 'المصروفات';

  @override
  String get categoriesIncome => 'الدخل';

  @override
  String get editCategory => 'تعديل التصنيف';

  @override
  String get newCategory => 'تصنيف جديد';

  @override
  String get categoryNameAr => 'اسم التصنيف (بالعربية)';

  @override
  String get categoryNameEn => 'اسم التصنيف (بالإنجليزية)';

  @override
  String get saveCategory => 'حفظ التصنيف';

  @override
  String get selectColor => 'اختر اللون';

  @override
  String get selectIcon => 'اختر الأيقونة';

  @override
  String get deleteCategoryTitle => 'حذف التصنيف';

  @override
  String deleteCategoryConfirm(Object name) {
    return 'هل أنت متأكد من حذف تصنيف \"$name\"؟ هذا الإجراء قد يؤثر على المعاملات المرتبطة به.';
  }

  @override
  String get cannotDeleteDefault => 'لا يمكن حذف التصنيفات الافتراضية للتطبيق';

  @override
  String get more => 'المزيد...';

  @override
  String get customDateRange => 'مخصص 📅';

  @override
  String get yearly => 'سنوي';

  @override
  String get monthly => 'شهري';

  @override
  String get weekly => 'أسبوعي';

  @override
  String get daily => 'يومي';

  @override
  String get netSavings => 'صافي التوفير بالفترة';

  @override
  String get categoriesPie => 'التصنيفات الدائرية';

  @override
  String get activityBar => 'النشاط والأعمدة';

  @override
  String get searchHint => 'ابحث عن وصف أو قيمة المعاملة...';

  @override
  String get totalBalance => 'إجمالي الرصيد';

  @override
  String get showAll => 'عرض الكل';

  @override
  String get recordFirstTransaction => 'تسجيل أول معاملة';

  @override
  String loginFailed(Object error) {
    return 'فشل تسجيل الدخول: $error';
  }

  @override
  String get welcomeToKam => 'مرحباً بك في كام';

  @override
  String get trackYourMoney => 'تتبع أموالك بثوانٍ وبساطة مطلقة';

  @override
  String get signInToSave => 'سجل دخولك لحفظ بياناتك ومزامنتها تلقائياً';

  @override
  String get versionInfo => 'الإصدار 1.0.0';

  @override
  String get selectDefaultCurrency => 'اختر العملة الافتراضية';

  @override
  String get selectAppTheme => 'اختر مظهر التطبيق';

  @override
  String get selectAppLanguage => 'اختر لغة التطبيق';

  @override
  String get lightTheme => 'المظهر الفاتح';

  @override
  String get darkThemeDefault => 'المظهر الداكن (الافتراضي)';

  @override
  String get systemTheme => 'حسب إعدادات النظام';

  @override
  String dayOfMonth(Object day) {
    return 'يوم $day من الشهر';
  }

  @override
  String get reportsAndStatistics => 'التقارير والإحصائيات';

  @override
  String get noTransactionsToExport => 'لا توجد معاملات لتصديرها';

  @override
  String get totalExpenses => 'إجمالي المصروفات';

  @override
  String get totalIncomeReport => 'إجمالي الدخل';

  @override
  String get categoryDistribution => 'التصنيفات الدائرية';

  @override
  String get activityChart => 'النشاط والأعمدة';

  @override
  String get transactionsAndDetails => 'المعاملات والتفاصيل';

  @override
  String get sortByAmount => 'ترتيب بالمبلغ';

  @override
  String get sortByDate => 'ترتيب بالتاريخ';

  @override
  String get expensesFilter => 'مصروفات';

  @override
  String get incomeFilter => 'دخل';

  @override
  String get noMatchingTransactions => 'لا توجد معاملات تطابق الفلاتر المحددة.';

  @override
  String get saveChanges => 'حفظ التعديلات';

  @override
  String get saveExpense => 'حفظ المصروف ✓';

  @override
  String get saveIncome => 'حفظ الدخل ✓';

  @override
  String get deleteTransaction => 'حذف المعاملة';

  @override
  String get deleteTransactionConfirm =>
      'هل أنت متأكد من حذف هذه المعاملة؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get transactionDescription => 'الوصف أو عنوان المعاملة';

  @override
  String get expenseHint => 'مثال: قهوة الصباح';

  @override
  String get incomeHint => 'مثال: راتب شهري';

  @override
  String get currencySymbol => 'ج.م';

  @override
  String get noCategoriesYet => 'لا توجد تصنيفات بعد.';

  @override
  String get categoryDeleted => 'تم حذف التصنيف بنجاح';

  @override
  String errorLoadingCategories(Object error) {
    return 'حدث خطأ أثناء تحميل التصنيفات: $error';
  }

  @override
  String get selectCategoryTitle => 'اختر التصنيف';

  @override
  String get addNewCategory => 'إضافة تصنيف جديد';

  @override
  String errorLoadingData(Object error) {
    return 'خطأ في تحميل البيانات: $error';
  }

  @override
  String exportFailed(Object error) {
    return 'فشل التصدير: $error';
  }

  @override
  String get exportPdfReport => 'تصدير كتقرير PDF';

  @override
  String get exportExcelReport => 'تصدير كملف Excel (.xlsx)';

  @override
  String get exportCSVReport => 'تصدير كملف CSV';

  @override
  String get noExpensesForChart =>
      'لا توجد مصروفات لعرضها في الرسم البياني الدائري';

  @override
  String get noDataForBarChart =>
      'لا توجد بيانات كافية لعرض الرسم البياني للأعمدة';

  @override
  String get amountHint => 'مثال: 250';

  @override
  String get addReceiptTitle => 'إضافة صورة الإيصال';

  @override
  String get addReceiptHint => 'إضافة إيصال';

  @override
  String fieldRequired(Object fieldName) {
    return '$fieldName مطلوب';
  }

  @override
  String get amountRequired => 'المبلغ مطلوب';

  @override
  String get enterValidNumber => 'أدخل رقماً صحيحاً';

  @override
  String get amountMustBePositive => 'يجب أن يكون المبلغ أكبر من صفر';

  @override
  String get amountTooLarge => 'المبلغ كبير جداً';

  @override
  String get titleRequired => 'العنوان مطلوب';

  @override
  String get titleTooLong => 'العنوان طويل جداً (الحد 100 حرف)';

  @override
  String get descriptionTooLong => 'الوصف طويل جداً (الحد 500 حرف)';

  @override
  String get emailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get emailInvalid => 'بريد إلكتروني غير صالح';

  @override
  String get selectCurrency => 'اختر العملة';

  @override
  String get unknownCurrency => 'عملة غير معروفة';

  @override
  String get fieldEmpty => 'الحقل مطلوب';
}
