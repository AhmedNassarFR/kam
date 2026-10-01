import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../firebase_options.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:kam/core/services/analytics_service.dart';
import 'package:kam/core/services/sms_service.dart';
import 'package:kam/core/services/biometric_service.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../../features/transactions/data/models/transaction_model.dart';
import '../../features/transactions/data/models/transaction_hive_adapter.dart';
import '../../features/transactions/data/repositories/transaction_local_repository.dart';
import '../../features/transactions/data/repositories/firestore_transaction_repository.dart';
import '../../features/transactions/domain/repositories/i_transaction_repository.dart';
import '../../features/categories/data/models/category_model.dart';
import '../../features/categories/data/models/category_hive_adapter.dart';
import '../../features/categories/data/repositories/category_local_repository.dart';
import '../../features/categories/data/repositories/firestore_category_repository.dart';
import '../../features/categories/data/repositories/category_seeder_service.dart';
import '../../features/categories/domain/repositories/i_category_repository.dart';
import '../../features/settings/data/settings_repository.dart';
import '../sync/sync_queue_processor.dart';
import '../../features/settings/domain/i_settings_repository.dart';
import '../../features/auth/domain/repositories/i_auth_repository.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../sync/sync_queue_entry.dart';
import '../sync/sync_queue_hive_adapter.dart';

/// Global GetIt service locator instance.
final GetIt getIt = GetIt.instance;

/// Configure all dependencies.
/// Must be called after Hive is initialized in [main].
Future<void> configureDependencies() async {
  // ── SharedPreferences ─────────────────────────────────────────────────────
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);

  // ── Hive: Register Adapters ───────────────────────────────────────────────
  if (!Hive.isAdapterRegistered(AppConstants.transactionTypeId)) {
    Hive.registerAdapter(TransactionModelAdapter());
  }
  if (!Hive.isAdapterRegistered(AppConstants.categoryTypeId)) {
    Hive.registerAdapter(CategoryModelAdapter());
  }
  if (!Hive.isAdapterRegistered(AppConstants.syncQueueTypeId)) {
    Hive.registerAdapter(SyncQueueEntryAdapter());
  }

  // ── Hive: Open Boxes ──────────────────────────────────────────────────────
  await Hive.openBox<TransactionModel>(AppConstants.transactionsBox);
  await Hive.openBox<CategoryModel>(AppConstants.categoriesBox);
  await Hive.openBox<SyncQueueEntry>(AppConstants.syncQueueBox);

  // ── Repositories ──────────────────────────────────────────────────────────
  getIt.registerLazySingleton<ITransactionRepository>(
    () => TransactionLocalRepository(),
  );
  getIt.registerLazySingleton<ICategoryRepository>(
    () => CategoryLocalRepository(),
  );
  getIt.registerLazySingleton<ISettingsRepository>(
    () => SettingsRepository(prefs),
  );

  final bool isFirebaseAvailable = Firebase.apps.isNotEmpty;
  final authRepository = AuthRepository(
    firebaseAuth: isFirebaseAvailable ? FirebaseAuth.instance : null,
  );
  // If Firebase is not available, we automatically run in mock mode
  if (!isFirebaseAvailable) {
    authRepository.enableMock(true);
  }
  getIt.registerLazySingleton<IAuthRepository>(() => authRepository);

  getIt.registerLazySingleton<FirestoreTransactionRepository>(
    () => FirestoreTransactionRepository(
      firestore: isFirebaseAvailable ? FirebaseFirestore.instance : null,
    ),
  );
  getIt.registerLazySingleton<FirestoreCategoryRepository>(
    () => FirestoreCategoryRepository(
      firestore: isFirebaseAvailable ? FirebaseFirestore.instance : null,
    ),
  );

  // ── Services ──────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<AnalyticsService>(
    () => AnalyticsService(
      analytics: isFirebaseAvailable ? FirebaseAnalytics.instance : null,
    ),
  );

  getIt.registerLazySingleton<CategorySeederService>(
    () => CategorySeederService(getIt<ICategoryRepository>()),
  );

  getIt.registerLazySingleton<SmsService>(
    () => SmsService(prefs),
  );

  getIt.registerLazySingleton<BiometricService>(
    () => BiometricService(prefs),
  );

  // ── Milestone 10: Sync Queue Processor ───────────────────────────────────
  getIt.registerLazySingleton<SyncQueueProcessor>(
    () => SyncQueueProcessor(),
  );
}

/// Initialize Hive and run dependency injection.
/// Call this before [runApp].
Future<void> initApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization failed: $e (running with mock Auth/Storage)');
  }
  if (Platform.environment.containsKey('FLUTTER_TEST')) {
    Hive.init('.');
  } else {
    await Hive.initFlutter();
  }
  await configureDependencies();

  // Seed default categories on first launch
  final seeder = getIt<CategorySeederService>();
  await seeder.seedIfNeeded();

  // Trigger local queue processor on launch
  getIt<SyncQueueProcessor>();
}
