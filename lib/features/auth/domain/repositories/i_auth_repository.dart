import '../../data/models/user_model.dart';

/// Abstract contract for authentication operations.
abstract class IAuthRepository {
  /// Stream of current authenticated user, emitting null if signed out.
  Stream<UserModel?> get authStateChanges;

  /// Returns the currently signed-in user, or null if unauthenticated.
  Future<UserModel?> get currentUser;

  /// Starts the Google Sign-In authentication flow.
  Future<UserModel> signInWithGoogle();

  /// Signs the current user out from Firebase and Google.
  Future<void> signOut();

  /// Returns true if the user is authenticated.
  Future<bool> isAuthenticated();
}
