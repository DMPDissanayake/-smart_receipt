import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/app/startup_error_app.dart';
import 'package:smart_receipt/core/firebase/firebase_startup.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/logging/crash_reporter.dart';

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

void main() {
  late RecordingReporter reporter;
  late List<String> logged;
  late AppLogger logger;

  setUp(() {
    reporter = RecordingReporter();
    logged = [];
    logger = AppLogger(
      crashReporter: reporter,
      minLevel: LogLevel.debug,
      sink: (level, message, {error, stackTrace}) =>
          logged.add('$level $message $error'),
    );
  });

  group('startFirebase', () {
    test(
      'returns true and logs nothing when initialization succeeds',
      () async {
        var calls = 0;
        final ready = await startFirebase(
          logger,
          initialize: () async => calls++,
        );

        expect(ready, isTrue);
        expect(calls, 1);
        expect(logged, isEmpty);
        expect(reporter.reasons, isEmpty);
      },
    );

    test('returns false and reports an async failure as fatal', () async {
      final ready = await startFirebase(
        logger,
        initialize: () async => throw Exception('no default app'),
      );

      expect(ready, isFalse);
      expect(logged.single, contains('Firebase initialization failed'));
      expect(logged.single, contains('no default app'));
      expect(reporter.reasons, ['Firebase initialization failed']);
      expect(reporter.fatal, [true]);
    });

    test(
      'catches a synchronous throw, such as an unsupported platform',
      () async {
        final ready = await startFirebase(
          logger,
          initialize: () => throw UnsupportedError('linux'),
        );

        expect(ready, isFalse);
        expect(reporter.fatal, [true]);
      },
    );
  });

  testWidgets('StartupErrorApp shows a safe message without details', (
    tester,
  ) async {
    await tester.pumpWidget(const StartupErrorApp());

    expect(find.text(StartupErrorApp.title), findsOneWidget);
    expect(find.text(StartupErrorApp.message), findsOneWidget);
    expect(find.textContaining('Firebase'), findsNothing);
    expect(find.textContaining('Exception'), findsNothing);
  });
}
