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
