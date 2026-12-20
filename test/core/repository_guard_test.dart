import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/error/repository_guard.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/result/result.dart';

class Guarded with RepositoryGuard {
  final List<String> logged = [];
  @override
  late final AppLogger logger = AppLogger(
    sink: (level, message, {error, stackTrace}) =>
        logged.add('${level.name} $message'),
  );
}

void main() {
  late Guarded guarded;
  setUp(() => guarded = Guarded());

  test('guard: success and logged failures', () async {
    expect(await guarded.guard(() async => 1), const Success(1));
    final result = await guarded.guard<int>(
      () async => throw const NetworkException('x'),
    );
    expect(result.failureOrNull(), isA<NetworkFailure>());
    expect(guarded.logged.single, startsWith('warning'));
    await guarded.guard<int>(() async => throw StateError('y'));
    expect(guarded.logged.last, startsWith('error'));
  });

  test('guardStream: values, errors as Err, never an error event', () async {
    final controller = StreamController<int>();
    final expectation = expectLater(
      guarded.guardStream(() => controller.stream),
      emitsInOrder([
        const Success(1),
        isA<Err<int>>().having(
          (e) => e.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
        const Success(2),
        emitsDone,
      ]),
    );
    controller
      ..add(1)
      ..addError(const NetworkException('offline'))
      ..add(2);
    await controller.close();
    await expectation;
  });

  test('guardStream: a throw while starting becomes one Err', () async {
    final results = await guarded
        .guardStream<int>(
          () => throw const AuthException(AuthException.notSignedIn),
        )
        .toList();
    expect(results, hasLength(1));
    expect(results.single.failureOrNull(), isA<AuthFailure>());
  });
}
