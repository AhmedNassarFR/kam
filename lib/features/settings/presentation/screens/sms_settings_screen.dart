import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/sms_service.dart';
import '../../../../core/services/sms_transaction_parser.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/sms_sheets.dart';

/// Automatic tracking of bank messages: the switches and permissions it needs,
/// which senders count, example messages, and importing older messages.
class SmsSettingsScreen extends ConsumerStatefulWidget {
  const SmsSettingsScreen({super.key});

  @override
  ConsumerState<SmsSettingsScreen> createState() => _SmsSettingsScreenState();
}

class _SmsSettingsScreenState extends ConsumerState<SmsSettingsScreen>
    with WidgetsBindingObserver {
  final SmsService _sms = getIt<SmsService>();

  late bool _enabled = _sms.isEnabled;
  late bool _serviceEnabled = _sms.isBackgroundServiceEnabled;
  late List<String> _senders = List.of(_sms.selectedSenders);
  late List<SmsExample> _examples = _sms.examples;

  bool _serviceRunning = false;
  bool _notificationsAllowed = true;
  bool _listenerGranted = false;
  bool _batteryUnrestricted = false;

  bool _syncing = false;
  bool _scanning = false;
  bool _importing = false;
  List<ParsedBankTransaction> _found = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The user comes back from a system settings page; read what they chose.
    if (state == AppLifecycleState.resumed) _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    final results = await Future.wait([
      _sms.isBackgroundServiceRunning(),
      _sms.isNotificationPermissionGranted(),
      _sms.isNotificationListenerGranted(),
      _sms.isIgnoringBatteryOptimizations(),
    ]);
    if (!mounted) return;
    setState(() {
      _serviceRunning = results[0];
      _notificationsAllowed = results[1];
      _listenerGranted = results[2];
      _batteryUnrestricted = results[3];
    });
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _setEnabled(bool value) async {
    final l10n = AppLocalizations.of(context)!;
    if (value && !await _sms.requestPermissions()) {
      if (mounted) _toast(l10n.smsPermissionNeeded);
      return;
    }
    await _sms.setEnabled(value);
    if (!mounted) return;
    setState(() => _enabled = value);
    await _refreshStatus();
  }

  Future<void> _setServiceEnabled(bool value) async {
    await _sms.setBackgroundServiceEnabled(value);
    if (!mounted) return;
    setState(() {
      _serviceEnabled = value;
      _enabled = _sms.isEnabled;
    });
    // The service reports itself running a moment after it is started.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await _refreshStatus();
  }

  Future<void> _allowNotifications() async {
    await _sms.requestNotificationPermission();
    await _refreshStatus();
  }

  Future<void> _syncNow() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _syncing = true);
    try {
      final imported =
          await _sms.processPendingBackgroundSms() +
          await _sms.autoSyncRecentBankSms();
      if (!mounted) return;
      if (imported > 0) ref.invalidate(transactionsStreamProvider);
      _toast(imported > 0 ? l10n.smsImported(imported) : l10n.smsNothingNew);
    } catch (e) {
      if (mounted) _toast(l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _testNotification({required bool isExpense}) async {
    final l10n = AppLocalizations.of(context)!;
    if (!_notificationsAllowed) {
      await _allowNotifications();
      if (!mounted) return;
      if (!_notificationsAllowed) {
        _toast(l10n.smsNotificationsOffDesc);
        return;
      }
    }
    final settings = ref.read(settingsNotifierProvider);
    await _sms.showTransactionPushNotification(
      amount: isExpense ? 250 : 1500,
      currency: settings.currency,
      isExpense: isExpense,
      details: isExpense
          ? l10n.smsTestExpenseDetails
          : l10n.smsTestIncomeDetails,
      language: settings.language == AppLanguage.arabic ? 'ar' : 'en',
    );
  }

  Future<void> _addSender() async {
    final sender = await showAppSheet<String>(
      context,
      builder: (_) => const AddSenderSheet(),
    );
    if (sender == null) return;
    await _sms.addSender(sender);
    if (mounted) setState(() => _senders = List.of(_sms.selectedSenders));
  }

  Future<void> _addSenderFromPhone() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _scanning = true);
    final onPhone = await _sms.getPhoneSmsSenders();
    if (!mounted) return;
    setState(() => _scanning = false);

    if (onPhone.isEmpty) {
      _toast(l10n.smsNoSendersOnPhone);
      return;
    }
    final sender = await showAppSheet<String>(
      context,
      builder: (_) => PhoneSendersSheet(senders: onPhone, added: _senders),
    );
    if (sender == null) return;
    await _sms.addSender(sender);
    if (mounted) setState(() => _senders = List.of(_sms.selectedSenders));
  }

  Future<void> _removeSender(String sender) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await confirmDestructive(
      context,
      title: l10n.smsRemoveSenderTitle,
      message: l10n.smsRemoveSenderConfirm(sender),
    );
    if (!confirmed) return;
    await _sms.removeSender(sender);
    if (!mounted) return;
    setState(() => _senders = List.of(_sms.selectedSenders));
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.smsSenderRemoved(sender)),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () async {
              await _sms.addSender(sender);
              if (mounted) {
                setState(() => _senders = List.of(_sms.selectedSenders));
              }
            },
          ),
        ),
      );
  }

  Future<void> _addExample() async {
    final example = await showAppSheet<SmsExample>(
      context,
      builder: (_) => const AddExampleSheet(),
    );
    if (example == null) return;
    await _sms.addExample(example);
    if (mounted) setState(() => _examples = _sms.examples);
  }

  Future<void> _removeExample(SmsExample example) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await confirmDestructive(
      context,
      title: l10n.smsRemoveExampleTitle,
      message: l10n.smsRemoveExampleConfirm,
    );
    if (!confirmed) return;
    await _sms.removeExample(example);
    if (!mounted) return;
    setState(() => _examples = _sms.examples);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.smsExampleRemoved),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () async {
              await _sms.addExample(example);
              if (mounted) setState(() => _examples = _sms.examples);
            },
          ),
        ),
      );
  }

  Future<void> _scanInbox() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _scanning = true;
      _found = const [];
    });
    try {
      final found = await _sms.scanBankTransactions(
        senders: _senders,
        limit: 150,
      );
      if (!mounted) return;
      setState(() => _found = found);
      if (found.isEmpty) _toast(l10n.smsScanEmpty);
    } catch (e) {
      if (mounted) _toast(l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _importFound() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _importing = true);
    try {
      final count = await _sms.importTransactions(_found);
      ref.invalidate(transactionsStreamProvider);
      if (!mounted) return;
      setState(() => _found = const []);
      _toast(count > 0 ? l10n.smsImported(count) : l10n.smsNothingNew);
    } catch (e) {
      if (mounted) _toast(l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.kam;
    final locale = Localizations.localeOf(context).languageCode;
    final currency = ref.watch(settingsNotifierProvider).currency;
    final spending = _examples
        .where((e) => e.kind == TransactionKind.expense)
        .toList();
    final income = _examples
        .where((e) => e.kind == TransactionKind.income)
        .toList();

    return AppScaffold(
      appBar: ScreenHeader(
        title: l10n.smsTracking,
        actions: [
          if (_syncing)
            const Padding(
              padding: EdgeInsets.all(11),
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            AppIconButton(
              icon: Icons.sync_rounded,
              tooltip: l10n.syncNow,
              onPressed: _enabled ? _syncNow : null,
            ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.sm,
              AppSpacing.screenPadding,
              0,
            ),
            sliver: SliverList.list(
              children: [
                AppCard(
                  strong: true,
                  child: _SwitchRow(
                    title: l10n.smsAutoTrack,
                    subtitle: l10n.smsAutoTrackDesc,
                    value: _enabled,
                    onChanged: _setEnabled,
                  ),
                ),
                SectionLabel(l10n.smsBackgroundSection),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: _SwitchRow(
                          title: l10n.smsKeepRunning,
                          subtitle: _serviceRunning
                              ? l10n.smsServiceRunning
                              : l10n.smsServiceStopped,
                          subtitleColor: _serviceRunning ? p.income : null,
                          value: _serviceEnabled,
                          onChanged: _setServiceEnabled,
                        ),
                      ),
                      Divider(color: p.divider),
                      _PermissionRow(
                        icon: Icons.battery_charging_full_rounded,
                        title: l10n.allowBackground,
                        subtitle: _batteryUnrestricted
                            ? l10n.allowBackgroundOn
                            : l10n.allowBackgroundOff,
                        granted: _batteryUnrestricted,
                        actionLabel: l10n.smsAllow,
                        onAction: () async {
                          await _sms.requestIgnoreBatteryOptimizations();
                          await _refreshStatus();
                        },
                      ),
                      Divider(color: p.divider),
                      _PermissionRow(
                        icon: Icons.notifications_none_rounded,
                        title: l10n.smsNotifications,
                        subtitle: _notificationsAllowed
                            ? l10n.smsNotificationsOn
                            : l10n.smsNotificationsOffDesc,
                        granted: _notificationsAllowed,
                        actionLabel: l10n.smsAllow,
                        onAction: _allowNotifications,
                      ),
                      Divider(color: p.divider),
                      _PermissionRow(
                        icon: Icons.bolt_rounded,
                        title: l10n.smsInstaPay,
                        subtitle: l10n.smsInstaPayDesc,
                        granted: _listenerGranted,
                        actionLabel: l10n.smsAllow,
                        onAction: _sms.requestNotificationListenerPermission,
                      ),
                    ],
                  ),
                ),
                SectionLabel(l10n.smsSenders),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.smsSendersDesc,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: p.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (_senders.isEmpty)
                        Text(
                          l10n.smsNoSenders,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: p.textMuted,
                          ),
                        )
                      else
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            for (final sender in _senders)
                              InputChip(
                                label: Text(sender),
                                deleteIcon: const Icon(
                                  Icons.close_rounded,
                                  size: 16,
                                ),
                                deleteButtonTooltipMessage: l10n.delete,
                                onDeleted: () => _removeSender(sender),
                              ),
                          ],
                        ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: l10n.smsAddSender,
                              icon: Icons.add_rounded,
                              onPressed: _addSender,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppButton(
                              label: l10n.smsFromPhone,
                              icon: Icons.smartphone_rounded,
                              variant: AppButtonVariant.secondary,
                              onPressed: _scanning ? null : _addSenderFromPhone,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SectionLabel(l10n.smsExamples),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.smsExamplesDesc,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: p.textSecondary,
                        ),
                      ),
                      for (final (label, group, color) in [
                        (l10n.smsSpending, spending, p.expense),
                        (l10n.income, income, p.income),
                      ])
                        if (group.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            label,
                            style: AppTextStyles.titleSmall.copyWith(
                              color: color,
                            ),
                          ),
                          for (final example in group)
                            _ExampleRow(
                              example: example,
                              currency: currency,
                              onDelete: () => _removeExample(example),
                            ),
                        ],
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: l10n.smsAddExample,
                        icon: Icons.add_rounded,
                        variant: AppButtonVariant.secondary,
                        onPressed: _addExample,
                      ),
                    ],
                  ),
                ),
                SectionLabel(l10n.smsPastMessages),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.smsPastMessagesDesc,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: p.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: l10n.smsScan,
                        icon: Icons.manage_search_rounded,
                        variant: AppButtonVariant.secondary,
                        isLoading: _scanning,
                        onPressed: _enabled ? _scanInbox : null,
                      ),
                      if (_found.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(
                          label: l10n.smsImportFound(_found.length),
                          icon: Icons.download_done_rounded,
                          isLoading: _importing,
                          onPressed: _importFound,
                        ),
                      ],
                    ],
                  ),
                ),
                if (_found.isNotEmpty) const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
            ),
            sliver: SliverList.builder(
              itemCount: _found.length,
              itemBuilder: (context, index) {
                final tx = _found[index];
                final isExpense = tx.kind.isExpense;
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tx.merchant ?? tx.displayTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleMedium.copyWith(
                                color: p.textPrimary,
                              ),
                            ),
                            Text(
                              '${tx.rawSender} · '
                              '${DateFormatter.formatRelative(tx.date, locale: locale)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        '${isExpense ? '−' : '+'}'
                        '${CurrencyFormatter.format(tx.amount, currencyCode: currency)}',
                        textDirection: TextDirection.ltr,
                        style: AppTextStyles.amount.copyWith(
                          color: isExpense ? p.textPrimary : p.income,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              0,
              AppSpacing.screenPadding,
              AppSpacing.xl2 + MediaQuery.paddingOf(context).bottom,
            ),
            sliver: SliverList.list(
              children: [
                SectionLabel(l10n.smsTest),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: l10n.smsSpending,
                        variant: AppButtonVariant.secondary,
                        onPressed: () => _testNotification(isExpense: true),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppButton(
                        label: l10n.income,
                        variant: AppButtonVariant.secondary,
                        onPressed: () => _testNotification(isExpense: false),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.subtitleColor,
  });

  final String title;
  final String subtitle;
  final Color? subtitleColor;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.titleLarge.copyWith(color: p.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTextStyles.bodySmall.copyWith(
                  color: subtitleColor ?? p.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}

/// Something the system has to allow. Shows a tick once granted, otherwise a
/// button that opens the place to grant it.
class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.granted,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool granted;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Icon(icon, size: 22, color: p.textSecondary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: p.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: p.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (granted)
            Icon(Icons.check_circle_rounded, color: p.income, size: 22)
          else
            OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _ExampleRow extends StatelessWidget {
  const _ExampleRow({
    required this.example,
    required this.currency,
    required this.onDelete,
  });

  final SmsExample example;
  final String currency;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  example.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: p.textPrimary,
                  ),
                ),
                Text(
                  l10n.smsAmountRead(
                    CurrencyFormatter.format(
                      example.amount,
                      currencyCode: currency,
                    ),
                  ),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: p.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.delete,
            icon: Icon(
              Icons.delete_outline_rounded,
              color: p.expense,
              size: 20,
            ),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
