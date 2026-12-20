import 'dart:async';
import 'dart:io';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:isar/isar.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/core/error/failures.dart';

/// Maps any error to a [Failure]. The single place that decides which
/// failure an exception becomes; used by repositories only.
///
/// [Failure.technicalMessage] keeps the error type and text for logs.
Failure mapErrorToFailure(Object error, [StackTrace? stackTrace]) {
  final technical = '${error.runtimeType}: $error';
  return switch (error) {
    Failure() => error,
    // Typed exceptions from our data sources.
    CacheException() => DatabaseFailure(technicalMessage: technical),
    NetworkException() => NetworkFailure(technicalMessage: technical),
    AppTimeoutException() => TimeoutFailure(technicalMessage: technical),
    AiServiceException() => AiFailure(technicalMessage: technical),
    ParseException() => ParseFailure(technicalMessage: technical),
    PermissionException() => PermissionFailure(technicalMessage: technical),
    AuthException() => mapAuthException(error),
    // Platform and package errors that reach a repository unwrapped.
    SocketException() ||
    http.ClientException() => NetworkFailure(technicalMessage: technical),
    TimeoutException() => TimeoutFailure(technicalMessage: technical),
    InvalidApiKey() => AiFailure(
      code: 'ai_invalid_api_key',
      technicalMessage: technical,
    ),
    UnsupportedUserLocation() => AiFailure(
      code: 'ai_unsupported_location',
      userMessage: 'The AI service is not available in your region.',
      technicalMessage: technical,
    ),
    GenerativeAIException() ||
    GenerativeAISdkException() => AiFailure(technicalMessage: technical),
    FormatException() => ParseFailure(technicalMessage: technical),
    IsarError() => DatabaseFailure(technicalMessage: technical),
    _ => UnknownFailure(technicalMessage: technical),
  };
}

/// Maps an [AuthException] by its Firebase Auth (or app) code.
///
/// Codes are listed explicitly so each one is tested. Unknown codes become
/// [UnknownFailure], so an unexpected error never shows a misleading message.
Failure mapAuthException(AuthException error) {
  final technical = '${error.runtimeType}: $error';
  AuthFailure auth(AuthFailureReason reason) =>
      AuthFailure(reason, technicalMessage: technical, email: error.email);
  return switch (error.code) {
    'invalid-credential' ||
    'invalid-login-credentials' ||
    'wrong-password' ||
    'invalid-email' ||
    'user-mismatch' => auth(AuthFailureReason.invalidCredentials),
    'user-not-found' => auth(AuthFailureReason.userNotFound),
    'email-already-in-use' ||
    'credential-already-in-use' => auth(AuthFailureReason.emailAlreadyInUse),
    'weak-password' => auth(AuthFailureReason.weakPassword),
    'user-disabled' => auth(AuthFailureReason.userDisabled),
    'too-many-requests' => auth(AuthFailureReason.tooManyRequests),
    'requires-recent-login' => auth(AuthFailureReason.requiresRecentLogin),
    'account-exists-with-different-credential' => auth(
      AuthFailureReason.accountExistsWithDifferentCredential,
    ),
    AuthException.googleSignInCancelled => auth(
      AuthFailureReason.googleSignInCancelled,
    ),
    AuthException.emailNotVerified => auth(AuthFailureReason.emailNotVerified),
    AuthException.notSignedIn ||
    'no-current-user' ||
    'user-token-expired' ||
    'permission-denied' ||
    'unauthenticated' => auth(AuthFailureReason.notSignedIn),
    'operation-not-allowed' ||
    'provider-already-linked' ||
    AuthException.googleSignInFailed ||
    AuthException.noPendingCredential => auth(AuthFailureReason.signInFailed),
    'network-request-failed' => NetworkFailure(technicalMessage: technical),
    _ => UnknownFailure(technicalMessage: technical),
  };
}
