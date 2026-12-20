import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_receipt/core/firebase/firestore_errors.dart';
import 'package:smart_receipt/core/firebase/firestore_paths.dart';
import 'package:smart_receipt/feature/auth/data/mappers/user_profile_mapper.dart';

/// The `users/{uid}` profile document. Throws typed exceptions (see
/// firestoreException).
abstract interface class UserProfileRemoteDataSource {
  Future<UserProfile?> get(String uid);

  /// Writes a new document. Used right after sign-up, before the email is
  /// verified: the rules allow only this create until then.
  Future<void> create(String uid, UserProfile profile);

  /// Creates the document when it does not exist yet; never overwrites.
  Future<void> ensure(String uid, UserProfile profile);
  Future<void> updateDisplayName(String uid, String displayName);
  Future<void> markLegacyMigrated(String uid);
  Future<void> delete(String uid);
}

class FirestoreUserProfileDataSource implements UserProfileRemoteDataSource {
  final FirebaseFirestore _firestore;

  FirestoreUserProfileDataSource([FirebaseFirestore? firestore])
    : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _firestore.collection(FirestorePaths.users).doc(uid);

  @override
  Future<UserProfile?> get(String uid) =>
      runFirestore('read profile', () async {
        final snapshot = await _doc(uid).get();
        final data = snapshot.data();
        return data == null ? null : UserProfileMapper.fromMap(data);
      });

  Map<String, dynamic> _newDocument(UserProfile profile) => {
    ...UserProfileMapper.toNewDocument(profile),
    UserProfileMapper.createdAt: FieldValue.serverTimestamp(),
    UserProfileMapper.updatedAt: FieldValue.serverTimestamp(),
  };

  @override
  Future<void> create(String uid, UserProfile profile) => runFirestore(
    'create profile',
    () => _doc(uid).set(_newDocument(profile)),
  );

  @override
  Future<void> ensure(String uid, UserProfile profile) =>
      runFirestore('create profile', () async {
        final snapshot = await _doc(uid).get();
        if (snapshot.exists) return;
        await _doc(uid).set(_newDocument(profile));
      });

  @override
  Future<void> updateDisplayName(String uid, String displayName) =>
      runFirestore(
        'update profile',
        () => _doc(uid).update({
          UserProfileMapper.displayName: displayName,
          UserProfileMapper.updatedAt: FieldValue.serverTimestamp(),
        }),
      );

  @override
  Future<void> markLegacyMigrated(String uid) => runFirestore(
    'update profile',
    () => _doc(uid).update({
      UserProfileMapper.legacyMigrated: true,
      UserProfileMapper.updatedAt: FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> delete(String uid) =>
      runFirestore('delete profile', () => _doc(uid).delete());
}
