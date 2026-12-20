import 'dart:async';

import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/entities/reauthentication.dart';
import 'package:smart_receipt/feature/auth/domain/repositories/auth_repository.dart';

const verifiedUser = AppUser(
  uid: 'uid-1',
  email: 'ann@example.com',
  displayName: 'Ann Lee',
  emailVerified: true,
  providerIds: [AuthProviderIds.password],
);

const unverifiedUser = AppUser(
  uid: 'uid-1',
  email: 'ann@example.com',
  displayName: 'Ann Lee',
  providerIds: [AuthProviderIds.password],
);

const googleUser = AppUser(
  uid: 'uid-2',
  email: 'bob@gmail.com',
  displayName: 'Bob Ray',
  photoUrl: 'https://example.com/bob.png',
  providerIds: [AuthProviderIds.google],
);

/// Scriptable [AuthRepository]. Every action records its name in [calls]
/// and returns the matching `*Result` field; [failure] overrides them all.
class FakeAuthRepository implements AuthRepository {
  final StreamController<AppUser?> _users = StreamController.broadcast();
  AppUser? currentUser;
  Failure? failure;
  final List<String> calls = [];

  Result<AppUser>? signUpResult;
  Result<AppUser>? signInResult;
  Result<AppUser>? googleResult;
  Result<AppUser>? linkResult;
  Result<AppUser>? reloadResult;
  Result<AppUser>? updateNameResult;
  Result<void> signOutResult = const Success(null);
  Result<void> verificationResult = const Success(null);
  Result<void> resetResult = const Success(null);
  Result<void> deleteResult = const Success(null);
  Reauthentication? lastReauthentication;

  FakeAuthRepository({this.currentUser});

  /// Pushes a new auth state to listeners, like Firebase would.
  void emit(AppUser? user) {
    currentUser = user;
    _users.add(user);
  }

  Future<void> close() => _users.close();

  Result<T> _respond<T>(String name, Result<T> result) {
    calls.add(name);
    final failure = this.failure;
    return failure == null ? result : Err(failure);
  }

  Result<AppUser> _user(Result<AppUser>? result) =>
      result ?? Success(currentUser ?? verifiedUser);

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield currentUser;
    yield* _users.stream;
  }

  @override
  Future<Result<AppUser?>> getCurrentUser() async =>
      _respond('getCurrentUser', Success(currentUser));

  @override
  Future<Result<AppUser>> signUpWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) async => _respond('signUp:$displayName:$email', _user(signUpResult));

  @override
  Future<Result<AppUser>> signInWithEmail({
    required String email,
    required String password,
  }) async => _respond('signIn:$email', _user(signInResult));

  @override
  Future<Result<AppUser>> signInWithGoogle() async =>
      _respond('google', _user(googleResult));

  @override
  Future<Result<AppUser>> linkPendingGoogleCredential({
    required String email,
    required String password,
  }) async => _respond('link:$email', _user(linkResult));

  @override
  Future<Result<void>> signOut() async => _respond('signOut', signOutResult);

  @override
  Future<Result<void>> sendEmailVerification() async =>
      _respond('sendVerification', verificationResult);

  @override
  Future<Result<AppUser>> reloadUser() async =>
      _respond('reload', _user(reloadResult));

  @override
  Future<Result<void>> sendPasswordReset(String email) async =>
      _respond('reset:$email', resetResult);

  @override
  Future<Result<AppUser>> updateDisplayName(String displayName) async =>
      _respond('updateName:$displayName', _user(updateNameResult));

  @override
  Future<Result<void>> deleteAccount({
    Reauthentication? reauthentication,
  }) async {
    lastReauthentication = reauthentication;
    return _respond('delete', deleteResult);
  }
}
