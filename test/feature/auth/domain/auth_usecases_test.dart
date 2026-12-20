import 'package:flutter_test/flutter_test.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/entities/reauthentication.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/delete_account.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/email_password_params.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/ensure_verified_user.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/get_current_user.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/link_google_account.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/observe_auth_state.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/reload_user.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/send_email_verification.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/send_password_reset.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/sign_in_with_email.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/sign_in_with_google.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/sign_out.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/sign_up_with_email.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/update_display_name.dart';
import 'package:smart_receipt/feature/auth/domain/validation/auth_validators.dart';

import '../../../helpers/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  final networkDown = const NetworkFailure();

  setUp(() => repository = FakeAuthRepository(currentUser: verifiedUser));
  tearDown(() => repository.close());

  group('AppUser', () {
    test('Google accounts count as verified', () {
      expect(googleUser.isVerified, isTrue);
      expect(googleUser.hasGoogle, isTrue);
      expect(unverifiedUser.isVerified, isFalse);
      expect(unverifiedUser.hasPassword, isTrue);
    });

    test('initials come from the name, else the email', () {
      expect(verifiedUser.initials, 'AL');
      expect(const AppUser(uid: 'x', displayName: 'cher').initials, 'C');
      expect(const AppUser(uid: 'x', email: 'jo.doe@x.com').initials, 'JD');
      expect(const AppUser(uid: 'x').initials, '?');
    });
  });

  test('value classes compare by value', () {
    // Built at runtime: const instances are identical and skip ==.
    final a = 'a';
    expect(PasswordReauthentication(a), PasswordReauthentication('a'));
    expect(PasswordReauthentication(a), isNot(PasswordReauthentication('b')));
    expect(GoogleReauthentication().props, isEmpty);
    expect(
      EmailPasswordParams(email: a, password: 'b'),
      EmailPasswordParams(email: 'a', password: 'b'),
    );
    expect(
      SignUpParams(displayName: 'n', email: a, password: 'b'),
      SignUpParams(displayName: 'n', email: 'a', password: 'b'),
    );
    final copy = unverifiedUser.copyWith(displayName: 'X', emailVerified: true);
    expect(copy.displayName, 'X');
    expect(copy.isVerified, isTrue);
    expect(unverifiedUser.copyWith(), unverifiedUser);
  });

  group('AuthFailure', () {
    test('every reason has a code and a safe default message', () {
      for (final reason in AuthFailureReason.values) {
        final failure = AuthFailure(reason, technicalMessage: 'raw secret');
        expect(failure.code, 'auth_${reason.name}');
        expect(failure.userMessage, isNotEmpty);
        expect(failure.userMessage, isNot(contains('secret')));
      }
    });

    test('a wrong password and an unknown email read the same', () {
      expect(
        AuthFailure(AuthFailureReason.userNotFound).userMessage,
        AuthFailure(AuthFailureReason.invalidCredentials).userMessage,
      );
    });

    test('custom message and email are kept and compared', () {
      final failure = AuthFailure(
        AuthFailureReason.accountExistsWithDifferentCredential,
        userMessage: 'custom',
        email: 'a@b.co',
      );
      expect(failure.userMessage, 'custom');
      expect(failure.email, 'a@b.co');
      expect(
        failure,
        isNot(
          AuthFailure(
            AuthFailureReason.accountExistsWithDifferentCredential,
            userMessage: 'custom',
          ),
        ),
      );
    });
  });

  test('ObserveAuthState streams the repository auth state', () async {
    final stream = ObserveAuthState(repository)();
    final expectation = expectLater(stream, emitsInOrder([verifiedUser, null]));
    await Future<void>.delayed(Duration.zero);
    repository.emit(null);
    await expectation;
  });

  group('GetCurrentUser', () {
    test('success', () async {
      expect(
        await GetCurrentUser(repository)(const NoParams()),
        const Success<AppUser?>(verifiedUser),
      );
    });
    test('failure', () async {
      repository.failure = networkDown;
      expect(
        await GetCurrentUser(repository)(const NoParams()),
        Err<AppUser?>(networkDown),
      );
    });
  });

  group('EnsureVerifiedUser', () {
    Future<Result<AppUser>> run() =>
        EnsureVerifiedUser(repository)(const NoParams());

    test('verified user passes', () async {
      expect(await run(), const Success(verifiedUser));
    });
    test('Google user passes', () async {
      repository.currentUser = googleUser;
      expect(await run(), const Success(googleUser));
    });
    test('unverified user fails with emailNotVerified', () async {
      repository.currentUser = unverifiedUser;
      expect(
        await run(),
        Err<AppUser>(AuthFailure(AuthFailureReason.emailNotVerified)),
      );
    });
    test('signed out fails with notSignedIn', () async {
      repository.currentUser = null;
      expect(
        await run(),
        Err<AppUser>(AuthFailure(AuthFailureReason.notSignedIn)),
      );
    });
    test('repository failure passes through', () async {
      repository.failure = networkDown;
      expect(await run(), Err<AppUser>(networkDown));
    });
  });

  group('SignUpWithEmail', () {
    const valid = SignUpParams(
      displayName: ' Ann Lee ',
      email: ' ann@example.com ',
      password: 'secret123',
    );

    test('trims and calls the repository', () async {
      final result = await SignUpWithEmail(repository)(valid);
      expect(result, const Success(verifiedUser));
      expect(repository.calls, ['signUp:Ann Lee:ann@example.com']);
    });

    test('invalid input never reaches the repository', () async {
      final cases = {
        const SignUpParams(
          displayName: 'A',
          email: 'a@b.co',
          password: 'secret123',
        ): 'display_name_too_short',
        const SignUpParams(
          displayName: 'Ann',
          email: 'nope',
          password: 'secret123',
        ): 'email_invalid',
        const SignUpParams(
          displayName: 'Ann',
          email: 'a@b.co',
          password: 'short1',
        ): 'password_too_short',
      };
      for (final entry in cases.entries) {
        final result = await SignUpWithEmail(repository)(entry.key);
        expect(result.failureOrNull()?.code, entry.value);
      }
      expect(repository.calls, isEmpty);
    });

    test('repository failure passes through', () async {
      repository.failure = AuthFailure(AuthFailureReason.emailAlreadyInUse);
      final result = await SignUpWithEmail(repository)(valid);
      expect(
        (result.failureOrNull()! as AuthFailure).reason,
        AuthFailureReason.emailAlreadyInUse,
      );
    });
  });

  group('SignInWithEmail', () {
    test('success', () async {
      final result = await SignInWithEmail(repository)(
        const EmailPasswordParams(email: ' ann@example.com', password: 'x'),
      );
      expect(result.isSuccess, isTrue);
      expect(repository.calls, ['signIn:ann@example.com']);
    });
    test('validation', () async {
      final result = await SignInWithEmail(repository)(
        const EmailPasswordParams(email: 'ann@example.com', password: ''),
      );
      expect(result.failureOrNull(), AuthValidators.passwordRequired);
      expect(repository.calls, isEmpty);
    });
    test('failure', () async {
      repository.failure = AuthFailure(AuthFailureReason.invalidCredentials);
      final result = await SignInWithEmail(repository)(
        const EmailPasswordParams(email: 'ann@example.com', password: 'x'),
      );
      expect(result.isSuccess, isFalse);
    });
  });

  group('SignInWithGoogle', () {
    test('success', () async {
      repository.googleResult = const Success(googleUser);
      expect(
        await SignInWithGoogle(repository)(const NoParams()),
        const Success(googleUser),
      );
    });
    test('cancelled passes through as googleSignInCancelled', () async {
      repository.failure = AuthFailure(AuthFailureReason.googleSignInCancelled);
      final result = await SignInWithGoogle(repository)(const NoParams());
      expect(
        (result.failureOrNull()! as AuthFailure).reason,
        AuthFailureReason.googleSignInCancelled,
      );
    });
  });

  group('LinkGoogleAccount', () {
    test('success', () async {
      final result = await LinkGoogleAccount(repository)(
        const EmailPasswordParams(email: 'ann@example.com ', password: 'pw'),
      );
      expect(result.isSuccess, isTrue);
      expect(repository.calls, ['link:ann@example.com']);
    });
    test('needs a password', () async {
      final result = await LinkGoogleAccount(repository)(
        const EmailPasswordParams(email: 'ann@example.com', password: ''),
      );
      expect(result.failureOrNull(), AuthValidators.passwordRequired);
      expect(repository.calls, isEmpty);
    });
    test('failure', () async {
      repository.failure = AuthFailure(AuthFailureReason.invalidCredentials);
      final result = await LinkGoogleAccount(repository)(
        const EmailPasswordParams(email: 'ann@example.com', password: 'pw'),
      );
      expect(result.isSuccess, isFalse);
    });
  });

  group('simple pass-through use cases', () {
    test('SignOut', () async {
      expect((await SignOut(repository)(const NoParams())).isSuccess, isTrue);
      repository.failure = networkDown;
      expect(
        (await SignOut(repository)(const NoParams())).failureOrNull(),
        networkDown,
      );
    });
    test('SendEmailVerification', () async {
      final useCase = SendEmailVerification(repository);
      expect((await useCase(const NoParams())).isSuccess, isTrue);
      repository.failure = networkDown;
      expect((await useCase(const NoParams())).failureOrNull(), networkDown);
    });
    test('ReloadUser', () async {
      repository.reloadResult = const Success(verifiedUser);
      final useCase = ReloadUser(repository);
      expect(await useCase(const NoParams()), const Success(verifiedUser));
      repository.failure = networkDown;
      expect((await useCase(const NoParams())).failureOrNull(), networkDown);
    });
  });

  group('SendPasswordReset', () {
    test('sends to the trimmed email', () async {
      final result = await SendPasswordReset(repository)(' ann@example.com ');
      expect(result.isSuccess, isTrue);
      expect(repository.calls, ['reset:ann@example.com']);
    });
    test('an unknown email still succeeds (no account enumeration)', () async {
      repository.failure = AuthFailure(AuthFailureReason.userNotFound);
      final result = await SendPasswordReset(repository)('who@example.com');
      expect(result.isSuccess, isTrue);
    });
    test('other failures pass through', () async {
      repository.failure = networkDown;
      final result = await SendPasswordReset(repository)('ann@example.com');
      expect(result.failureOrNull(), networkDown);
    });
    test('validation', () async {
      final result = await SendPasswordReset(repository)('nope');
      expect(result.failureOrNull(), AuthValidators.emailInvalid);
      expect(repository.calls, isEmpty);
    });
  });

  group('UpdateDisplayName', () {
    test('trims and saves', () async {
      final result = await UpdateDisplayName(repository)('  New Name ');
      expect(result.isSuccess, isTrue);
      expect(repository.calls, ['updateName:New Name']);
    });
    test('validation', () async {
      final result = await UpdateDisplayName(repository)('x');
      expect(result.failureOrNull(), AuthValidators.displayNameTooShort);
      expect(repository.calls, isEmpty);
    });
    test('failure', () async {
      repository.failure = networkDown;
      final result = await UpdateDisplayName(repository)('New Name');
      expect(result.failureOrNull(), networkDown);
    });
  });

  group('DeleteAccount', () {
    test('without reauthentication', () async {
      expect((await DeleteAccount(repository)(null)).isSuccess, isTrue);
      expect(repository.lastReauthentication, isNull);
    });
    test('passes the reauthentication on', () async {
      await DeleteAccount(repository)(const GoogleReauthentication());
      expect(repository.lastReauthentication, const GoogleReauthentication());
      await DeleteAccount(repository)(const PasswordReauthentication('pw'));
      expect(
        repository.lastReauthentication,
        const PasswordReauthentication('pw'),
      );
    });
    test('an empty password is rejected before the repository', () async {
      final result = await DeleteAccount(repository)(
        const PasswordReauthentication(''),
      );
      expect(result.failureOrNull(), AuthValidators.passwordRequired);
      expect(repository.calls, isEmpty);
    });
    test('failure passes through', () async {
      repository.failure = AuthFailure(AuthFailureReason.requiresRecentLogin);
      final result = await DeleteAccount(repository)(null);
      expect(
        (result.failureOrNull()! as AuthFailure).reason,
        AuthFailureReason.requiresRecentLogin,
      );
    });
  });
}
