import 'package:flutter/foundation.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';

/// Routes uncaught Flutter framework errors and platform errors to [logger].
///
/// Errors from async code outside Flutter are caught by the
/// runZonedGuarded call in main.dart, which also uses [logZoneError].
void installGlobalErrorHandlers(AppLogger logger) {
  FlutterError.onError = (details) {
    logger.error(
      'Flutter error: ${details.exceptionAsString()}',
      error: details.exception,
      stackTrace: details.stack,
    );
    if (kDebugMode) FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.error(
      'Uncaught platform error',
      error: error,
      stackTrace: stackTrace,
      fatal: true,
    );
    return true;
  };
}

/// The runZonedGuarded error callback.
void logZoneError(AppLogger logger, Object error, StackTrace stackTrace) {
  logger.error(
    'Uncaught zone error',
    error: error,
    stackTrace: stackTrace,
    fatal: true,
  );
}
