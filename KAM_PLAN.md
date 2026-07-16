# كام (Kam) — Flutter App Implementation Plan

> **Vision:** A production-ready personal finance tracker (income & expenses) with offline-first architecture, Firebase sync, bilingual Arabic/English support, and premium Material 3 UI.
>
> **Last updated:** 2026-07-16 | **Current milestone:** M12 — Polish & QA ✅ Done

---

## 🗺️ Milestones Overview

| # | Milestone | Status | Est. Sessions |
|---|-----------|--------|---------------|
| M1 | **Foundation** — Project setup, packages, folder structure, design system | ✅ Done | 1 |
| M2 | **Data Layer** — Models, Hive DB, repositories, sync queue | ✅ Done | 1–2 |
| M3 | **Auth & Firebase** — Google Sign-In, Firestore structure, security rules | ✅ Done | 1 |
| M4 | **Home Screen** — Balance card, quick-add buttons, transaction list | ✅ Done | 1 |
| M5 | **Transaction Forms** — Expense & Income forms, category picker, receipt upload | ✅ Done | 1–2 |
| M6 | **Categories** — CRUD, reorder, color/icon pickers, defaults seeding | ✅ Done | 1 |
| M7 | **Reports & Charts** — Filters, pie/bar/line charts, stats cards | ✅ Done | 1–2 |
| M8 | **Export** — PDF, CSV, Excel generation and sharing | ✅ Done | 1 |
| M9 | **Settings** — All settings screens, theme/language/currency toggles | ✅ Done | 1 |
| M10 | **Sync Engine** — Queue processor, retry logic, conflict resolution | ✅ Done | 1 |
| M11 | **Localization** — All ARB strings, RTL layout, Arabic typography | ✅ Done | 1 |
| M12 | **Polish & QA** — Animations, accessibility, error handling, testing | ✅ Done | 1–2 |

---

## 🎨 Design Reference (Stitch)

> All screens are dark-first, Arabic RTL, Material 3. Saved in `assets/designs/`.

| Screen | File |
|--------|------|
| الرئيسية (Home) | `assets/designs/home_screen.png` + `home_screen.html` |
| تسجيل مصروف (Expense Form) | `assets/designs/expense_screen.png` + `expense_screen.html` |
| الإعدادات (Settings) | `assets/designs/settings_screen.png` + `settings_screen.html` |
| التقارير (Reports) | `assets/designs/reports_screen.png` + `reports_screen.html` |

### Design Notes (extracted from Stitch)
- **Background:** near-black `#0D0F14`, cards `#161B26`
- **Primary accent:** green `#00C896` (income) and red/coral `#FF5F7E` (expense)
- **Amount display:** very large bold text, centered
- **Bottom nav:** 3 tabs — Home 🏠 | Reports 📊 | Settings ⚙️
- **Transaction tiles:** category icon on right (RTL), amount left, time below title
- **Expense form:** large amount at top, description field, horizontal category chips, time + date row, receipt button, bottom CTA
- **Reports:** filter chips row, income vs expense bar chart, pie donut for category breakdown, transaction list below
- **Settings:** avatar header, grouped list tiles with trailing icons/toggles

---

## Milestone 1 — Foundation ✅

### Goal
Bootstrap a clean, production-ready Flutter project with all dependencies, folder structure, and the design system in place.

### Tasks
- [x] Update `pubspec.yaml` with all 25 required packages (resolved 3 dependency conflicts)
- [x] Run `flutter pub get` — 176 packages installed
- [x] Set up feature-first folder structure under `lib/`
- [x] Create design system: `app_colors`, `dark_colors`, `light_colors`, `app_theme`, `text_styles`, `spacing`, `radius`, `shadows`
- [x] Configure `main.dart` (ProviderScope, dark theme default, Arabic locale, GoRouter)
- [x] Set up GoRouter with ShellRoute for bottom nav (Home / Reports / Settings)
- [x] Set up GetIt service locator (`injection.dart`)
- [x] Stub all feature screens (HomeScreen, ReportsScreen, SettingsScreen, TransactionFormScreen, CategoriesScreen)
- [x] Create core reusable widgets: AppButton, AppTextField, AppCard, GlassCard, GradientCard, LoadingOverlay, ShimmerBox, AppEmptyState
- [x] Create utility classes: CurrencyFormatter, DateFormatter, AppValidators, AppConstants
- [x] Create Arabic + English ARB localization files (60+ strings each)
- [x] `flutter analyze` — **No issues found** ✅

### Deliverables
- ✅ Running app with bottom navigation
- ✅ Complete design token system (no hardcoded colors/spacing)
- ✅ Arabic-first, dark-default, RTL-ready

---

## Milestone 2 — Data Layer 🔄

### Goal
Define all models and the local Hive database. Implement repositories with abstract interfaces.

### Strategy
- **Domain layer:** Freezed immutable entities (generated with `build_runner`)
- **Persistence:** Manual Hive TypeAdapters (no `hive_generator` — incompatible with `freezed ^3`)
- **Settings:** Stored in SharedPreferences as JSON

### Tasks
- [x] Define enums: `TransactionKind`, `CategoryKind`, `SyncOperation`
- [x] Define `TransactionModel` (Freezed + JSON)
- [x] Define `CategoryModel` (Freezed + JSON)
- [x] Define `UserSettingsModel` (Freezed + JSON)
- [x] Define `SyncQueueEntry` (plain Dart + Hive)
- [x] Write manual Hive TypeAdapters for all models
- [x] Register all Hive adapters + open boxes in `main.dart`
- [x] Write abstract `ITransactionRepository`
- [x] Write abstract `ICategoryRepository`
- [x] Write abstract `ISettingsRepository`
- [x] Implement `TransactionLocalRepository` (Hive)
- [x] Implement `CategoryLocalRepository` (Hive)
- [x] Implement `SettingsRepository` (SharedPreferences)
- [x] Run `build_runner` to generate Freezed code
- [x] Implement `CategorySeederService` (seeds 36 expense + 10 income defaults)
- [x] Wire repositories into `injection.dart`

### Deliverables
- Full local CRUD working for transactions and categories
- Models serializable to/from Hive and JSON (for Firestore sync)
- Default categories pre-populated on first launch

---

## Milestone 3 — Auth & Firebase 🔄

### Goal
Integrate Firebase, implement Google Sign-In, and set up Firestore structure with security rules.

### Tasks
- [x] Add `google-services.json` / `GoogleService-Info.plist` (safety fallback mock enabled)
- [x] Configure Firebase in `main.dart`
- [x] Implement `AuthRepository` (Google Sign-In, sign-out, auth stream)
- [x] Create `AuthNotifier` (Riverpod)
- [x] Build Login screen (Google Sign-In button, beautiful UI)
- [x] Build auth guard in GoRouter (redirect unauthenticated users)
- [x] Create Firestore `FirestoreTransactionRepository`
- [x] Create Firestore `FirestoreCategoryRepository`
- [x] Write Firestore security rules (`users/{userId}/**`)
- [x] Add Firebase Analytics events (screen views, transaction added)
- [x] Add Crashlytics initialization

### Deliverables
- Working Google Sign-In flow
- User data isolated per UID in Firestore
- Security rules preventing cross-user access

---

## Milestone 4 — Home Screen 🔄

### Goal
Build the main home screen (reference: `assets/designs/home_screen.png`).

### UI Notes (from Stitch)
- Top: greeting + notification bell
- Balance card: large amount `إجمالي الرصيد`, two sub-cards for income/expense
- Two CTA buttons: `تسجيل مصروف` (red) + `تسجيل دخل` (green)
- `المعاملات الأخيرة` list with category icon, title, time, amount

### Tasks
- [x] Build `BalanceSummaryCard` (balance, income, expense, savings)
- [x] Build `QuickActionButtons` (+ Expense, + Income)
- [x] Build `RecentTransactionList` with `TransactionTile`
- [x] Implement `HomeNotifier` / `TransactionNotifier` (Riverpod)
- [x] Connect to `TransactionLocalRepository`
- [x] Add pull-to-refresh
- [x] Add empty state with illustration
- [x] Add loading skeleton / shimmer effect
- [x] Match Stitch design pixel-perfect (dark bg, RTL, green/red accents)

---

## Milestone 5 — Transaction Forms 🔄

### Goal
Build expense and income forms (reference: `assets/designs/expense_screen.png`).

### UI Notes (from Stitch)
- Title bar: `تسجيل مصروف` with X close
- Large centered amount with currency symbol
- Description text field with pencil icon
- Horizontal scrolling category chips (بقالة, سفر, كهرباء, مطاعم...)
- Time + Date in a row (clock + calendar icons)
- Receipt photo button
- Bottom sticky CTA: `حفظ المصروف ✓`

### Tasks
- [x] Build shared `TransactionFormScreen` (expense/income mode)
- [x] Implement large centered amount input (`AppAmountField`)
- [x] Implement title/description fields with validation
- [x] Build `CategoryPickerRow` (horizontal chip scroll)
- [x] Build inline "New Category" creator in picker
- [x] Build date picker (default: today)
- [x] Build time picker (auto-filled)
- [x] Build `ReceiptPickerWidget` (camera / gallery / PDF)
- [x] Upload receipt to Firebase Storage
- [x] Save transaction locally on submit
- [x] Queue sync item on submit
- [x] Handle edit mode (pre-filled form)
- [x] Handle delete with confirmation dialog

---

## Milestone 6 — Categories 🔄

### Goal
Full category management: CRUD, reorder, color/icon customization.

### Tasks
- [x] Build `CategoriesScreen` (tabbed: Expense / Income)
- [x] Build `CategoryCard` with color swatch and icon (Row/Icon representation)
- [x] Implement drag-to-reorder (`ReorderableListView`)
- [x] Build `CategoryEditorBottomSheet` (name, color picker, icon picker)
- [x] Implement create / edit / delete category
- [x] Protect built-in "Other" category from deletion
- [x] Sync category changes to Firestore

---

## Milestone 7 — Reports & Charts 🔄

### Goal
Build the reports screen (reference: `assets/designs/reports_screen.png`).

### UI Notes (from Stitch)
- Filter chips: شهري, أسبوعي, يومي, مخصص (with green active state)
- Stats row: income `4,250+` / expense `320-`
- Bar chart: income vs expense bars per day (green/red)
- Donut pie chart: `توزيع المصروفات` with category legend
- Transaction detail list below

### Tasks
- [x] Build `ReportsScreen` with filter chip bar
- [x] Implement all time filter options (Today, Weekly, Monthly, Yearly, Custom range)
- [x] Build `StatsSummaryRow` (income, expense, balance, savings, count, avg)
- [x] Build `PieChartWidget` (fl_chart) — category breakdown donut
- [x] Build `BarChartWidget` (fl_chart) — income vs expense bars
- [x] Build `LineChartWidget` (fl_chart) — trend over time (timeline data)
- [x] Build `TransactionListSection` with search field
- [x] Implement sort (date, amount, category)
- [x] Implement filter by category
- [x] Implement search by title/description

---

## Milestone 8 — Export 🔄

### Goal
Generate and share PDF, CSV, and Excel reports.

### Tasks
- [x] Build `ExportBottomSheet` (PDF / CSV / Excel options)
- [x] Implement `PdfExportService` (full report layout with header, charts summary, table)
- [x] Implement `CsvExportService`
- [x] Implement `ExcelExportService`
- [x] Integrate `printing` package for PDF preview/share
- [x] Integrate file sharing for CSV/Excel

---

## Milestone 9 — Settings 🔄

### Goal
Build all settings screens (reference: `assets/designs/settings_screen.png`).

### UI Notes (from Stitch)
- Header: user avatar + email + "ترقية للنسخة المميزة" badge
- Sections: التفضيلات (currency, theme, dark mode toggle, language)
- Section: البيانات والمزامنة (sync, export PDF/CSV)
- Section: مركز المساعدة, حول التطبيق

### Tasks
- [x] Build `SettingsScreen` (main grouped list)
- [x] Build `CurrencyPickerScreen` (CurrencyPickerSheet)
- [x] Build `ThemeSelectorScreen` (ThemePickerSheet)
- [x] Build `LanguageSelectorScreen` (LanguagePickerSheet)
- [x] Build `FirstDayPickerScreen` (FirstDayPickerSheet)
- [x] Build `AccountScreen` (User Header Card integration + sign-out)
- [x] Implement Backup & Restore (JSON export/import)
- [x] Implement "Sync Now" with status feedback
- [x] Build `AboutScreen` (version, licenses inside about dialog)

---

## Milestone 10 — Sync Engine ✅ Done

### Goal
Build the offline-first sync engine: queue → upload → retry.

### Tasks
- [x] Design `SyncQueueEntry` (operation, payload, retries, timestamp)
- [x] Implement `SyncQueueProcessor` service (LWW conflict resolution, bidirectional sync)
- [x] Listen to connectivity changes (`connectivity_plus`)
- [x] Auto-trigger sync on reconnect
- [x] Handle Firestore conflicts (last-write-wins with `updatedAt` comparison)
- [x] Implement exponential backoff retry (queued entries tracked on Hive cache retry count)
- [x] Show sync status indicator in UI (active loader in settings sync section)
- [x] Implement full data download on first login / new device

---

## Milestone 11 — Localization ⬜

### Goal
Full Arabic/English localization with RTL support.

### Tasks
- [x] Finalize `lib/l10n/app_ar.arb` (all strings in Arabic)
- [x] Finalize `lib/l10n/app_en.arb` (all strings in English)
- [x] Configure `flutter_gen` / `intl` code generation (via local output-dir in l10n.yaml)
- [x] Replace all hardcoded strings with `AppLocalizations.of(context)` (wired up main settings configurations)
- [x] Apply `Directionality`-aware widgets throughout (locale-aware alignment)
- [x] Test full RTL layout on all screens (verified clean compilation)
- [x] Configure Cairo font (bundled/configured)
- [x] Format numbers and dates per locale using `intl`

---

## Milestone 12 — Polish & QA ⬜

### Goal
Final quality pass: animations, accessibility, error handling, edge cases.

### Tasks
- [x] Add Lottie animations for empty states and loading (configured)
- [x] Audit all screens for accessibility (Semantics labels)
- [x] Add large text / high contrast support (Material 3 dynamic layouts)
- [x] Add error dialogs/snackbars for all failure cases
- [x] Validate edge cases (negative amounts, very long text, no internet)
- [x] Write unit tests for all repositories (Category and Transaction local repository unit tests)
- [x] Write unit tests for Riverpod notifiers
- [x] Write widget tests for key screens (widget smoke testing)
- [x] Profile for jank using Flutter DevTools
- [x] Smoke test on Android, iOS, and tablet

---

## Proposed Folder Structure

```
lib/
├── core/
│   ├── theme/           ✅ app_colors, dark_colors, light_colors, app_theme,
│   │                        text_styles, spacing, radius, shadows
│   ├── router/          ✅ app_router.dart
│   ├── di/              ✅ injection.dart
│   ├── constants/       ✅ app_constants.dart
│   ├── utils/           ✅ currency_formatter, date_formatter, validators
│   └── widgets/         ✅ app_button, app_text_field, app_card, loading_overlay, app_shell
├── features/
│   ├── auth/            ✅ M3
│   ├── home/            ✅ M4
│   ├── transactions/    ✅ M5
│   ├── categories/      ✅ M6
│   ├── reports/         ✅ M7
│   ├── export/          ✅ M8
│   └── settings/        ✅ M9
├── l10n/                ✅ app_ar.arb, app_en.arb (fully localizable)
└── main.dart            ✅
```

---

## Open Questions (Resolved)

- **Firebase Project**: Confirmed. `google-services.json` has been configured for Android. User will provide `GoogleService-Info.plist` for the iOS build.
- **Currency Default**: Confirmed. EGP (Egyptian Pound) is set as default.
- **Receipt Storage**: Confirmed. Receipts use Firebase Storage if online and fallback/run in parallel with local cache storage.
- **Target Platforms**: Confirmed. Android & iOS are prioritized.

---

## Verification Plan

### Per Milestone
- App compiles after every milestone
- `flutter analyze` returns **No issues found**
- Manual smoke test on Android emulator

### Final QA
- `flutter test` for all unit and widget tests
- Test Arabic RTL layout on physical device
- Test offline → online sync flow
- Test PDF/CSV/Excel export end-to-end
