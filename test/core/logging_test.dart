import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/error/repository_guard.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/logging/crash_reporter.dart';
import 'package:smart_receipt/core/logging/global_error_handlers.dart';
import 'package:smart_receipt/core/network/connectivity_checker.dart';

class Record {
  final LogLevel level;
  final String message;
  final Object? error;
  Record(this.level, this.message, this.error);
}

class RecordingReporter implements CrashReporter {
  final List<String> reasons = [];
  final List<bool> fatal = [];
  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    required String reason,
    bool fatal = false,
  }) async {
    reasons.add(reason);
    this.fatal.add(fatal);
  }
}

class GuardedRepo with RepositoryGuard {
  @override
  final AppLogger logger;
  GuardedRepo(this.logger);
}

void main() {
  late List<Record> records;
  late RecordingReporter reporter;
  late AppLogger logger;

  setUp(() {
    records = [];
    reporter = RecordingReporter();
    logger = AppLogger(
      crashReporter: reporter,
      minLevel: LogLevel.info,
      sink: (level, message, {error, stackTrace}) =>
          records.add(Record(level, message, error)),
    );
  });

  group('AppLogger', () {
    test('drops records below the minimum level', () {
      logger.debug('hidden');
      logger.info('shown');
      expect(records.map((r) => r.message), ['shown']);
    });

    test('redacts API keys from messages and errors', () {
      const key = 'AIzaSyA1234567890abcdefghijklmnopqrstuv';
      logger.warning('calling with $key', error: 'url?key=$key&x=1');
      expect(records.single.message, 'calling with <redacted>');
      expect(records.single.error, 'url?key=<redacted>&x=1');
      expect(
        AppLogger.redact('api_key=secret123 rest'),
        'api_key=<redacted> rest',
      );
    });

    test('error records also go to the crash reporter', () {
      logger.error('boom', error: StateError('x'), fatal: true);
      expect(records.single.level, LogLevel.error);
      expect(reporter.reasons, ['boom']);
      expect(reporter.fatal, [true]);
    });

    test('NoopCrashReporter accepts errors silently', () async {
      await const NoopCrashReporter().recordError('e', null, reason: 'r');
    });
  });

  group('RepositoryGuard', () {
    test('returns Success and logs nothing when the call works', () async {
      final result = await GuardedRepo(logger).guard(() async => 3);
      expect(result.getOrNull(), 3);
      expect(records, isEmpty);
    });

    test('expected failures are logged as warnings', () async {
      final result = await GuardedRepo(
        logger,
      ).guard<int>(() => throw const SocketException('offline'));
      expect(result.failureOrNull(), isA<NetworkFailure>());
      expect(records.single.level, LogLevel.warning);
      expect(records.single.message, startsWith('network_unavailable:'));
      expect(reporter.reasons, isEmpty);
    });

    test('unknown failures are logged as errors and reported', () async {
      final result = await GuardedRepo(
        logger,
      ).guard<int>(() => throw StateError('bug'));
      expect(result.failureOrNull(), isA<UnknownFailure>());
      expect(records.single.level, LogLevel.error);
      expect(reporter.reasons, hasLength(1));
    });
  });

  group('global error handlers', () {
    late FlutterExceptionHandler? previousFlutter;
    late ErrorCallback? previousPlatform;

    setUp(() {
      previousFlutter = FlutterError.onError;
      previousPlatform = WidgetsBinding.instance.platformDispatcher.onError;
    });

    tearDown(() {
      FlutterError.onError = previousFlutter;
      WidgetsBinding.instance.platformDispatcher.onError = previousPlatform;
    });

    testWidgets('route Flutter, platform and zone errors to the logger', (
      tester,
    ) async {
      installGlobalErrorHandlers(logger);
      final flutterHandler = FlutterError.onError!;
      final platformHandler =
          WidgetsBinding.instance.platformDispatcher.onError!;
      // Restore the test framework's handlers before it checks them.
      FlutterError.onError = previousFlutter;
      WidgetsBinding.instance.platformDispatcher.onError = previousPlatform;

      flutterHandler(FlutterErrorDetails(exception: StateError('layout')));
      expect(platformHandler(StateError('channel'), StackTrace.empty), isTrue);
      logZoneError(logger, StateError('async'), StackTrace.empty);

      expect(records, hasLength(3));
      expect(records.every((r) => r.level == LogLevel.error), isTrue);
      expect(records.first.message, contains('layout'));
      expect(reporter.fatal, [false, true, true]);
    });
  });

  group('DnsConnectivityChecker', () {
    test('online when the lookup returns an address', () async {
      final checker = DnsConnectivityChecker(
        lookup: (_) async => [InternetAddress.loopbackIPv4],
      );
      expect(await checker.hasConnection, isTrue);
    });

    test('offline when the lookup fails, is empty or times out', () async {
      expect(
        await DnsConnectivityChecker(
          lookup: (_) => throw const SocketException('no dns'),
        ).hasConnection,
        isFalse,
      );
      expect(
        await DnsConnectivityChecker(lookup: (_) async => []).hasConnection,
        isFalse,
      );
      expect(
        await DnsConnectivityChecker(
          timeout: const Duration(milliseconds: 5),
          lookup: (_) => Future.delayed(
            const Duration(seconds: 1),
            () => [InternetAddress.loopbackIPv4],
          ),
        ).hasConnection,
        isFalse,
      );
    });
  });
}
