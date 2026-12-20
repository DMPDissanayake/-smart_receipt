import 'package:equatable/equatable.dart';

/// A handled error, ready for the UI and the logs.
///
/// [userMessage] is safe to show to the user. [technicalMessage] is for logs
/// only and may contain exception text; never show it in the UI.
sealed class Failure extends Equatable {
  /// Stable machine-readable code, e.g. `network_unavailable`.
  final String code;
  final String userMessage;
  final String technicalMessage;

  const Failure({
    required this.code,
    required this.userMessage,
    this.technicalMessage = '',
  });

  @override
  List<Object?> get props => [code, userMessage, technicalMessage];
}

/// Reading or writing the on-device database failed.
final class DatabaseFailure extends Failure {
  const DatabaseFailure({
    super.code = 'database_error',
    super.userMessage =
        'Something went wrong while saving or loading your receipts. '
        'Please try again.',
    super.technicalMessage,
  });
}

/// The device is offline or the server could not be reached.
final class NetworkFailure extends Failure {
  const NetworkFailure({
    super.code = 'network_unavailable',
    super.userMessage =
        'No internet connection. Check your connection and '
        'try again.',
    super.technicalMessage,
  });
}

/// The request took too long.
final class TimeoutFailure extends Failure {
  const TimeoutFailure({
    super.code = 'timeout',
    super.userMessage = 'The request took too long. Please try again.',
    super.technicalMessage,
  });
}

/// The AI service rejected the request or returned an error.
final class AiFailure extends Failure {
  const AiFailure({
    super.code = 'ai_error',
    super.userMessage =
        'The AI service could not process this right now. '
        'Please try again later.',
    super.technicalMessage,
  });
}

/// The data (usually the AI response) could not be understood.
final class ParseFailure extends Failure {
  const ParseFailure({
    super.code = 'parse_error',
    super.userMessage =
        "We couldn't read the receipt details. Please try "
        'again with a clearer image or description.',
    super.technicalMessage,
  });
}

/// A permission (camera, photos, microphone, speech) was denied.
final class PermissionFailure extends Failure {
  const PermissionFailure({
    super.code = 'permission_denied',
    super.userMessage =
        'Permission is needed for this. You can allow it in '
        'Settings.',
    super.technicalMessage,
  });
}

/// The input or the requested item is not valid.
final class ValidationFailure extends Failure {
  const ValidationFailure({
    super.code = 'validation_error',
    required super.userMessage,
    super.technicalMessage,
  });
}

/// Why an authentication action failed. Each reason has a safe default
/// message in [AuthFailure].
enum AuthFailureReason {
  invalidCredentials,
  emailAlreadyInUse,
  weakPassword,
  userDisabled,
  userNotFound,
  tooManyRequests,
  requiresRecentLogin,
  accountExistsWithDifferentCredential,

  /// The user closed the Google account picker. The UI treats this as a
  /// silent no-op, never as an error.
  googleSignInCancelled,
  emailNotVerified,
  notSignedIn,

  /// Google or Firebase refused the sign-in for another reason, such as a
  /// provider that is not enabled or a misconfigured client.
  signInFailed,

  /// Account deletion stopped part-way; the message says what was deleted.
  accountDeletionIncomplete,
}

/// An authentication action failed.
///
/// Messages never say whether an email is registered: a wrong password and
/// an unknown email read the same.
final class AuthFailure extends Failure {
  final AuthFailureReason reason;

  /// The email the failure is about, when the action needs it to continue
  /// (set for [AuthFailureReason.accountExistsWithDifferentCredential]).
  final String? email;

  AuthFailure(
    this.reason, {
    String? userMessage,
    super.technicalMessage,
    this.email,
  }) : super(
         code: 'auth_${reason.name}',
         userMessage: userMessage ?? defaultMessage(reason),
       );

  static const String _wrongEmailOrPassword = 'Incorrect email or password.';

  static String defaultMessage(AuthFailureReason reason) => switch (reason) {
    AuthFailureReason.invalidCredentials ||
    AuthFailureReason.userNotFound => _wrongEmailOrPassword,
    AuthFailureReason.emailAlreadyInUse =>
      'An account already exists for this email. Try signing in instead.',
    AuthFailureReason.weakPassword =>
      'Choose a stronger password: at least 8 characters with a letter '
          'and a number.',
    AuthFailureReason.userDisabled =>
      'This account has been disabled. Please contact support.',
    AuthFailureReason.tooManyRequests =>
      'Too many attempts. Please wait a few minutes and try again.',
    AuthFailureReason.requiresRecentLogin =>
      "For your security, please confirm it's you to continue.",
    AuthFailureReason.accountExistsWithDifferentCredential =>
      'You already have an account with this email. Enter its password to '
          'connect Google sign-in to it.',
    AuthFailureReason.googleSignInCancelled => 'Google sign-in was cancelled.',
    AuthFailureReason.emailNotVerified =>
      'Please verify your email address to continue.',
    AuthFailureReason.notSignedIn => 'Please sign in to continue.',
    AuthFailureReason.signInFailed =>
      "We couldn't sign you in. Please try again.",
    AuthFailureReason.accountDeletionIncomplete =>
      "We couldn't finish deleting your account. Please try again.",
  };

  @override
  List<Object?> get props => [...super.props, reason, email];
}

/// Anything not covered by the other failures.
final class UnknownFailure extends Failure {
  const UnknownFailure({
    super.code = 'unknown_error',
    super.userMessage = 'Something went wrong. Please try again.',
    super.technicalMessage,
  });
}
