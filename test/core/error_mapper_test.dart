import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:isar/isar.dart';
import 'package:smart_receipt/core/error/error_mapper.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/core/error/failures.dart';

void main() {
  void expectMaps(Object error, Type failureType, {String? code}) {
    final failure = mapErrorToFailure(error, StackTrace.current);
    expect(failure.runtimeType, failureType, reason: '$error');
    if (code != null) expect(failure.code, code);
    expect(failure.technicalMessage, contains('${error.runtimeType}'));
    expect(failure.userMessage, isNotEmpty);
  }

  group('typed data-source exceptions', () {
    test('CacheException -> DatabaseFailure', () {
      expectMaps(const CacheException('x'), DatabaseFailure);
    });
    test('NetworkException -> NetworkFailure', () {
      expectMaps(const NetworkException('x'), NetworkFailure);
    });
    test('AppTimeoutException -> TimeoutFailure', () {
      expectMaps(const AppTimeoutException('x'), TimeoutFailure);
    });
    test('AiServiceException -> AiFailure', () {
      expectMaps(const AiServiceException('x'), AiFailure);
    });
    test('ParseException -> ParseFailure', () {
      expectMaps(const ParseException('x'), ParseFailure);
    });
    test('PermissionException -> PermissionFailure', () {
      expectMaps(const PermissionException('x'), PermissionFailure);
    });
  });

  group('platform and package errors', () {
    test('SocketException -> NetworkFailure', () {
      expectMaps(const SocketException('Failed host lookup'), NetworkFailure);
    });
    test('http.ClientException -> NetworkFailure', () {
      expectMaps(http.ClientException('Connection closed'), NetworkFailure);
    });
    test('dart:async TimeoutException -> TimeoutFailure', () {
      expectMaps(TimeoutException('slow'), TimeoutFailure);
    });
    test('GenerativeAIException -> AiFailure', () {
      expectMaps(GenerativeAIException('quota'), AiFailure, code: 'ai_error');
    });
    test('InvalidApiKey -> AiFailure with its own code', () {
      expectMaps(
        InvalidApiKey('API key not valid'),
        AiFailure,
        code: 'ai_invalid_api_key',
      );
    });
    test('UnsupportedUserLocation -> AiFailure with its own code', () {
      expectMaps(
        UnsupportedUserLocation(),
        AiFailure,
        code: 'ai_unsupported_location',
      );
    });
    test('ServerException -> AiFailure', () {
      expectMaps(ServerException('500'), AiFailure);
    });
    test('GenerativeAISdkException -> AiFailure', () {
      expectMaps(GenerativeAISdkException('bad response'), AiFailure);
    });
    test('FormatException -> ParseFailure', () {
      expectMaps(const FormatException('bad json'), ParseFailure);
    });
    test('IsarError -> DatabaseFailure', () {
      expectMaps(IsarError('disk full'), DatabaseFailure);
    });
    test('anything else -> UnknownFailure', () {
      expectMaps(StateError('boom'), UnknownFailure);
      expectMaps('a string', UnknownFailure);
    });
  });

  test('a Failure passes through unchanged', () {
    const failure = ValidationFailure(userMessage: 'bad');
    expect(mapErrorToFailure(failure), same(failure));
  });

  group('AuthException codes', () {
    const cases = <String, AuthFailureReason>{
      'invalid-credential': AuthFailureReason.invalidCredentials,
      'invalid-login-credentials': AuthFailureReason.invalidCredentials,
      'wrong-password': AuthFailureReason.invalidCredentials,
      'invalid-email': AuthFailureReason.invalidCredentials,
      'user-mismatch': AuthFailureReason.invalidCredentials,
      'user-not-found': AuthFailureReason.userNotFound,
      'email-already-in-use': AuthFailureReason.emailAlreadyInUse,
      'credential-already-in-use': AuthFailureReason.emailAlreadyInUse,
      'weak-password': AuthFailureReason.weakPassword,
      'user-disabled': AuthFailureReason.userDisabled,
      'too-many-requests': AuthFailureReason.tooManyRequests,
      'requires-recent-login': AuthFailureReason.requiresRecentLogin,
      'account-exists-with-different-credential':
          AuthFailureReason.accountExistsWithDifferentCredential,
      AuthException.googleSignInCancelled:
          AuthFailureReason.googleSignInCancelled,
      AuthException.emailNotVerified: AuthFailureReason.emailNotVerified,
      AuthException.notSignedIn: AuthFailureReason.notSignedIn,
      'no-current-user': AuthFailureReason.notSignedIn,
      'user-token-expired': AuthFailureReason.notSignedIn,
      'permission-denied': AuthFailureReason.notSignedIn,
      'unauthenticated': AuthFailureReason.notSignedIn,
      'operation-not-allowed': AuthFailureReason.signInFailed,
      'provider-already-linked': AuthFailureReason.signInFailed,
      AuthException.googleSignInFailed: AuthFailureReason.signInFailed,
      AuthException.noPendingCredential: AuthFailureReason.signInFailed,
    };

    cases.forEach((code, reason) {
      test('$code -> ${reason.name}', () {
        final failure = mapErrorToFailure(
          AuthException(code, email: 'a@b.co', cause: 'raw'),
        );
        expect(failure, isA<AuthFailure>());
        failure as AuthFailure;
        expect(failure.reason, reason);
        expect(failure.email, 'a@b.co');
        expect(failure.technicalMessage, contains(code));
        expect(failure.userMessage, isNot(contains('raw')));
      });
    });

    test('network-request-failed -> NetworkFailure', () {
      expectMaps(const AuthException('network-request-failed'), NetworkFailure);
    });

    test('an unknown code -> UnknownFailure', () {
      expectMaps(const AuthException('internal-error'), UnknownFailure);
    });

    test('toString keeps the message and cause for logs', () {
      expect(
        const AuthException('x', message: 'msg', cause: 'why').toString(),
        'AuthException: msg (why)',
      );
    });
  });
}
