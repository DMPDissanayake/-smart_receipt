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
      final failure = mapErrorToFailure(error, stackTrace);
      final message = '${failure.code}: ${failure.technicalMessage}';
      if (failure is UnknownFailure || failure is DatabaseFailure) {
        logger.error(message, error: error, stackTrace: stackTrace);
      } else {
        logger.warning(message, stackTrace: stackTrace);
      }
      return Err(failure);
    }
  }
}
