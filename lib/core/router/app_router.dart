import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/transactions/presentation/screens/transaction_form_screen.dart';
import '../../features/categories/presentation/screens/categories_screen.dart';
import '../../features/settings/presentation/screens/sms_settings_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../widgets/app_shell.dart';

/// Route name constants.
abstract final class AppRoutes {
  static const String home = '/';
  static const String login = '/login';
  static const String reports = '/reports';
  static const String settings = '/settings';
  static const String addExpense = '/add-expense';
  static const String addIncome = '/add-income';
  static const String editTransaction = '/edit-transaction';
  static const String categories = '/categories';
  static const String smsSettings = '/sms-settings';
}

/// Exposes the GoRouter instance reactive to Auth state.
final routerProvider = Provider<GoRouter>((ref) {
  // Listen to Auth State changes for reactivity
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final user = authState.valueOrNull;
      final isLoggingIn = state.uri.path == AppRoutes.login;

      // If user is not authenticated, redirect them to the Login screen
      if (user == null) {
        // Allow loading indicator/splash if auth state is loading, otherwise go to login
        if (authState.isLoading) return null;
        return AppRoutes.login;
      }

      // If authenticated and on Login, redirect to Home
      if (isLoggingIn) {
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      // ── Login screen (outside shell) ───────────────────────────────
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),

      // ── Shell: Bottom Navigation ──────────────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.reports,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ReportsScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsScreen(),
            ),
          ),
        ],
      ),

      // ── Full-screen routes (outside shell) ───────────────────────────────
      GoRoute(
        path: AppRoutes.addExpense,
        builder: (context, state) =>
            const TransactionFormScreen(isExpense: true),
      ),
      GoRoute(
        path: AppRoutes.addIncome,
        builder: (context, state) =>
            const TransactionFormScreen(isExpense: false),
      ),
      GoRoute(
        path: AppRoutes.editTransaction,
        builder: (context, state) {
          final transactionId = state.extra as String?;
          return TransactionFormScreen(
            isExpense: true,
            transactionId: transactionId,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.categories,
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: AppRoutes.smsSettings,
        builder: (context, state) => const SmsSettingsScreen(),
      ),
    ],
  );
});
