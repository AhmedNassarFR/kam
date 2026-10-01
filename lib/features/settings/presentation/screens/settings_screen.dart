import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../reports/presentation/providers/reports_provider.dart';
import '../../../reports/presentation/widgets/export_bottom_sheet.dart';
import '../providers/settings_provider.dart';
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
    final supported = await _biometricService.isDeviceSupported();
    if (!supported && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الجهاز لا يدعم البصمة أو لم يتم إعداد رمز قفل للشاشة'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final reason = enable
        ? 'يرجى تأكيد هويتك بالبصمة أو رمز مرور الهاتف لتفعيل قفل التطبيق'
        : 'يرجى تأكيد هويتك بالبصمة أو رمز مرور الهاتف لإلغاء قفل التطبيق';

    final result = await _biometricService.authenticate(localizedReason: reason);
    if (result == BiometricAuthResult.success) {
      await _biometricService.setBiometricEnabled(enable);
      if (mounted) {
        setState(() => _isBiometricEnabled = enable);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              enable
                  ? 'تم تفعيل قفل التطبيق بالبصمة ورمز الهاتف بنجاح'
                  : 'تم إلغاء قفل التطبيق',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } else if (result == BiometricAuthResult.lockedOut) {
      // Handled by lockout sign-out
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('فشلت المصادقة. لم يتم تغيير إعداد القفل'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _handleSync() async {
    setState(() => _isSyncing = true);
    try {
      await getIt<SyncQueueProcessor>().syncNow();
      if (mounted) {
        ref.read(settingsNotifierProvider.notifier).updateSyncTime(DateTime.now());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.syncSuccess),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.errorGeneric),
            backgroundColor: AppColors.error,
          ),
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
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.importBackupTitle),
        content: Text(localizations.importBackupConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(localizations.restore, style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      try {
        final success = await BackupRestoreService.importBackup();
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(localizations.importBackupSuccess),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(localizations.importBackupFailed(e.toString())),
              backgroundColor: AppColors.error,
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
            content: Text(AppLocalizations.of(context)!.exportBackupFailed(e.toString())),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _handleSignOut() async {
    final localizations = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.signOut),
        content: Text(localizations.signOutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(localizations.signOut, style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await ref.read(authProvider.notifier).signOut();
    }
  }

  void _showPicker(Widget pickerSheet) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => pickerSheet,
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsNotifierProvider);
    final authState = ref.watch(authProvider);
    final user = authState.valueOrNull;
    final reportsState = ref.watch(reportsStateProvider);

    // Format Theme name
    final themeLabel = switch (settings.themeMode) {
      AppThemeMode.light => localizations.light,
      AppThemeMode.dark => localizations.dark,
      AppThemeMode.system => localizations.system,
    };

    // Format Language name
    final langLabel = switch (settings.language) {
      AppLanguage.arabic => localizations.arabic,
      AppLanguage.english => localizations.english,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.settings),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── User Header Card ──────────────────────────────────────────
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      backgroundImage: user?.photoUrl != null && user!.photoUrl!.isNotEmpty
                          ? NetworkImage(user.photoUrl!)
                          : null,
                      child: user?.photoUrl == null || user!.photoUrl!.isEmpty
                          ? Icon(
                              Icons.person_rounded,
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                              size: 28,
                            )
                          : null,
                    ),
                    const SizedBox(width: AppSpacing.md),

                    // Name / Email
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.displayName ?? localizations.guestUser,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            user?.email ?? localizations.anonymousSignIn,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),

                    // Premium Upgrade Chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs2,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.amber, width: 1.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        localizations.upgradeToPremium,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl2),

              // ── Preferences Section ────────────────────────────────────────
              _buildSectionTitle(context, localizations.settingsPreferences),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _buildSettingsTile(
                      context,
                      title: localizations.defaultCurrency,
                      value: settings.currency,
                      icon: Icons.monetization_on_outlined,
                      onTap: () => _showPicker(const CurrencyPickerSheet()),
                    ),
                    const Divider(height: 1),
                    _buildSettingsTile(
                      context,
                      title: localizations.appTheme,
                      value: themeLabel,
                      icon: Icons.palette_outlined,
                      onTap: () => _showPicker(const ThemePickerSheet()),
                    ),
                    const Divider(height: 1),
                    _buildSettingsTile(
                      context,
                      title: localizations.appLanguage,
                      value: langLabel,
                      icon: Icons.language_outlined,
                      onTap: () => _showPicker(const LanguagePickerSheet()),
                    ),
                    const Divider(height: 1),
                    _buildSettingsTile(
                      context,
                      title: localizations.firstDayOfMonth,
                      value: '${localizations.day} ${settings.firstDayOfMonth}',
                      icon: Icons.calendar_month_outlined,
                      onTap: () => _showPicker(const FirstDayPickerSheet()),
                    ),
                    const Divider(height: 1),
                    _buildSettingsTile(
                      context,
                      title: localizations.manageCategories,
                      value: '${localizations.categoriesExpense} / ${localizations.categoriesIncome}',
                      icon: Icons.category_outlined,
                      onTap: () => context.push(AppRoutes.categories),
                    ),
                    const Divider(height: 1),
                    _buildSettingsTile(
                      context,
                      title: 'الرسائل البنكية (SMS)',
                      value: 'رصد المصروفات واستيراد رسائل البنك',
                      icon: Icons.sms_outlined,
                      onTap: () => context.push(AppRoutes.smsSettings),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.fingerprint_rounded,
                        color: _isBiometricEnabled
                            ? AppColors.primary
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      title: const Text('قفل التطبيق (بصمة / رمز الهاتف)'),
                      subtitle: Text(
                        _isBiometricEnabled
                            ? 'مفعّل - يطلب البصمة أو رمز مرور الهاتف عند الفتح'
                            : 'معطّل',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: Switch.adaptive(
                        value: _isBiometricEnabled,
                        activeTrackColor: AppColors.primary,
                        onChanged: _handleToggleBiometric,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl2),

              // ── Data & Sync Section ────────────────────────────────────────
              _buildSectionTitle(context, localizations.settingsDataSync),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    // Sync Now
                    ListTile(
                      leading: Icon(
                        Icons.sync_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(localizations.syncNowTitle),
                      subtitle: Text(
                        settings.lastSyncedAt != null
                            ? localizations.lastSynced('${settings.lastSyncedAt!.hour}:${settings.lastSyncedAt!.minute.toString().padLeft(2, '0')}')
                            : localizations.neverSynced,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      trailing: _isSyncing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : null,
                      onTap: _isSyncing ? null : _handleSync,
                    ),
                    const Divider(height: 1),

                    // Export Report
                    _buildSettingsTile(
                      context,
                      title: localizations.exportReports,
                      value: 'PDF / Excel / CSV',
                      icon: Icons.ios_share_rounded,
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                          builder: (context) => ExportBottomSheet(
                            transactions: reportsState.transactions,
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),

                    // Export JSON Backup
                    _buildSettingsTile(
                      context,
                      title: localizations.exportJsonBackup,
                      value: localizations.saveBackupFile,
                      icon: Icons.cloud_download_outlined,
                      onTap: _handleExportBackup,
                    ),
                    const Divider(height: 1),

                    // Import JSON Backup
                    _buildSettingsTile(
                      context,
                      title: localizations.importJsonBackup,
                      value: localizations.restoreFromBackupFile,
                      icon: Icons.cloud_upload_outlined,
                      onTap: _handleImportBackup,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl2),

              // ── About Application Section ──────────────────────────────────
              _buildSectionTitle(context, localizations.settingsAbout),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _buildSettingsTile(
                      context,
                      title: localizations.appVersion,
                      value: '1.0.0',
                      icon: Icons.info_outline_rounded,
                      onTap: () {
                        showAboutDialog(
                          context: context,
                          applicationName: localizations.appName,
                          applicationVersion: '1.0.0',
                          applicationLegalese: 'Copyright © 2026',
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.logout_rounded, color: AppColors.error),
                      title: Text(
                        localizations.signOut,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: _handleSignOut,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Text(
        title,
        style: AppTextStyles.titleSmall.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
      title: Text(title),
      subtitle: Text(
        value,
        style: AppTextStyles.labelSmall.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      onTap: onTap,
    );
  }
}
