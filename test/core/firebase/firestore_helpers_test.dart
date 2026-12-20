import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/core/error/error_mapper.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/firebase/firestore_errors.dart';
import 'package:smart_receipt/core/firebase/firestore_paths.dart';

void main() {
  group('firestoreException', () {
    test('maps each code family to a typed exception', () {
      expect(
        firestoreException('unavailable', 'read'),
        isA<NetworkException>(),
      );
      expect(
        firestoreException('deadline-exceeded', 'read'),
        isA<AppTimeoutException>(),
      );
      for (final code in ['permission-denied', 'unauthenticated']) {
        final error = firestoreException(code, 'read');
        expect(error, isA<AuthException>());
        expect((error as AuthException).code, code);
        expect(
          (mapErrorToFailure(error) as AuthFailure).reason,
          AuthFailureReason.notSignedIn,
        );
      }
      final other = firestoreException('aborted', 'save receipt');
      expect(other, isA<CacheException>());
      expect(other.message, 'Could not save receipt (aborted)');
    });
  });

  group('runFirestore', () {
    test('returns the value', () async {
      expect(await runFirestore('read', () async => 3), 3);
    });

    test('rethrows FirebaseException as a typed exception', () async {
      await expectLater(
        runFirestore<void>(
          'read',
          () async => throw FirebaseException(
            plugin: 'cloud_firestore',
            code: 'unavailable',
          ),
        ),
        throwsA(isA<NetworkException>()),
      );
    });

    test('leaves other errors alone', () async {
      await expectLater(
        runFirestore<void>('read', () async => throw StateError('x')),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('chunked', () {
    test('splits in order with a short last chunk', () {
      expect(chunked([1, 2, 3, 4, 5], 2), [
        [1, 2],
        [3, 4],
        [5],
      ]);
      expect(chunked(<int>[], 400), isEmpty);
      expect(chunked(List.generate(800, (i) => i), 400).length, 2);
      expect(chunked(List.generate(801, (i) => i), 400).length, 3);
    });

    test('rejects a size below 1', () {
      expect(() => chunked([1], 0), throwsArgumentError);
    });
  });
}
