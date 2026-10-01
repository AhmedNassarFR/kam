import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/biometric_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../providers/auth_provider.dart';

class BiometricLockScreen extends ConsumerStatefulWidget {
  const BiometricLockScreen({super.key, this.onSuccess});

  final VoidCallback? onSuccess;

  @override
  ConsumerState<BiometricLockScreen> createState() => _BiometricLockScreenState();
}

class _BiometricLockScreenState extends ConsumerState<BiometricLockScreen> {
  final BiometricService _biometricService = getIt<BiometricService>();
  bool _isAuthenticating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _triggerBiometricAuth();
    });
  }

  Future<void> _triggerBiometricAuth() async {
    if (_isAuthenticating) return;
    setState(() {
      _isAuthenticating = true;
      _errorMessage = null;
    });

    final result = await _biometricService.authenticate(
      localizedReason: 'قم بتأكيد هويتك باستخدام البصمة أو رمز مرور الهاتف لفتح كام',
    );

    if (!mounted) return;

    setState(() {
      _isAuthenticating = false;
    });

    switch (result) {
      case BiometricAuthResult.success:
        if (widget.onSuccess != null) {
          widget.onSuccess!();
        } else {
          context.go(AppRoutes.home);
        }
        break;

      case BiometricAuthResult.failed:
        setState(() {
          _errorMessage =
              'فشل التحقق. محاولات متبقية: ${_biometricService.remainingAttempts} من ${BiometricService.maxAttempts}';
        });
        break;

      case BiometricAuthResult.lockedOut:
        setState(() {
          _errorMessage =
              'تم تجاوز الحد الأقصى للمحاولات (3). تم تسجيل الخروج تلقائياً لحماية حسابك.';
        });
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          ref.read(authProvider.notifier).signOut();
          context.go(AppRoutes.login);
        }
        break;

      case BiometricAuthResult.notSupported:
        if (widget.onSuccess != null) {
          widget.onSuccess!();
        } else {
          context.go(AppRoutes.home);
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _biometricService.remainingAttempts;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Security Icon with Glow
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.15),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        blurRadius: 24,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.fingerprint_rounded,
                    size: 52,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // App Brand
                Text(
                  'كام — التحقق الأمني',
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'التطبيق محمي بواسطة بصمة الهاتف أو رمز المرور',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.darkTextSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl2),

                // Status & Attempts Card
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            size: 20,
                            color: remaining <= 1 ? AppColors.error : AppColors.primary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            'محاولات متبقية: $remaining من ${BiometricService.maxAttempts}',
                            style: AppTextStyles.labelMedium.copyWith(
                              color: remaining <= 1 ? AppColors.error : AppColors.darkTextSecondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.error,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl2),

                // Primary Unlock Button
                AppButton(
                  label: _isAuthenticating
                      ? 'جاري التحقق...'
                      : 'فتح القفل (بصمة / رمز الهاتف)',
                  icon: Icons.lock_open_rounded,
                  variant: AppButtonVariant.primary,
                  onPressed: _isAuthenticating ? null : _triggerBiometricAuth,
                ),
                const SizedBox(height: AppSpacing.md),

                // Sign Out Fallback Button
                TextButton.icon(
                  onPressed: () async {
                    await ref.read(authProvider.notifier).signOut();
                    if (context.mounted) {
                      context.go(AppRoutes.login);
                    }
                  },
                  icon: const Icon(Icons.logout_rounded, size: 18, color: AppColors.darkTextSecondary),
                  label: Text(
                    'تسجيل الخروج من الحساب',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.darkTextSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
