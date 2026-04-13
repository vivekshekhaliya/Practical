import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client.dart';
import '../../data/auth_repository.dart';

// ── Providers ────────────────────────────────────────────────────

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(SupabaseConfig.client);
});

final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateProvider).value?.session?.user ??
      ref.read(authRepositoryProvider).currentUser;
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController(ref.read(authRepositoryProvider));
});

// ── Auth result enum ─────────────────────────────────────────────

/// Represents the outcome of an auth operation.
enum AuthResult {
  success,
  emailConfirmationRequired,
}

// ── Controller ───────────────────────────────────────────────────

class AuthController extends StateNotifier<AsyncValue<void>> {
  final AuthRepository _authRepository;

  AuthController(this._authRepository) : super(const AsyncData(null));

  /// Sign in and return a [Result<AuthResult>].
  Future<Result<AuthResult>> signIn(String email, String password) async {
    // Client-side validation
    if (email.isEmpty || password.isEmpty) {
      return const Failure(
        AuthAppException('Email and password cannot be empty'),
      );
    }

    state = const AsyncLoading();
    try {
      final response = await _authRepository.signIn(email, password);
      state = const AsyncData(null);

      if (response.session != null) {
        return const Success(AuthResult.success);
      }
      return const Failure(
        AuthAppException('Login failed. Please check your credentials.'),
      );
    } on AppException catch (e) {
      state = const AsyncData(null);
      return Failure(e);
    } catch (e) {
      state = const AsyncData(null);
      return Failure(UnknownException(e.toString()));
    }
  }

  /// Create a new account and return a [Result<AuthResult>].
  Future<Result<AuthResult>> signUp(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      return const Failure(
        AuthAppException('Email and password cannot be empty'),
      );
    }
    if (password.length < 6) {
      return const Failure(
        AuthAppException('Password must be at least 6 characters'),
      );
    }

    state = const AsyncLoading();
    try {
      final response = await _authRepository.signUp(email, password);
      state = const AsyncData(null);

      // Supabase returns a session only when email confirmation is disabled.
      if (response.session != null) {
        return const Success(AuthResult.success);
      }
      return const Success(AuthResult.emailConfirmationRequired);
    } on AppException catch (e) {
      state = const AsyncData(null);
      return Failure(e);
    } catch (e) {
      state = const AsyncData(null);
      return Failure(UnknownException(e.toString()));
    }
  }

  /// End the current session.
  Future<Result<void>> signOut() async {
    state = const AsyncLoading();
    try {
      await _authRepository.signOut();
      state = const AsyncData(null);
      return const Success(null);
    } on AppException catch (e) {
      state = const AsyncData(null);
      return Failure(e);
    } catch (e) {
      state = const AsyncData(null);
      return Failure(UnknownException(e.toString()));
    }
  }

  /// Send a password-reset email.
  Future<Result<void>> resetPassword(String email) async {
    if (email.isEmpty) {
      return const Failure(AuthAppException('Please enter your email'));
    }
    try {
      await _authRepository.resetPassword(email);
      return const Success(null);
    } on AppException catch (e) {
      return Failure(e);
    } catch (e) {
      return Failure(UnknownException(e.toString()));
    }
  }
}
