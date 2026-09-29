import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/spacing.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/home_provider.dart';
import '../widgets/balance_summary_card.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/sms_service.dart';
import '../widgets/quick_action_buttons.dart';
import '../widgets/recent_transaction_list.dart';

/// The primary landing screen of KAM.
/// Shows current balance, income/expense summaries, quick actions, and recent transaction log.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: _onAppResume,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final smsService = getIt<SmsService>();
      final granted = await smsService.requestPermissions();
      if (granted) {
        if (!smsService.isEnabled) {
          await smsService.setEnabled(true);
        }
        if (smsService.isBackgroundServiceEnabled) {
          await smsService.startBackgroundService();
        }
        await _syncPendingAndRecentSms();
      }
    });
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  void _onAppResume() {
    _syncPendingAndRecentSms();
  }

  Future<void> _syncPendingAndRecentSms() async {
    final smsService = getIt<SmsService>();
    if (!smsService.isEnabled) return;

    final pendingCount = await smsService.processPendingBackgroundSms();
    final recentCount = await smsService.autoSyncRecentBankSms();

    if ((pendingCount > 0 || recentCount > 0) && mounted) {
      ref.invalidate(transactionsStreamProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final homeState = ref.watch(homeStateProvider);
    final authState = ref.watch(authProvider);

    final user = authState.valueOrNull;
    final userName = user?.displayName ?? localizations.valuedGuest;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          // Reactively refresh the transactions stream provider
          ref.invalidate(transactionsStreamProvider);
          // Wait briefly for completion
          await ref.read(transactionsStreamProvider.future);
        },
        color: AppColors.primary,
        backgroundColor: Theme.of(context).colorScheme.surface,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── App Header Bar ───────────────────────────────────────────────
            SliverAppBar(
              floating: false,
              pinned: true,
              backgroundColor: Theme.of(context).colorScheme.surface,
              elevation: 0,
              centerTitle: false,
              title: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Bell icon on the left (Stitch screen alignment)
                    IconButton(
                      icon: Icon(
                        Icons.notifications_none_rounded,
                        color: Theme.of(context).colorScheme.onSurface,
                        size: 26,
                      ),
                      onPressed: () {
                        // TODO: Implement notifications log
                      },
                    ),

                    // Greeting on the right
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          localizations.welcomeBack,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          userName,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Scrollable Body Content ──────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.md,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  [
                    const SizedBox(height: AppSpacing.lg),

                    // ── Balance Summary Card Widget ──────────────────────────
                    BalanceSummaryCard(
                      totalBalance: homeState.totalBalance,
                      totalIncome: homeState.totalIncome,
                      totalExpense: homeState.totalExpense,
                    ),

                    const SizedBox(height: AppSpacing.xl2),

                    // ── Quick Action Buttons Widget ──────────────────────────
                    const QuickActionButtons(),

                    const SizedBox(height: AppSpacing.xl3),

                    // ── Recent Transaction List Widget ───────────────────────
                    RecentTransactionList(
                      transactions: homeState.recentTransactions,
                      isLoading: homeState.isLoading,
                    ),

                    const SizedBox(height: AppSpacing.xl3),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
