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

/// Signing in or managing the account failed. [code] is the Firebase Auth
/// error code (e.g. `invalid-credential`) or one of the app's own codes
/// below; mapErrorToFailure turns it into an AuthFailure.
final class AuthException extends AppException {
  final String code;

  /// The email the error is about, when Firebase reports one.
  final String? email;

  const AuthException(this.code, {String? message, this.email, super.cause})
    : super(message ?? code);

  /// The user closed the Google account picker.
  static const String googleSignInCancelled = 'google-sign-in-cancelled';

  /// Google sign-in failed for another reason (configuration, no UI, ...).
  static const String googleSignInFailed = 'google-sign-in-failed';

  /// The action needs a signed-in user and there is none.
  static const String notSignedIn = 'not-signed-in';

  /// The action needs a verified email.
  static const String emailNotVerified = 'email-not-verified';

  /// There is no Google credential waiting to be linked.
  static const String noPendingCredential = 'no-pending-credential';
}
