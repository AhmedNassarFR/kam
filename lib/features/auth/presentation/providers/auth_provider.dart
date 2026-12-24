import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection.dart';
import '../../data/models/user_model.dart';
import '../../domain/repositories/i_auth_repository.dart';

/// State notifier for user authentication status.
class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  /// Start with data(null) — not loading — so the router immediately knows
  /// the user is unauthenticated and can redirect to /login. The actual auth
  /// check runs in _init() and will update the state once resolved.
  AuthNotifier(this._authRepository) : super(const AsyncValue.data(null)) {
    _init();
  }

  final IAuthRepository _authRepository;
  StreamSubscription<UserModel?>? _subscription;

  void _init() {
    // 1. Subscribe to the auth state stream FIRST so we don't miss any event.
    _subscription = _authRepository.authStateChanges.listen(
      (user) {
        if (mounted) {
          state = AsyncValue.data(user);
        }
      },
      onError: (err, stack) {
        if (mounted) {
          state = AsyncValue.error(err, stack as StackTrace);
        }
      },
    );

    // 2. Get the current user synchronously (if already signed in from a
    //    persisted session) and apply it immediately — but only if the stream
    //    hasn't already emitted a non-null value first.
    _authRepository.currentUser
        .then((user) {
          if (mounted && user != null && state.valueOrNull == null) {
            state = AsyncValue.data(user);
          }
        })
        .catchError((err, stack) {
          if (mounted && state.valueOrNull == null) {
            state = AsyncValue.error(err, stack as StackTrace);
          }
        });
  }

  /// Trigger Google Sign-In flow.
  Future<void> signIn() async {
    state = const AsyncValue.loading();
    try {
      final user = await _authRepository.signInWithGoogle();
      if (mounted) {
        state = AsyncValue.data(user);
      }
    } catch (err, stack) {
      if (mounted) {
        state = AsyncValue.error(err, stack);
      }
    }
  }

  /// Trigger Sign-Out flow.
  Future<void> signOut() async {
    state = const AsyncValue.loading();
    try {
      await _authRepository.signOut();
      if (mounted) {
        state = const AsyncValue.data(null);
      }
    } catch (err, stack) {
      if (mounted) {
        state = AsyncValue.error(err, stack);
      }
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

/// Provider for [AuthNotifier] state.
final authProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
      return AuthNotifier(getIt<IAuthRepository>());
    });
