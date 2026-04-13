import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/error/app_exception.dart';

/// Data-layer wrapper around Supabase Auth.
///
/// Converts all [AuthException] into [AppException] so that
/// controllers never import `supabase_flutter`.
class AuthRepository {
  final SupabaseClient _client;

  AuthRepository(this._client);

  /// Stream of auth state changes (sign-in, sign-out, token refresh).
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Currently authenticated user, or `null`.
  User? get currentUser => _client.auth.currentUser;

  /// Create a new account.
  Future<AuthResponse> signUp(String email, String password) async {
    try {
      return await _client.auth.signUp(email: email, password: password);
    } on AuthException catch (e) {
      throw AuthAppException(e.message, debugInfo: e.statusCode);
    } catch (e) {
      debugPrint('AuthRepository.signUp error: $e');
      throw const UnknownException('Registration failed. Please try again.');
    }
  }

  /// Sign in with email + password.
  Future<AuthResponse> signIn(String email, String password) async {
    try {
      return await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e) {
      throw AuthAppException(e.message, debugInfo: e.statusCode);
    } catch (e) {
      debugPrint('AuthRepository.signIn error: $e');
      throw const UnknownException('Login failed. Please try again.');
    }
  }

  /// End the current session.
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (e) {
      throw AuthAppException(e.message, debugInfo: e.statusCode);
    } catch (e) {
      debugPrint('AuthRepository.signOut error: $e');
      throw const UnknownException('Logout failed.');
    }
  }

  /// Send a password-reset email.
  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw AuthAppException(e.message, debugInfo: e.statusCode);
    } catch (e) {
      debugPrint('AuthRepository.resetPassword error: $e');
      throw const UnknownException('Could not send reset email.');
    }
  }
}
