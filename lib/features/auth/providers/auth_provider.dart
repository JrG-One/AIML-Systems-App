import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:aimlsystems_2026/core/services/auth_service.dart';
import 'package:aimlsystems_2026/models/user_model.dart';

/// Possible states of the authentication flow.
enum AuthStatus { initial, loading, authenticated, authorized, unauthenticated, error }

/// Provider that manages auth state across the app.
///
/// Listens to Firebase Auth state changes and exposes the current
/// [UserModel] along with sign-in / sign-up / sign-out helpers.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus _status = AuthStatus.initial;
  AuthStatus get status => _status;

  UserModel? _user;
  UserModel? get user => _user;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _init();
  }

  // ── Initialise ────────────────────────────────────────────────────

  /// Listen to Firebase auth state and hydrate the user model.
  void _init() {
    _authService.authStateChanges.listen((firebaseUser) async {
      if (firebaseUser != null) {
        _user = await _authService.getUserModel(firebaseUser.uid);
        _status = AuthStatus.authenticated;
      } else {
        _user = null;
        _status = AuthStatus.unauthenticated;
      }
      notifyListeners();
    });
  }

  // ── Email / Password ──────────────────────────────────────────────

  /// Register a new user with email & password.
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    return _guard(() async {
      _user = await _authService.signUpWithEmail(
        email: email,
        password: password,
        name: name,
      );
      _status = AuthStatus.authenticated;
    });
  }

  /// Sign in an existing user with email & password.
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return _guard(() async {
      _user = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      _status = AuthStatus.authenticated;
    });
  }

  // ── Google ────────────────────────────────────────────────────────

  /// Sign in via Google OAuth.
  Future<bool> signInWithGoogle() async {
    return _guard(() async {
      _user = await _authService.signInWithGoogle();
      if (_user != null) {
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    });
  }

  // ── Password Reset ────────────────────────────────────────────────

  /// Send a password-reset email.
  Future<bool> sendPasswordReset(String email) async {
    return _guard(() async {
      await _authService.sendPasswordResetEmail(email);
    });
  }

  // ── Sign Out ──────────────────────────────────────────────────────

  /// Sign out and reset state.
  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Updates the current user's profile details.
  Future<bool> updateUser(UserModel updatedUser) async {
    // Note: We don't call _guard here because _guard sets status to loading
    // which triggers the AuthGate to redirect to Login.
    try {
      _errorMessage = null;
      notifyListeners();

      await _authService.updateUserModel(updatedUser);
      _user = updatedUser;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update profile.';
      notifyListeners();
      return false;
    }
  }

  // ── Internal Guard ────────────────────────────────────────────────

  /// Wraps async operations with loading / error handling.
  Future<bool> _guard(Future<void> Function() action) async {
    try {
      _status = AuthStatus.loading;
      _errorMessage = null;
      notifyListeners();

      await action();
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = _mapFirebaseError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'An unexpected error occurred: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Maps Firebase Auth error codes to user-friendly messages.
  String _mapFirebaseError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
        return 'We couldn\'t find an account with that email. Please sign up first.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-login-credentials':
      case 'invalid-credential':
        return 'Invalid email or password. Please check your credentials and try again.';
      case 'weak-password':
        return 'Your password is too weak. Please use at least 6 characters.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many login attempts. Please wait a moment and try again.';
      case 'operation-not-allowed':
        return 'This sign-in method (Email/Password) is currently disabled in the system. Please ask the admin to enable it.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection and try again.';
      default:
        // Exposing the raw code is helpful for debugging obscure errors
        return 'Authentication failed ($code). Please try again later.';
    }
  }
}
