import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:smart_receipt/core/logging/crash_reporter.dart';

enum LogLevel { debug, info, warning, error }

/// Writes one log record. Swappable for tests.
typedef LogSink =
    void Function(
      LogLevel level,
      String message, {
      Object? error,
      StackTrace? stackTrace,
    });

void _developerSink(
  LogLevel level,
  String message, {
  Object? error,
  StackTrace? stackTrace,
}) {
  developer.log(
    message,
    name: 'smart_receipt',
    level: switch (level) {
      LogLevel.debug => 500,
      LogLevel.info => 800,
      LogLevel.warning => 900,
      LogLevel.error => 1000,
    },
    error: error,
    stackTrace: stackTrace,
  );
}

/// The app's logger: a thin wrapper over dart:developer.
///
/// Messages and error text are passed through [redact], so API keys never
/// reach the logs. Callers must not log receipt images or other personal
/// data. [error] records are also sent to the [CrashReporter].
class AppLogger {
  final CrashReporter crashReporter;
  final LogLevel minLevel;
  final LogSink sink;

  const AppLogger({
    this.crashReporter = const NoopCrashReporter(),
    this.minLevel = kReleaseMode ? LogLevel.info : LogLevel.debug,
    this.sink = _developerSink,
  });

  static final RegExp _googleApiKey = RegExp(r'AIza[0-9A-Za-z_\-]{20,}');
  static final RegExp _keyParam = RegExp(
    r'((?:api[_-]?key|key)=)[^&\s]+',
    caseSensitive: false,
  );

  /// Removes API keys from [text].
  static String redact(String text) => text
      .replaceAll(_googleApiKey, '<redacted>')
      .replaceAllMapped(_keyParam, (m) => '${m[1]}<redacted>');

  void debug(String message) => _log(LogLevel.debug, message);

  void info(String message) => _log(LogLevel.info, message);

  void warning(String message, {Object? error, StackTrace? stackTrace}) =>
      _log(LogLevel.warning, message, error: error, stackTrace: stackTrace);

  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    bool fatal = false,
  }) {
    _log(LogLevel.error, message, error: error, stackTrace: stackTrace);
    crashReporter.recordError(
      error ?? message,
      stackTrace,
      reason: redact(message),
      fatal: fatal,
    );
  }

  void _log(
    LogLevel level,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (level.index < minLevel.index) return;
    sink(
      level,
      redact(message),
      error: error == null ? null : redact('$error'),
      stackTrace: stackTrace,
    );
  }
}
