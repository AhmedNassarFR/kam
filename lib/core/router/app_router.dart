import 'package:flutter/foundation.dart';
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

final routerProvider = Provider<GoRouter>((ref) {
  // One router for the app's lifetime: auth changes re-run redirect instead
  // of rebuilding it, which would throw away the navigation stack.
  final authChanges = ValueNotifier(0);
  ref.listen(authProvider, (_, _) => authChanges.value++);
  ref.onDispose(authChanges.dispose);

  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: authChanges,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final atLogin = state.uri.path == AppRoutes.login;

      if (auth.valueOrNull == null) {
        if (auth.isLoading) return null;
        return atLogin ? null : AppRoutes.login;
      }
      return atLogin ? AppRoutes.home : null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomeScreen()),
          ),
          GoRoute(
            path: AppRoutes.reports,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ReportsScreen()),
          ),
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsScreen()),
          ),
        ],
      ),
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
        builder: (context, state) => TransactionFormScreen(
          isExpense: true,
          transactionId: state.extra as String?,
        ),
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
