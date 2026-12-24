import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/biometric_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/auth_provider.dart';

class BiometricLockScreen extends ConsumerStatefulWidget {
  const BiometricLockScreen({super.key, required this.onSuccess});

  final VoidCallback onSuccess;

  @override
  ConsumerState<BiometricLockScreen> createState() =>
      _BiometricLockScreenState();
}

class _BiometricLockScreenState extends ConsumerState<BiometricLockScreen> {
  final BiometricService _biometricService = getIt<BiometricService>();
  bool _isAuthenticating = false;
  bool _failed = false;
  bool _lockedOut = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
  }

  Future<void> _authenticate() async {
    if (_isAuthenticating || _lockedOut) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isAuthenticating = true;
      _failed = false;
    });

    final result = await _biometricService.authenticate(
      localizedReason: l10n.lockReason,
    );
    if (!mounted) return;
    setState(() => _isAuthenticating = false);

    switch (result) {
      case BiometricAuthResult.success:
      case BiometricAuthResult.notSupported:
        widget.onSuccess();
      case BiometricAuthResult.failed:
        setState(() => _failed = true);
      case BiometricAuthResult.lockedOut:
        setState(() => _lockedOut = true);
        await Future<void>.delayed(const Duration(seconds: 2));
        await _signOut();
    }
  }

  Future<void> _signOut() async {
    await ref.read(authProvider.notifier).signOut();
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.kam;
    final remaining = _biometricService.remainingAttempts;
    final warn = _failed || _lockedOut || remaining <= 1;

    return AppScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl2),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: p.glassStrong,
                  shape: BoxShape.circle,
                  border: Border.all(color: p.glassBorder),
                ),
                child: Icon(
                  Icons.fingerprint_rounded,
                  size: 44,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl2),
              Text(
                l10n.lockTitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.headlineLarge.copyWith(
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.lockSubtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: p.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: ShapeDecoration(
                  color: warn ? p.expenseSoft : p.glass,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: warn ? Colors.transparent : p.glassBorder,
                    ),
                  ),
                ),
                child: Text(
                  _lockedOut
                      ? l10n.lockLockedOut
                      : l10n.lockAttemptsLeft(
                          remaining,
                          BiometricService.maxAttempts,
                        ),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: warn ? p.expense : p.textSecondary,
                  ),
                ),
              ),
              const Spacer(flex: 3),
              AppButton(
                label: _isAuthenticating ? l10n.lockVerifying : l10n.lockUnlock,
                icon: Icons.lock_open_rounded,
                onPressed: _isAuthenticating || _lockedOut
                    ? null
                    : _authenticate,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: _signOut,
                style: TextButton.styleFrom(foregroundColor: p.textSecondary),
                child: Text(l10n.signOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
