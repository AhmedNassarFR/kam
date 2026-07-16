# كام (Kam) --- Complete Flutter Project Specification

> **Purpose:** Build a production-ready Flutter application for tracking
> personal income and expenses with an offline-first architecture,
> Firebase synchronization, bilingual support (Arabic/English),
> beautiful reporting, and a centralized design system.

## Vision

Kam ("كام" = "How much?") helps users record spending and earnings in
seconds, then understand exactly where their money goes through reports,
analytics, and printable summaries.

## Core Goals

-   Extremely fast transaction entry.
-   Offline-first (local storage first, cloud sync second).
-   Beautiful Material 3 UI.
-   Arabic-first with full RTL support.
-   English localization included.
-   Clean Architecture.
-   Production-ready code.

## Technology

-   Flutter (latest)
-   Clean Architecture
-   Riverpod
-   GoRouter
-   GetIt
-   Hive (primary local DB)
-   SharedPreferences (settings/cache)
-   Firebase Core
-   Firebase Auth (Google Sign-In)
-   Cloud Firestore
-   Firebase Storage
-   Firebase Analytics
-   Crashlytics

## Main Navigation

Bottom navigation with: 1. Home 2. Reports 3. Settings

## Home

Display: - Current balance - Income this period - Expense this period -
Net savings

Primary actions: - Record Expense - Record Income

### Expense Form

Fields: - Title (required) - Description (optional) - Amount
(required) - Category (default = Other) - Date (default = today) - Time
(auto) - Receipt image/PDF (optional)

Allow creating a new category directly from the form.

### Income Form

Same fields, but uses income categories.

## Default Expense Categories

Electricity, Water, Gas, Internet, Mobile, Rent, Mortgage, Groceries,
Restaurants, Coffee, Transportation, Fuel, Car Maintenance, Healthcare,
Pharmacy, Doctor, Education, Clothing, Shopping, Entertainment, Travel,
Subscriptions, Insurance, Savings, Charity, Family, Kids, Pets, Taxes,
Home Maintenance, Furniture, Electronics, Personal Care, Gym, Sports,
Other.

## Default Income Categories

Salary, Freelance, Business, Investment, Gift, Bonus, Refund, Rental
Income, Side Gig, Other.

All categories are editable, reorderable, color-customizable, optionally
have icons, and can be created/deleted.

## Reports

Filters: - Today - Yesterday - Daily - Weekly - Monthly - Yearly - Last
7 days - Last 30 days - This month - Last month - This year - Custom
date range

Show: - Income - Expenses - Balance - Savings - Transaction count -
Average daily spending - Highest expense - Highest income - Largest
category - Category totals

Charts: - Pie chart - Bar chart - Line chart - Income vs Expense

Transaction list with search/sort/filter.

Export: - PDF - CSV - Excel

PDF contains: - User - Period - Income summary - Expense summary -
Category breakdown - Transaction table - Totals - Notes

## Settings

-   Expense categories
-   Income categories
-   First day of financial month
-   Currency (EGP, USD, EUR, SAR, AED, Custom)
-   Theme (Dark default, Light, System)
-   Language (Arabic/English)
-   Google account
-   Backup/Restore
-   Sync now
-   Export/Import
-   About

## Localization

Arabic default. Full RTL. All strings localized. Proper Arabic
translations.

## Offline-first

Every transaction: 1. Save locally. 2. Queue sync. 3. Upload to
Firestore automatically. 4. Retry failures.

Never lose user data.

## Firebase Structure

users/{userId}/ - settings - transactions - expenseCategories -
incomeCategories - attachments

## Design System

No hardcoded colors, spacing, radius, shadows or text styles.

Structure:

``` text
lib/core/theme/
  app_colors.dart
  dark_colors.dart
  light_colors.dart
  app_theme.dart
  text_styles.dart
  spacing.dart
  radius.dart
  shadows.dart
```

Use AppColors.\* everywhere instead of Colors.\*.

Centralize: - Colors - Typography - Spacing - Radius - Shadows

Changing one value updates the whole application.

Dark theme is the primary theme.

## UI

Inspired by: - Revolut - Google Wallet - Apple Wallet - Linear -
Material 3

Smooth animations, rounded cards, premium appearance.

## Accessibility

-   Screen reader support
-   Large text
-   RTL
-   High contrast

## Security

-   Firebase Auth
-   Firestore Security Rules
-   Validation
-   Safe local storage

## Future-ready

Architecture should support: - Budgets - Recurring transactions -
Installments - Loans - Multiple wallets - Family sharing - OCR
receipts - Voice input - AI insights

## Required Packages

flutter_riverpod, go_router, get_it, hive, hive_flutter,
shared_preferences, firebase_core, firebase_auth, cloud_firestore,
firebase_storage, google_sign_in, connectivity_plus, intl,
flutter_localizations, fl_chart, pdf, printing, excel, csv, file_picker,
image_picker, permission_handler, uuid, freezed, json_serializable,
build_runner, flutter_animate, lottie, cached_network_image.

## Coding Requirements

-   Feature-first structure
-   SOLID
-   Repository pattern
-   Reusable widgets
-   Production-ready
-   Well documented
-   No duplicated code
-   Maintainable
-   Responsive (Android, iOS, Tablets, Web)

## Final Instruction for the AI

Build the complete application end-to-end. Generate all folders, models,
repositories, services, providers, localization files, Firebase
integration, UI screens, reusable widgets, themes, routing, validation,
synchronization, exports, and reports. Deliver clean, scalable,
production-quality Flutter code with no placeholders.
