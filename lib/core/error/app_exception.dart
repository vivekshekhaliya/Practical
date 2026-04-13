/// Unified exception type for the entire app.
///
/// All repositories convert raw backend exceptions into [AppException]
/// so controllers and UI never handle backend-specific error types.
sealed class AppException implements Exception {
  final String message;
  final String? debugInfo;

  const AppException(this.message, {this.debugInfo});

  /// Human-readable message safe to show in UI.
  String get userMessage;

  @override
  String toString() => '$runtimeType: $message';
}

/// Authentication-related errors (login, signup, session).
class AuthAppException extends AppException {
  const AuthAppException(super.message, {super.debugInfo});

  @override
  String get userMessage => message;
}

/// Server / network errors from Supabase.
class ServerException extends AppException {
  const ServerException(super.message, {super.debugInfo});

  @override
  String get userMessage => 'Something went wrong. Please try again.';
}

/// Fallback for unexpected errors.
class UnknownException extends AppException {
  const UnknownException([super.message = 'An unexpected error occurred.', String? debugInfo])
      : super(debugInfo: debugInfo);

  @override
  String get userMessage => 'An unexpected error occurred.';
}
