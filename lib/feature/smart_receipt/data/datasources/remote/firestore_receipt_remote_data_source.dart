import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_receipt/core/firebase/firestore_errors.dart';
import 'package:smart_receipt/core/firebase/firestore_paths.dart';
import 'package:smart_receipt/feature/smart_receipt/data/mappers/receipt_firestore_mapper.dart';

/// One receipt document: its id and raw fields.
class ReceiptDocument {
  final String id;
  final Map<String, dynamic> data;
  const ReceiptDocument(this.id, this.data);
}

/// The signed-in user's receipts in the cloud. Throws typed exceptions (see
/// firestoreException).
abstract interface class ReceiptCloudDataSource {
  /// Newest first; emits again on every change, local or remote.
  Stream<List<ReceiptDocument>> watchAll(String uid);
  Future<List<ReceiptDocument>> getAll(String uid);
  Future<ReceiptDocument?> getById(String uid, String id);

  /// A new unique document id.
  String newId(String uid);

  /// Creates ([merge] false) or merges into a document. Offline, the write
  /// is kept in the local cache and synced later; it counts as saved.
  Future<void> write(
    String uid,
    String id,
    Map<String, dynamic> data, {
    required bool merge,
  });

  /// Deletes a document; offline it is queued like [write].
  Future<void> delete(String uid, String id);

  /// Writes up to [FirestorePaths.maxBatchWrites] documents in one batch and
  /// waits until the server confirms it.
  Future<void> writeBatchConfirmed(String uid, List<ReceiptDocument> docs);
}

class FirestoreReceiptRemoteDataSource implements ReceiptCloudDataSource {
  final FirebaseFirestore _firestore;

  /// How long to wait for the server before treating a write as queued.
  final Duration queueAfter;

  /// How long a confirmed batch may take before it fails.
  final Duration confirmTimeout;

  FirestoreReceiptRemoteDataSource(
    this._firestore, {
    this.queueAfter = const Duration(seconds: 5),
    this.confirmTimeout = const Duration(seconds: 30),
  });

  CollectionReference<Map<String, dynamic>> _receipts(String uid) => _firestore
      .collection(FirestorePaths.users)
      .doc(uid)
      .collection(FirestorePaths.receipts);

  Query<Map<String, dynamic>> _newestFirst(String uid) =>
      _receipts(uid).orderBy(ReceiptFirestoreMapper.dateTime, descending: true);

  static List<ReceiptDocument> _docs(QuerySnapshot<Map<String, dynamic>> s) => [
    for (final doc in s.docs) ReceiptDocument(doc.id, doc.data()),
  ];

  @override
  Stream<List<ReceiptDocument>> watchAll(String uid) => _newestFirst(uid)
      .snapshots()
      .map(_docs)
      .handleError(
        (Object error) => throw error is FirebaseException
            ? firestoreException(error.code, 'watch receipts', cause: error)
            : error,
      );

  @override
  Future<List<ReceiptDocument>> getAll(String uid) => runFirestore(
    'read receipts',
    () async => _docs(await _newestFirst(uid).get()),
  );

  @override
  Future<ReceiptDocument?> getById(String uid, String id) =>
      runFirestore('read receipt', () async {
        final snapshot = await _receipts(uid).doc(id).get();
        final data = snapshot.data();
        return data == null ? null : ReceiptDocument(snapshot.id, data);
      });

  @override
  String newId(String uid) => _receipts(uid).doc().id;

  @override
  Future<void> write(
    String uid,
    String id,
    Map<String, dynamic> data, {
    required bool merge,
  }) => _queued(
    'save receipt',
    _receipts(uid).doc(id).set(data, SetOptions(merge: merge)),
  );

  @override
  Future<void> delete(String uid, String id) =>
      _queued('delete receipt', _receipts(uid).doc(id).delete());

  @override
  Future<void> writeBatchConfirmed(String uid, List<ReceiptDocument> docs) {
    if (docs.length > FirestorePaths.maxBatchWrites) {
      throw ArgumentError.value(docs.length, 'docs', 'too many for one batch');
    }
    return runFirestore('upload receipts', () async {
      final batch = _firestore.batch();
      for (final doc in docs) {
        batch.set(_receipts(uid).doc(doc.id), doc.data);
      }
      await batch.commit().timeout(confirmTimeout);
    });
  }

  /// Waits briefly for the server. Past [queueAfter] the write stays in
  /// Firestore's offline queue and is reported as saved.
  Future<void> _queued(String action, Future<void> write) async {
    final typed = runFirestore(action, () => write);
    try {
      await typed.timeout(queueAfter);
    } on TimeoutException {
      // Still pending: keep a handler so a late rejection is not unhandled.
      unawaited(typed.then<void>((_) {}, onError: (Object _) {}));
    }
  }
}
