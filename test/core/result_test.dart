import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/result/result.dart';

void main() {
  const failure = NetworkFailure();

  test('fold calls onSuccess for Success and onFailure for Err', () {
    String describe(Result<int> r) =>
        r.fold(onSuccess: (v) => 'ok $v', onFailure: (f) => 'err ${f.code}');
    expect(describe(const Success(2)), 'ok 2');
    expect(describe(const Err(failure)), 'err network_unavailable');
  });

  test('map transforms a success and keeps a failure', () {
    expect(const Success(2).map((v) => v * 10), const Success(20));
    expect(const Err<int>(failure).map((v) => v * 10), const Err<int>(failure));
  });

  test('getOrNull, failureOrNull and isSuccess', () {
    expect(const Success(3).getOrNull(), 3);
    expect(const Err<int>(failure).getOrNull(), isNull);
    expect(const Success(3).failureOrNull(), isNull);
    expect(const Err<int>(failure).failureOrNull(), failure);
    expect(const Success(3).isSuccess, isTrue);
    expect(const Err<int>(failure).isSuccess, isFalse);
  });

  test('equality and toString', () {
    expect(const Success(1), const Success(1));
    expect(const Success(1) == const Success(2), isFalse);
    expect(const Success(1).hashCode, const Success(1).hashCode);
    expect(const Err<int>(failure).hashCode, failure.hashCode);
    expect(const Success(1).toString(), 'Success(1)');
    expect(const Err<int>(failure).toString(), startsWith('Err('));
  });
}
