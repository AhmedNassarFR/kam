import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_sheet.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../reports/presentation/providers/reports_provider.dart';
import '../../../reports/presentation/widgets/export_bottom_sheet.dart';
import '../providers/settings_provider.dart';
import '../widgets/appearance_section.dart';
import '../widgets/settings_pickers.dart';
import '../../domain/services/backup_restore_service.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/sync/sync_queue_processor.dart';
import '../../../../core/services/biometric_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final BiometricService _biometricService = getIt<BiometricService>();
  bool _isSyncing = false;
  late bool _isBiometricEnabled;

  @override
  void initState() {
    super.initState();
    _isBiometricEnabled = _biometricService.isBiometricEnabled;
  }

  Future<void> _handleToggleBiometric(bool enable) async {
    final localizations = AppLocalizations.of(context)!;
    final supported = await _biometricService.isDeviceSupported();
    if (!supported && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(localizations.appLockUnsupported)));
      return;
    }

    final reason = enable
        ? localizations.appLockEnableReason
        : localizations.appLockDisableReason;

    final result = await _biometricService.authenticate(
      localizedReason: reason,
    );
    if (result == BiometricAuthResult.success) {
      await _biometricService.setBiometricEnabled(enable);
      if (mounted) {
        setState(() => _isBiometricEnabled = enable);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              enable
                  ? localizations.appLockEnabled
                  : localizations.appLockDisabled,
            ),
          ),
        );
      }
    } else if (result != BiometricAuthResult.lockedOut) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(localizations.appLockFailed)));
      }
    }
  }

  Future<void> _handleSync() async {
    setState(() => _isSyncing = true);
    try {
      await getIt<SyncQueueProcessor>().syncNow();
      if (mounted) {
        ref
            .read(settingsNotifierProvider.notifier)
            .updateSyncTime(DateTime.now());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.syncSuccess)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.errorGeneric)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  Future<void> _handleImportBackup() async {
    final localizations = AppLocalizations.of(context)!;
    final confirm = await confirmDestructive(
      context,
      title: localizations.importBackupTitle,
      message: localizations.importBackupConfirm,
      confirmLabel: localizations.restore,
      icon: Icons.restore_rounded,
    );

    if (confirm && mounted) {
      try {
        final success = await BackupRestoreService.importBackup();
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localizations.importBackupSuccess)),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(localizations.importBackupFailed(e.toString())),
            ),
          );
        }
      }
    }
  }

  Future<void> _handleExportBackup() async {
    try {
      await BackupRestoreService.exportBackup();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.exportBackupFailed(e.toString()),
            ),
          ),
        );
      }
    }
  }

  Future<void> _handleSignOut() async {
    final localizations = AppLocalizations.of(context)!;
    final confirm = await confirmDestructive(
      context,
      title: localizations.signOut,
      message: localizations.signOutConfirm,
      confirmLabel: localizations.signOut,
      icon: Icons.logout_rounded,
    );

    if (confirm && mounted) {
      await ref.read(authProvider.notifier).signOut();
    }
  }

  void _showPicker(Widget sheet) {
    showAppSheet<void>(context, builder: (_) => sheet);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.kam;
    final settings = ref.watch(settingsNotifierProvider);
    final user = ref.watch(authProvider).valueOrNull;
    final photoUrl = user?.photoUrl;
    final lastSynced = settings.lastSyncedAt;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.lg,
          AppSpacing.screenPadding,
          AppSpacing.navBarClearance,
        ),
        children: [
          Text(
            l10n.settings,
            style: AppTextStyles.displaySmall.copyWith(color: p.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppCard(
            strong: true,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: p.surface2,
                  foregroundImage: photoUrl != null && photoUrl.isNotEmpty
                      ? CachedNetworkImageProvider(photoUrl)
                      : null,
                  child: Icon(Icons.person_rounded, color: p.textSecondary),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.displayName ?? l10n.guestUser,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleLarge.copyWith(
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        user?.email ?? l10n.anonymousSignIn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SectionLabel(l10n.settingsPreferences),
          _SettingsGroup(
            children: [
              _SettingsRow(
                icon: Icons.payments_outlined,
                title: l10n.defaultCurrency,
                value: settings.currency,
                onTap: () => _showPicker(const CurrencyPickerSheet()),
              ),
              _SettingsRow(
                icon: Icons.translate_rounded,
                title: l10n.appLanguage,
                value: switch (settings.language) {
                  AppLanguage.arabic => l10n.arabic,
                  AppLanguage.english => l10n.english,
                },
                onTap: () => _showPicker(const LanguagePickerSheet()),
              ),
              _SettingsRow(
                icon: Icons.calendar_month_outlined,
                title: l10n.firstDayOfMonth,
                value: l10n.dayOfMonth(settings.firstDayOfMonth),
                onTap: () => _showPicker(const FirstDayPickerSheet()),
              ),
              _SettingsRow(
                icon: Icons.category_outlined,
                title: l10n.manageCategories,
                onTap: () => context.push(AppRoutes.categories),
              ),
              _SettingsRow(
                icon: Icons.sms_outlined,
                title: l10n.smsTracking,
                subtitle: l10n.smsTrackingDesc,
                onTap: () => context.push(AppRoutes.smsSettings),
              ),
              _SettingsRow(
                icon: Icons.fingerprint_rounded,
                title: l10n.appLock,
                subtitle: l10n.appLockDesc,
                trailing: Switch(
                  value: _isBiometricEnabled,
                  onChanged: _handleToggleBiometric,
                ),
              ),
            ],
          ),
          SectionLabel(l10n.appearance),
          const AppearanceSection(),
          SectionLabel(l10n.settingsDataSync),
          _SettingsGroup(
            children: [
              _SettingsRow(
                icon: Icons.sync_rounded,
                title: l10n.syncNowTitle,
                subtitle: lastSynced == null
                    ? l10n.neverSynced
                    : l10n.lastSynced(
                        DateFormatter.formatTime(
                          lastSynced,
                          locale: Localizations.localeOf(context).languageCode,
                        ),
                      ),
                trailing: _isSyncing
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                onTap: _isSyncing ? null : _handleSync,
              ),
              _SettingsRow(
                icon: Icons.ios_share_rounded,
                title: l10n.exportReports,
                value: 'PDF · Excel · CSV',
                onTap: () => _showPicker(
                  ExportBottomSheet(
                    transactions: ref.read(reportsStateProvider).transactions,
                  ),
                ),
              ),
              _SettingsRow(
                icon: Icons.file_download_outlined,
                title: l10n.exportJsonBackup,
                subtitle: l10n.saveBackupFile,
                onTap: _handleExportBackup,
              ),
              _SettingsRow(
                icon: Icons.file_upload_outlined,
                title: l10n.importJsonBackup,
                subtitle: l10n.restoreFromBackupFile,
                onTap: _handleImportBackup,
              ),
            ],
          ),
          SectionLabel(l10n.settingsAbout),
          _SettingsGroup(
            children: [
              _SettingsRow(
                icon: Icons.info_outline_rounded,
                title: l10n.appVersion,
                value: '1.0.0',
              ),
              _SettingsRow(
                icon: Icons.logout_rounded,
                title: l10n.signOut,
                color: p.expense,
                onTap: _handleSignOut,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                indent: 56,
                endIndent: AppSpacing.lg,
                color: context.kam.divider,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.color,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// Current choice, shown at the trailing edge.
  final String? value;
  final Widget? trailing;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 14,
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: color ?? p.textSecondary),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: color ?? p.textPrimary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: p.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(
                value!,
                style: AppTextStyles.labelLarge.copyWith(
                  color: p.textSecondary,
                ),
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.sm),
              trailing!,
            ] else if (onTap != null && color == null) ...[
              const SizedBox(width: AppSpacing.xs),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                size: 20,
                color: p.textMuted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
