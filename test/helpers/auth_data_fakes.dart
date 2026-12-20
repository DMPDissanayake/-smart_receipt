import 'dart:async';

import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/feature/auth/data/datasources/account_data_eraser.dart';
import 'package:smart_receipt/feature/auth/data/datasources/auth_remote_data_source.dart';
import 'package:smart_receipt/feature/auth/data/datasources/google_sign_in_client.dart';
import 'package:smart_receipt/feature/auth/data/datasources/local_user_state.dart';
import 'package:smart_receipt/feature/auth/data/datasources/user_profile_remote_data_source.dart';
import 'package:smart_receipt/feature/auth/data/mappers/user_profile_mapper.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';

/// Shared call log, so tests can check the order across fakes.
typedef CallLog = List<String>;

/// Throws [errors]\[name] when set, after logging the call.
mixin _Scripted {
  CallLog get log;
  final Map<String, Object> errors = {};

  void call(String name) {
    log.add(name);
    final error = errors[name];
    if (error != null) throw error;
  }
}

class FakeAuthRemoteDataSource with _Scripted implements AuthRemoteDataSource {
  @override
  final CallLog log;
  final StreamController<AppUser?> users = StreamController.broadcast();
  AppUser? user;
  DateTime? lastSignIn;
  bool pending = false;

  FakeAuthRemoteDataSource(this.log, {this.user, this.lastSignIn});

  @override
  Stream<AppUser?> userChanges() => users.stream;

  @override
  AppUser? get currentUser => user;

  @override
  DateTime? get lastSignInTime => lastSignIn;

  @override
  Future<AppUser> createUser({
    required String email,
    required String password,
  }) async {
    call('createUser');
    return user = AppUser(
      uid: 'new-uid',
      email: email,
      providerIds: const [AuthProviderIds.password],
    );
  }

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    call('signInWithEmail');
    return user!;
  }

  @override
  Future<AppUser> signInWithGoogle(String idToken) async {
    log.add('signInWithGoogle:$idToken');
    final error = errors['signInWithGoogle'];
    if (error != null) {
      if (error is AuthException &&
          error.code == 'account-exists-with-different-credential') {
        pending = true;
      }
      throw error;
    }
    return user!;
  }

  @override
  bool get hasPendingGoogleCredential => pending;

  @override
  Future<AppUser> linkPendingGoogleCredential() async {
    call('link');
    pending = false;
    return user = AppUser(
      uid: user!.uid,
      email: user!.email,
      emailVerified: true,
      providerIds: const [AuthProviderIds.password, AuthProviderIds.google],
    );
  }

  @override
  Future<void> updateDisplayName(String displayName) async =>
      call('updateDisplayName:$displayName');

  @override
  Future<void> sendEmailVerification() async => call('sendEmailVerification');

  @override
  Future<AppUser> reload() async {
    call('reload');
    return user!;
  }

  @override
  Future<void> sendPasswordReset(String email) async =>
      call('sendPasswordReset:$email');

  @override
  Future<void> reauthenticateWithPassword(String password) async =>
      call('reauthPassword:$password');

  @override
  Future<void> reauthenticateWithGoogle(String idToken) async =>
      call('reauthGoogle:$idToken');

  @override
  Future<void> deleteUser() async {
    call('deleteUser');
    user = null;
  }

  @override
  Future<void> signOut() async {
    call('signOut');
    user = null;
  }
}

class FakeGoogleSignInClient with _Scripted implements GoogleSignInClient {
  @override
  final CallLog log;
  String idToken = 'google-token';

  FakeGoogleSignInClient(this.log);

  @override
  Future<String> authenticate() async {
    call('googleAuthenticate');
    return idToken;
  }

  @override
  Future<void> signOut() async => call('googleSignOut');

  @override
  Future<void> disconnect() async => call('googleDisconnect');
}

class FakeUserProfileDataSource
    with _Scripted
    implements UserProfileRemoteDataSource {
  @override
  final CallLog log;
  final Map<String, UserProfile> profiles = {};

  FakeUserProfileDataSource(this.log);

  @override
  Future<UserProfile?> get(String uid) async {
    call('getProfile');
    return profiles[uid];
  }

  @override
  Future<void> create(String uid, UserProfile profile) async {
    call('createProfile');
    profiles[uid] = profile;
  }

  @override
  Future<void> ensure(String uid, UserProfile profile) async {
    call('ensureProfile');
    profiles.putIfAbsent(uid, () => profile);
  }

  @override
  Future<void> updateDisplayName(String uid, String displayName) async {
    call('updateProfileName:$displayName');
    final old = profiles[uid]!;
    profiles[uid] = UserProfile(
      displayName: displayName,
      email: old.email,
      photoUrl: old.photoUrl,
      budget: old.budget,
      legacyMigrated: old.legacyMigrated,
    );
  }

  @override
  Future<void> markLegacyMigrated(String uid) async {
    call('markLegacyMigrated');
    final old = profiles[uid]!;
    profiles[uid] = UserProfile(
      displayName: old.displayName,
      email: old.email,
      photoUrl: old.photoUrl,
      budget: old.budget,
      legacyMigrated: true,
    );
  }

  @override
  Future<void> delete(String uid) async {
    call('deleteProfileDoc');
    profiles.remove(uid);
  }
}

class FakeAccountDataEraser with _Scripted implements AccountDataEraser {
  @override
  final CallLog log;
  FakeAccountDataEraser(this.log);

  @override
  Future<void> deleteAllReceipts(String uid) async =>
      call('deleteReceipts:$uid');

  @override
  Future<void> deleteProfile(String uid) async => call('deleteProfile:$uid');
}

class FakeLocalUserState with _Scripted implements LocalUserState {
  @override
  final CallLog log;
  FakeLocalUserState(this.log);

  @override
  Future<void> clear({required String uid}) async => call('clearLocal');
}
