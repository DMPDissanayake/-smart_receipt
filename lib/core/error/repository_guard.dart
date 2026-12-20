import 'dart:async';

import 'package:smart_receipt/core/error/error_mapper.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/result/result.dart';

/// For repository implementations only: runs a data-source call and turns
/// any exception into an [Err] through [mapErrorToFailure].
///
/// This is the one try/catch that converts exceptions to failures. The
/// failure's technical message and stack trace are logged here; the user
/// message travels on to the UI.
mixin RepositoryGuard {
  AppLogger get logger;

  Future<Result<T>> guard<T>(Future<T> Function() body) async {
    try {
      return Success(await body());
    } on Object catch (error, stackTrace) {
      return Err(_toFailure(error, stackTrace));
    }
  }

  /// Like [guard], for a stream: each value becomes a [Success] and each
  /// error (including one thrown while starting it) an [Err]. The stream
  /// itself never errors.
  Stream<Result<T>> guardStream<T>(Stream<T> Function() body) async* {
    final Stream<T> source;
    try {
      source = body();
    } on Object catch (error, stackTrace) {
      yield Err(_toFailure(error, stackTrace));
      return;
    }
    yield* source.transform(
      StreamTransformer<T, Result<T>>.fromHandlers(
        handleData: (value, sink) => sink.add(Success(value)),
        handleError: (error, stackTrace, sink) =>
            sink.add(Err(_toFailure(error, stackTrace))),
      ),
    );
  }

  Failure _toFailure(Object error, StackTrace stackTrace) {
    final failure = mapErrorToFailure(error, stackTrace);
    final message = '${failure.code}: ${failure.technicalMessage}';
    if (failure is UnknownFailure || failure is DatabaseFailure) {
      logger.error(message, error: error, stackTrace: stackTrace);
    } else {
      logger.warning(message, stackTrace: stackTrace);
    }
    return failure;
  }
}
