/// Typed exceptions thrown only by data sources. Repositories turn them into
/// Failures with mapErrorToFailure; nothing above the data layer sees them.
sealed class AppException implements Exception {
  /// What went wrong, for logs only.
  final String message;

  /// The original error, if this wraps one.
  final Object? cause;

  const AppException(this.message, {this.cause});

  @override
  String toString() => cause == null
      ? '$runtimeType: $message'
      : '$runtimeType: $message ($cause)';
}

/// The on-device database failed.
final class CacheException extends AppException {
  const CacheException(super.message, {super.cause});
}

/// The network is unavailable or the server could not be reached.
final class NetworkException extends AppException {
  const NetworkException(super.message, {super.cause});
}

/// A request took too long. Named to avoid clashing with dart:async's
/// TimeoutException.
final class AppTimeoutException extends AppException {
  const AppTimeoutException(super.message, {super.cause});
}

/// The AI service is not configured or returned an error.
final class AiServiceException extends AppException {
  const AiServiceException(super.message, {super.cause});
}

/// Data (usually the AI response or an image file) could not be read.
final class ParseException extends AppException {
  const ParseException(super.message, {super.cause});
}

/// The user denied a permission the action needs.
final class PermissionException extends AppException {
  const PermissionException(super.message, {super.cause});
}
