import 'app_exception.dart';

/// A simple Result type for returning success/failure from controllers.
///
/// Usage:
/// ```dart
/// final result = await controller.doSomething();
/// switch (result) {
///   case Success(:final data): // handle success
///   case Failure(:final exception): // handle error
/// }
/// ```
sealed class Result<T> {
  const Result();
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

class Failure<T> extends Result<T> {
  final AppException exception;
  const Failure(this.exception);
}
