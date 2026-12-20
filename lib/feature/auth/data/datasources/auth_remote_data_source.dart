import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';

/// Firebase Authentication, behind an interface so the repository can be
/// tested with a fake. Every method throws [AuthException] on failure.
abstract interface class AuthRemoteDataSource {
  /// Emits on sign-in, sign-out, token refresh and profile changes.
  Stream<AppUser?> userChanges();
  AppUser? get currentUser;

  /// When the current user last signed in, or null when signed out.
  DateTime? get lastSignInTime;

  Future<AppUser> createUser({required String email, required String password});
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  /// Signs in with a Google ID token. On
  /// `account-exists-with-different-credential` the credential is kept so
  /// [linkPendingGoogleCredential] can attach it after a password sign-in.
  Future<AppUser> signInWithGoogle(String idToken);
  bool get hasPendingGoogleCredential;
  Future<AppUser> linkPendingGoogleCredential();

  Future<void> updateDisplayName(String displayName);
  Future<void> sendEmailVerification();

  /// Reloads the user and refreshes the ID token, so a newly verified email
  /// reaches the Firestore rules.
  Future<AppUser> reload();
  Future<void> sendPasswordReset(String email);
  Future<void> reauthenticateWithPassword(String password);
  Future<void> reauthenticateWithGoogle(String idToken);
  Future<void> deleteUser();
  Future<void> signOut();
}

/// [AuthRemoteDataSource] over firebase_auth.
class FirebaseAuthDataSource implements AuthRemoteDataSource {
  final FirebaseAuth _auth;
  AuthCredential? _pendingGoogleCredential;

  FirebaseAuthDataSource([FirebaseAuth? auth])
    : _auth = auth ?? FirebaseAuth.instance;

  static AppUser? toAppUser(User? user) => user == null
      ? null
      : AppUser(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          photoUrl: user.photoURL,
          emailVerified: user.emailVerified,
          providerIds: [for (final info in user.providerData) info.providerId],
        );

  User _requireUser() =>
      _auth.currentUser ??
      (throw const AuthException(AuthException.notSignedIn));

  AppUser _current() => toAppUser(_requireUser())!;

  Future<T> _run<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on FirebaseAuthException catch (error) {
      throw AuthException(error.code, email: error.email, cause: error);
    }
  }

  @override
  Stream<AppUser?> userChanges() => _auth.userChanges().map(toAppUser);

  @override
  AppUser? get currentUser => toAppUser(_auth.currentUser);

  @override
  DateTime? get lastSignInTime => _auth.currentUser?.metadata.lastSignInTime;

  @override
  Future<AppUser> createUser({
    required String email,
    required String password,
  }) => _run(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return toAppUser(credential.user) ?? _current();
  });

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) => _run(() async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return toAppUser(credential.user) ?? _current();
  });

  @override
  Future<AppUser> signInWithGoogle(String idToken) async {
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    try {
      final result = await _auth.signInWithCredential(credential);
      _pendingGoogleCredential = null;
      return toAppUser(result.user) ?? _current();
    } on FirebaseAuthException catch (error) {
      if (error.code == 'account-exists-with-different-credential') {
        _pendingGoogleCredential = credential;
      }
      throw AuthException(error.code, email: error.email, cause: error);
    }
  }

  @override
  bool get hasPendingGoogleCredential => _pendingGoogleCredential != null;

  @override
  Future<AppUser> linkPendingGoogleCredential() => _run(() async {
    final pending =
        _pendingGoogleCredential ??
        (throw const AuthException(AuthException.noPendingCredential));
    await _requireUser().linkWithCredential(pending);
    _pendingGoogleCredential = null;
    return reload();
  });

  @override
  Future<void> updateDisplayName(String displayName) =>
      _run(() => _requireUser().updateDisplayName(displayName));

  @override
  Future<void> sendEmailVerification() =>
      _run(() => _requireUser().sendEmailVerification());

  @override
  Future<AppUser> reload() => _run(() async {
    final user = _requireUser();
    await user.reload();
    await _auth.currentUser?.getIdToken(true);
    return _current();
  });

  @override
  Future<void> sendPasswordReset(String email) =>
      _run(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> reauthenticateWithPassword(String password) => _run(() async {
    final user = _requireUser();
    final email =
        user.email ?? (throw const AuthException(AuthException.notSignedIn));
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
  });

  @override
  Future<void> reauthenticateWithGoogle(String idToken) => _run(
    () => _requireUser().reauthenticateWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    ),
  );

  @override
  Future<void> deleteUser() => _run(() => _requireUser().delete());

  @override
  Future<void> signOut() => _run(() async {
    _pendingGoogleCredential = null;
    await _auth.signOut();
  });
}
