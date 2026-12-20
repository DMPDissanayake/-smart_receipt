import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_receipt/core/error/exceptions.dart';

/// Turns a Firestore error code into the app's typed exception.
AppException firestoreException(String code, String action, {Object? cause}) =>
    switch (code) {
      'unavailable' => NetworkException('Could not $action', cause: cause),
      'deadline-exceeded' => AppTimeoutException(
        'Could not $action',
        cause: cause,
      ),
      'permission-denied' || 'unauthenticated' => AuthException(
        code,
        message: 'Could not $action',
        cause: cause,
      ),
      _ => CacheException('Could not $action ($code)', cause: cause),
    };

/// Runs a Firestore call and rethrows its errors as typed exceptions.
Future<T> runFirestore<T>(String action, Future<T> Function() body) async {
  try {
    return await body();
  } on FirebaseException catch (error) {
    throw firestoreException(error.code, action, cause: error);
  }
}
