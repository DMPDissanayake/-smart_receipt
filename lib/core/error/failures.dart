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

/// Anything not covered by the other failures.
final class UnknownFailure extends Failure {
  const UnknownFailure({
    super.code = 'unknown_error',
    super.userMessage = 'Something went wrong. Please try again.',
    super.technicalMessage,
  });
}
