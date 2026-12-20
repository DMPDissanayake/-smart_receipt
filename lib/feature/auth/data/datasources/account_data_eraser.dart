import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_receipt/core/firebase/firestore_errors.dart';
import 'package:smart_receipt/core/firebase/firestore_paths.dart';

/// Deletes everything an account stores in the cloud. Each step must be
/// confirmed by the server, so a failure leaves a clear state.
abstract interface class AccountDataEraser {
  Future<void> deleteAllReceipts(String uid);
  Future<void> deleteProfile(String uid);
}

class FirestoreAccountDataEraser implements AccountDataEraser {
  final FirebaseFirestore _firestore;
  final Duration timeout;

  FirestoreAccountDataEraser([
    FirebaseFirestore? firestore,
    this.timeout = const Duration(seconds: 30),
  ]) : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _firestore.collection(FirestorePaths.users).doc(uid);

  @override
  Future<void> deleteAllReceipts(String uid) =>
      runFirestore('delete receipts', () async {
        final receipts = _user(uid).collection(FirestorePaths.receipts);
        while (true) {
          // Read from the server: the local cache may not hold every receipt.
          final page = await receipts
              .limit(FirestorePaths.maxBatchWrites)
              .get(const GetOptions(source: Source.server))
              .timeout(timeout);
          if (page.docs.isEmpty) return;
          final batch = _firestore.batch();
          for (final doc in page.docs) {
            batch.delete(doc.reference);
          }
          await batch.commit().timeout(timeout);
        }
      });

  @override
  Future<void> deleteProfile(String uid) => runFirestore(
    'delete profile',
    () => _user(uid).delete().timeout(timeout),
  );
}
