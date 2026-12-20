import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/auth/data/repositories/auth_repository_impl.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/entities/reauthentication.dart';

import '../../../helpers/auth_data_fakes.dart';
import '../../../helpers/fake_auth_repository.dart';

AuthFailureReason? reasonOf(Result<Object?> result) =>
    switch (result.failureOrNull()) {
      AuthFailure(:final reason) => reason,
      _ => null,
    };

void main() {
  final now = DateTime(2026, 12, 21, 12);
  late CallLog log;
  late FakeAuthRemoteDataSource auth;
  late FakeGoogleSignInClient google;
  late FakeUserProfileDataSource profiles;
  late FakeAccountDataEraser eraser;
  late FakeLocalUserState localState;
  late List<String> logged;
  late AuthRepositoryImpl repository;

  setUp(() {
    log = [];
    logged = [];
    auth = FakeAuthRemoteDataSource(
      log,
      user: verifiedUser,
      lastSignIn: now.subtract(const Duration(minutes: 1)),
    );
    google = FakeGoogleSignInClient(log);
    profiles = FakeUserProfileDataSource(log);
    eraser = FakeAccountDataEraser(log);
    localState = FakeLocalUserState(log);
    repository = AuthRepositoryImpl(
      auth: auth,
      google: google,
      profiles: profiles,
      eraser: eraser,
      localState: localState,
      defaultBudget: 1000,
      clock: () => now,
      logger: AppLogger(
        sink: (level, message, {error, stackTrace}) => logged.add(message),
      ),
    );
  });

  group('authStateChanges', () {
    test('forwards users and drops stream errors after logging them', () async {
      final expectation = expectLater(
        repository.authStateChanges(),
        emitsInOrder([verifiedUser, null]),
      );
      auth.users
        ..add(verifiedUser)
        ..addError(StateError('boom'))
        ..add(null);
      await expectation;
      expect(logged.single, contains('Auth state stream error'));
    });
  });

  test('getCurrentUser', () async {
    expect(
      await repository.getCurrentUser(),
      const Success<AppUser?>(verifiedUser),
    );
  });

  group('signUpWithEmail', () {
    test('create -> name -> verification email -> profile, in order', () async {
      auth.user = null;
      final result = await repository.signUpWithEmail(
        displayName: 'Ann',
        email: 'ann@example.com',
        password: 'secret123',
      );
      expect(result.getOrNull()?.displayName, 'Ann');
      expect(log, [
        'createUser',
        'updateDisplayName:Ann',
        'sendEmailVerification',
        'createProfile',
      ]);
      expect(profiles.profiles['new-uid']?.budget, 1000);
      expect(profiles.profiles['new-uid']?.legacyMigrated, isFalse);
    });

    test('a failed create is mapped and nothing else runs', () async {
      auth.errors['createUser'] = const AuthException('email-already-in-use');
      final result = await repository.signUpWithEmail(
        displayName: 'Ann',
        email: 'ann@example.com',
        password: 'secret123',
      );
      expect(reasonOf(result), AuthFailureReason.emailAlreadyInUse);
      expect(log, ['createUser']);
    });

    test(
      'later steps are best effort: logged, sign-up still succeeds',
      () async {
        auth.errors['sendEmailVerification'] = const AuthException(
          'too-many-requests',
        );
        profiles.errors['createProfile'] = const NetworkException('offline');
        final result = await repository.signUpWithEmail(
          displayName: 'Ann',
          email: 'ann@example.com',
          password: 'secret123',
        );
        expect(result.isSuccess, isTrue);
        expect(logged, hasLength(2));
        expect(logged.first, contains('send verification email failed'));
      },
    );
  });

  test('signInWithEmail maps errors', () async {
    expect(
      (await repository.signInWithEmail(
        email: 'a@b.co',
        password: 'x',
      )).isSuccess,
      isTrue,
    );
    auth.errors['signInWithEmail'] = const AuthException('invalid-credential');
    final result = await repository.signInWithEmail(
      email: 'a@b.co',
      password: 'x',
    );
    expect(reasonOf(result), AuthFailureReason.invalidCredentials);
  });

  group('signInWithGoogle', () {
    test('picker -> Firebase credential -> profile ensured', () async {
      auth.user = googleUser;
      final result = await repository.signInWithGoogle();
      expect(result, const Success(googleUser));
      expect(log, [
        'googleAuthenticate',
        'signInWithGoogle:google-token',
        'ensureProfile',
      ]);
      expect(profiles.profiles[googleUser.uid]?.photoUrl, googleUser.photoUrl);
    });

    test(
      'a closed picker is googleSignInCancelled and Firebase is not called',
      () async {
        google.errors['googleAuthenticate'] = const AuthException(
          AuthException.googleSignInCancelled,
        );
        final result = await repository.signInWithGoogle();
        expect(reasonOf(result), AuthFailureReason.googleSignInCancelled);
        expect(log, ['googleAuthenticate']);
      },
    );

    test('account exists with a password: failure carries the email, then '
        'linking with the password attaches Google', () async {
      auth.user = unverifiedUser;
      auth.errors['signInWithGoogle'] = const AuthException(
        'account-exists-with-different-credential',
        email: 'ann@example.com',
      );
      final first = await repository.signInWithGoogle();
      final failure = first.failureOrNull()! as AuthFailure;
      expect(
        failure.reason,
        AuthFailureReason.accountExistsWithDifferentCredential,
      );
      expect(failure.email, 'ann@example.com');
      expect(auth.hasPendingGoogleCredential, isTrue);

      log.clear();
      final linked = await repository.linkPendingGoogleCredential(
        email: 'ann@example.com',
        password: 'secret123',
      );
      expect(log, ['signInWithEmail', 'link']);
      expect(linked.getOrNull()?.hasGoogle, isTrue);
      expect(linked.getOrNull()?.isVerified, isTrue);
    });

    test('linking without a pending credential fails safely', () async {
      final result = await repository.linkPendingGoogleCredential(
        email: 'ann@example.com',
        password: 'x',
      );
      expect(reasonOf(result), AuthFailureReason.signInFailed);
      expect(log, isEmpty);
    });

    test('a wrong password while linking is invalidCredentials', () async {
      auth.pending = true;
      auth.errors['signInWithEmail'] = const AuthException('wrong-password');
      final result = await repository.linkPendingGoogleCredential(
        email: 'ann@example.com',
        password: 'bad',
      );
      expect(reasonOf(result), AuthFailureReason.invalidCredentials);
      expect(log, ['signInWithEmail']);
    });
  });

  group('signOut', () {
    test('email user: Firebase only', () async {
      expect((await repository.signOut()).isSuccess, isTrue);
      expect(log, ['signOut']);
    });

    test(
      'Google user: Google too, and a Google error does not block',
      () async {
        auth.user = googleUser;
        google.errors['googleSignOut'] = StateError('no activity');
        expect((await repository.signOut()).isSuccess, isTrue);
        expect(log, ['googleSignOut', 'signOut']);
      },
    );
  });

  test('sendEmailVerification, reloadUser, sendPasswordReset', () async {
    expect((await repository.sendEmailVerification()).isSuccess, isTrue);
    expect(await repository.reloadUser(), const Success(verifiedUser));
    expect((await repository.sendPasswordReset('a@b.co')).isSuccess, isTrue);
    expect(log, [
      'sendEmailVerification',
      'reload',
      'sendPasswordReset:a@b.co',
    ]);
    auth.errors['sendPasswordReset:x@y.co'] = const AuthException(
      'user-not-found',
    );
    expect(
      reasonOf(await repository.sendPasswordReset('x@y.co')),
      AuthFailureReason.userNotFound,
    );
  });

  group('updateDisplayName', () {
    test('profile first, then Firebase, then reload', () async {
      final result = await repository.updateDisplayName('New');
      expect(result.isSuccess, isTrue);
      expect(log, [
        'ensureProfile',
        'updateProfileName:New',
        'updateDisplayName:New',
        'reload',
      ]);
    });

    test('signed out is notSignedIn', () async {
      auth.user = null;
      expect(
        reasonOf(await repository.updateDisplayName('New')),
        AuthFailureReason.notSignedIn,
      );
    });
  });

  group('deleteAccount', () {
    const fullOrder = [
      'deleteReceipts:uid-1',
      'deleteProfile:uid-1',
      'deleteUser',
      'clearLocal',
    ];

    test(
      'recent sign-in: receipts -> profile -> Auth user -> local state',
      () async {
        expect((await repository.deleteAccount()).isSuccess, isTrue);
        expect(log, fullOrder);
      },
    );

    test(
      'old sign-in: requiresRecentLogin before anything is deleted',
      () async {
        auth.lastSignIn = now.subtract(const Duration(minutes: 10));
        final result = await repository.deleteAccount();
        expect(reasonOf(result), AuthFailureReason.requiresRecentLogin);
        expect(log, isEmpty);
      },
    );

    test('unknown sign-in time also requires a recent login', () async {
      auth.lastSignIn = null;
      expect(
        reasonOf(await repository.deleteAccount()),
        AuthFailureReason.requiresRecentLogin,
      );
    });

    test('password re-authentication runs first', () async {
      auth.lastSignIn = null;
      final result = await repository.deleteAccount(
        reauthentication: const PasswordReauthentication('pw'),
      );
      expect(result.isSuccess, isTrue);
      expect(log, ['reauthPassword:pw', ...fullOrder]);
    });

    test('Google re-authentication picks the account again', () async {
      auth.user = googleUser;
      final result = await repository.deleteAccount(
        reauthentication: const GoogleReauthentication(),
      );
      expect(result.isSuccess, isTrue);
      expect(log.take(2), ['googleAuthenticate', 'reauthGoogle:google-token']);
      expect(log, contains('deleteUser'));
    });

    test('a wrong password deletes nothing', () async {
      auth.errors['reauthPassword:bad'] = const AuthException(
        'invalid-credential',
      );
      final result = await repository.deleteAccount(
        reauthentication: const PasswordReauthentication('bad'),
      );
      expect(reasonOf(result), AuthFailureReason.invalidCredentials);
      expect(log, ['reauthPassword:bad']);
    });

    test('cancelled Google re-auth deletes nothing', () async {
      google.errors['googleAuthenticate'] = const AuthException(
        AuthException.googleSignInCancelled,
      );
      final result = await repository.deleteAccount(
        reauthentication: const GoogleReauthentication(),
      );
      expect(reasonOf(result), AuthFailureReason.googleSignInCancelled);
      expect(log, ['googleAuthenticate']);
    });

    final partial = {
      'deleteReceipts:uid-1': (
        'your account was not deleted',
        ['deleteReceipts:uid-1'],
      ),
      'deleteProfile:uid-1': (
        'Your receipts were deleted, but your profile could not be',
        ['deleteReceipts:uid-1', 'deleteProfile:uid-1'],
      ),
      'deleteUser': (
        'your sign-in account could not be',
        ['deleteReceipts:uid-1', 'deleteProfile:uid-1', 'deleteUser'],
      ),
      'clearLocal': ('Your account was deleted, but some data', fullOrder),
    };
    partial.forEach((step, expected) {
      test('a failure at $step stops there and says what happened', () async {
        final fakes = [auth, eraser, localState];
        for (final fake in fakes) {
          fake.errors[step] = const NetworkException('offline');
        }
        final result = await repository.deleteAccount();
        final failure = result.failureOrNull()! as AuthFailure;
        expect(failure.reason, AuthFailureReason.accountDeletionIncomplete);
        expect(failure.userMessage, contains(expected.$1));
        expect(failure.userMessage, isNot(contains('offline')));
        expect(failure.technicalMessage, contains('offline'));
        expect(log, expected.$2);
      });
    });

    test('signed out is notSignedIn', () async {
      auth.user = null;
      expect(
        reasonOf(await repository.deleteAccount()),
        AuthFailureReason.notSignedIn,
      );
    });
  });
}
