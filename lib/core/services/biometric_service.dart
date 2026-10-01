import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../di/injection.dart';
import '../../features/auth/domain/repositories/i_auth_repository.dart';

enum BiometricAuthResult {
  success,
  failed,
  lockedOut,
  notSupported,
}

/// Service managing device biometric & passkey (PIN/Pattern/Password) authentication.
class BiometricService {
  BiometricService(this._prefs) : _localAuth = LocalAuthentication();

  final SharedPreferences _prefs;
  final LocalAuthentication _localAuth;

  static const String _kBiometricEnabled = 'pref_biometric_enabled';
  static const int maxAttempts = 3;

  int _remainingAttempts = maxAttempts;

  int get remainingAttempts => _remainingAttempts;

  bool get isBiometricEnabled => _prefs.getBool(_kBiometricEnabled) ?? false;

  Future<void> setBiometricEnabled(bool enabled) async {
    await _prefs.setBool(_kBiometricEnabled, enabled);
    if (!enabled) {
      _remainingAttempts = maxAttempts;
    }
  }

  /// Checks if the device has biometrics or screen lock passkey configured.
  Future<bool> isDeviceSupported() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      return canCheck || isSupported;
    } on PlatformException catch (e) {
      debugPrint('Error checking device biometric support: $e');
      return false;
    }
  }

  /// Returns available biometric hardware types (fingerprint, face, etc.).
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      debugPrint('Error getting available biometrics: $e');
      return [];
    }
  }

  /// Prompts the user with the system Biometric / Passkey prompt.
  /// Uses [biometricOnly: false] so the phone's native passkey/PIN is fully accepted.
  Future<BiometricAuthResult> authenticate({
    String localizedReason = 'يرجى تأكيد هويتك بواسطة البصمة أو رمز مرور الهاتف للوصول إلى حسابك',
  }) async {
    final supported = await isDeviceSupported();
    if (!supported) {
      return BiometricAuthResult.notSupported;
    }

    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: localizedReason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // Accepts Fingerprint, Face ID, AND device passkey/PIN!
          useErrorDialogs: true,
          sensitiveTransaction: true,
        ),
      );

      if (authenticated) {
        _remainingAttempts = maxAttempts;
        return BiometricAuthResult.success;
      } else {
        _remainingAttempts--;
        if (_remainingAttempts <= 0) {
          await _lockOutAndSignOut();
          return BiometricAuthResult.lockedOut;
        }
        return BiometricAuthResult.failed;
      }
    } on PlatformException catch (e) {
      debugPrint('Biometric authentication error: $e');
      _remainingAttempts--;
      if (_remainingAttempts <= 0) {
        await _lockOutAndSignOut();
        return BiometricAuthResult.lockedOut;
      }
      return BiometricAuthResult.failed;
    }
  }

  /// Resets the remaining attempts counter when user successfully logs in.
  void resetAttempts() {
    _remainingAttempts = maxAttempts;
  }

  /// Locks out the user by signing out of their account to protect financial data.
  Future<void> _lockOutAndSignOut() async {
    try {
      debugPrint('Biometric lockout triggered: signing out user after $maxAttempts failed attempts.');
      final authRepo = getIt<IAuthRepository>();
      await authRepo.signOut();
      _remainingAttempts = maxAttempts;
    } catch (e) {
      debugPrint('Error during lockout sign-out: $e');
    }
  }
}
