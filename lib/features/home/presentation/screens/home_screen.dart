import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/sms_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/home_provider.dart';
import '../widgets/balance_summary_card.dart';
import '../widgets/quick_action_buttons.dart';
import '../widgets/recent_transaction_list.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final AppLifecycleListener _lifecycleListener;
  final SmsService _sms = getIt<SmsService>();

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(onResume: _importDetected);
    WidgetsBinding.instance.addPostFrameCallback((_) => _startTracking());
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  Future<void> _startTracking() async {
    if (!_sms.isEnabled) return;
    if (_sms.isBackgroundServiceEnabled) {
      await _sms.startBackgroundService();
    }
    await _importDetected();
  }

  Future<void> _importDetected() async {
    if (!_sms.isEnabled) return;
    final pending = await _sms.processPendingBackgroundSms();
    final recent = await _sms.autoSyncRecentBankSms();
    if (pending + recent > 0 && mounted) {
      ref.invalidate(transactionsStreamProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.kam;
    final home = ref.watch(homeStateProvider);
    final currency = ref.watch(settingsNotifierProvider).currency;
    final userName =
        ref.watch(authProvider).valueOrNull?.displayName ?? l10n.valuedGuest;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: p.textPrimary,
        backgroundColor: p.card,
        onRefresh: () async {
          await _importDetected();
          ref.invalidate(transactionsStreamProvider);
          await ref.read(transactionsStreamProvider.future);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.md,
            AppSpacing.screenPadding,
            AppSpacing.navBarClearance,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.welcomeBack,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: p.textSecondary,
                        ),
                      ),
                      Text(
                        userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.headlineLarge.copyWith(
                          color: p.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                AppIconButton(
                  icon: Icons.sms_outlined,
                  tooltip: l10n.smsTracking,
                  onPressed: () => context.push(AppRoutes.smsSettings),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl2),
            BalanceSummaryCard(
              totalBalance: home.totalBalance,
              totalIncome: home.totalIncome,
              totalExpense: home.totalExpense,
              currency: currency,
            ),
            const SizedBox(height: AppSpacing.md),
            const QuickActionButtons(),
            RecentTransactionList(
              transactions: home.recentTransactions,
              isLoading: home.isLoading,
              currency: currency,
            ),
          ],
        ),
      ),
    );
  }
}
