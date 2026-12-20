import 'package:smart_receipt/core/error/failures.dart';

/// The outcome of an operation that can fail: a [Success] with a value or an
/// [Err] with a [Failure]. Repositories and use cases return this instead of
/// throwing.
sealed class Result<T> {
  const Result();

  /// Runs [onSuccess] or [onFailure], whichever matches, and returns its value.
  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(Failure failure) onFailure,
  }) => switch (this) {
    Success<T>(:final value) => onSuccess(value),
    Err<T>(:final failure) => onFailure(failure),
  };

  /// Transforms the success value and keeps a failure as it is.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Success<T>(:final value) => Success(transform(value)),
    Err<T>(:final failure) => Err(failure),
  };

  /// The success value, or null for a failure.
  T? getOrNull() => switch (this) {
    Success<T>(:final value) => value,
    Err<T>() => null,
  };

  /// The failure, or null for a success.
  Failure? failureOrNull() => switch (this) {
    Success<T>() => null,
    Err<T>(:final failure) => failure,
  };

  bool get isSuccess => this is Success<T>;
}

final class Success<T> extends Result<T> {
  final T value;
  const Success(this.value);

  @override
  bool operator ==(Object other) => other is Success<T> && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Success($value)';
}

final class Err<T> extends Result<T> {
  final Failure failure;
  const Err(this.failure);

  @override
  bool operator ==(Object other) => other is Err<T> && other.failure == failure;

  @override
  int get hashCode => failure.hashCode;

  @override
  String toString() => 'Err($failure)';
}
