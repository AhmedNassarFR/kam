# كام · Kam

**تطبيق لتتبع الدخل والمصروفات الشخصية، يعمل بدون إنترنت ويدعم العربية والإنجليزية.**

A personal income and expense tracker built with Flutter. It works offline first, syncs to Firebase when the device is online, and has a full Arabic (RTL) and English interface.

## لقطات من التطبيق · Screenshots

### العربية

<p>
  <img src="docs/screenshots/home-ar.png" width="200" alt="الصفحة الرئيسية: إجمالي الرصيد وآخر المعاملات">
  <img src="docs/screenshots/reports-ar.png" width="200" alt="التقارير والإحصائيات مع توزيع المصروفات على التصنيفات">
  <img src="docs/screenshots/add-expense-ar.png" width="200" alt="تسجيل مصروف جديد">
  <img src="docs/screenshots/settings-ar.png" width="200" alt="الإعدادات والمظهر">
</p>

### English

<p>
  <img src="docs/screenshots/home-en.png" width="200" alt="Home screen with total balance and recent transactions">
  <img src="docs/screenshots/reports-en.png" width="200" alt="Reports with spending by category">
  <img src="docs/screenshots/add-expense-en.png" width="200" alt="Recording a new expense">
  <img src="docs/screenshots/categories-en.png" width="200" alt="Managing categories">
</p>

### الوضع الفاتح · Light mode

<p>
  <img src="docs/screenshots/home-light-ar.png" width="200" alt="الصفحة الرئيسية في الوضع الفاتح">
  <img src="docs/screenshots/home-light-en.png" width="200" alt="Home screen in light mode">
</p>

The screenshots show sample data.

## المميزات

- تسجيل الدخل والمصروفات مع تصنيفات جاهزة يمكن تعديلها وإعادة ترتيبها.
- يعمل بدون إنترنت، ويزامن البيانات مع Firebase عند توفر الاتصال.
- تسجيل المعاملات تلقائيًا من رسائل البنوك وإشعارات إنستاباي (أندرويد).
- تقارير يومية وأسبوعية وشهرية مع رسوم بيانية وتوزيع المصروفات على التصنيفات.
- تصدير التقارير إلى PDF و Excel و CSV.
- قفل التطبيق بالبصمة أو رمز المرور.
- واجهة عربية وإنجليزية، مع وضع داكن وفاتح وألوان قابلة للتخصيص.

## Features

- Record income and expenses under built-in categories that you can edit and reorder.
- Offline first: data is stored on the device and synced to Firebase when online.
- Automatic transaction capture from bank SMS messages and InstaPay notifications (Android).
- Daily, weekly and monthly reports with charts and spending by category.
- Export reports to PDF, Excel and CSV.
- App lock with fingerprint or device passcode.
- Arabic and English interface, dark and light modes, and customizable accent colours.

## Tech stack

| Area | Tools |
| --- | --- |
| Framework | Flutter, Dart |
| State management | Riverpod |
| Navigation | GoRouter |
| Local storage | Hive, SharedPreferences |
| Backend | Firebase Authentication, Cloud Firestore, Firebase Storage |
| Charts and export | fl_chart, pdf, excel, csv |

## Getting started

1. Install [Flutter](https://docs.flutter.dev/get-started/install).
2. Clone the repository and fetch the packages:

   ```
   git clone https://github.com/AhmedNassarFR/kam.git
   cd kam
   flutter pub get
   ```

3. Connect your own Firebase project. The Android config file `android/app/google-services.json` is not in the repository, so generate it with the [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup):

   ```
   flutterfire configure
   ```

4. Run the app:

   ```
   flutter run
   ```
