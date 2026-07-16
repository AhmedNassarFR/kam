import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../../domain/repositories/i_auth_repository.dart';

/// Implementation of [IAuthRepository] using Firebase Auth and Google Sign-In.
/// Supports a fallback mock user in case Firebase has not been configured/initialized.
class AuthRepository implements IAuthRepository {
  AuthRepository({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _auth = firebaseAuth,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth? _auth;
  final GoogleSignIn _googleSignIn;

  final StreamController<UserModel?> _mockController =
      StreamController<UserModel?>.broadcast();
  UserModel? _mockUser;
  bool _useMock = false;

  /// Enable mock authentication for testing or fallback when Firebase is unavailable.
  void enableMock(bool enable) {
    _useMock = enable;
    if (_useMock) {
      _mockController.add(_mockUser);
    }
  }

  @override
  Stream<UserModel?> get authStateChanges {
    if (_useMock || _auth == null) {
      return _mockController.stream;
    }
    return _auth.authStateChanges().map((user) => _mapFirebaseUser(user));
  }

  @override
  Future<UserModel?> get currentUser async {
    if (_useMock || _auth == null) {
      return _mockUser;
    }
    return _mapFirebaseUser(_auth.currentUser);
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    if (_useMock || _auth == null) {
      _mockUser = const UserModel(
        uid: 'mock-user-123',
        email: 'user@example.com',
        displayName: 'حساب المستخدم',
        photoUrl: '',
      );
      _mockController.add(_mockUser);
      return _mockUser!;
    }

    try {
      // Trigger the Google Authentication flow.
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw FirebaseAuthException(
          code: 'ERROR_ABORTED_BY_USER',
          message: 'Sign in aborted by user',
        );
      }

      // Obtain the auth details from the request.
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential.
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        throw FirebaseAuthException(
          code: 'ERROR_USER_NULL',
          message: 'Firebase user is null after sign in',
        );
      }

      return _mapFirebaseUser(user)!;
    } catch (e) {
      debugPrint('Google Sign-In failed: $e');
      // If we are in debug mode and Firebase fails to initialize or sign in,
      // let's fallback to mock user to keep the app runnable.
      if (kDebugMode) {
        debugPrint('Fallback: signing in with mock user.');
        _mockUser = const UserModel(
          uid: 'mock-user-123',
          email: 'user@example.com',
          displayName: 'حساب المستخدم (Mock)',
          photoUrl: '',
        );
        _mockController.add(_mockUser);
        return _mockUser!;
      }
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    if (_useMock || _auth == null) {
      _mockUser = null;
      _mockController.add(null);
      return;
    }
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  @override
  Future<bool> isAuthenticated() async {
    final user = await currentUser;
    return user != null;
  }

  UserModel? _mapFirebaseUser(User? user) {
    if (user == null) return null;
    return UserModel(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }
}
