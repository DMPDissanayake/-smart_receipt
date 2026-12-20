import 'package:smart_receipt/core/error/exceptions.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/error/repository_guard.dart';
import 'package:smart_receipt/core/logging/app_logger.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/auth/data/datasources/account_data_eraser.dart';
import 'package:smart_receipt/feature/auth/data/datasources/auth_remote_data_source.dart';
import 'package:smart_receipt/feature/auth/data/datasources/google_sign_in_client.dart';
import 'package:smart_receipt/feature/auth/data/datasources/local_user_state.dart';
import 'package:smart_receipt/feature/auth/data/datasources/user_profile_remote_data_source.dart';
import 'package:smart_receipt/feature/auth/data/mappers/user_profile_mapper.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/entities/reauthentication.dart';
import 'package:smart_receipt/feature/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl with RepositoryGuard implements AuthRepository {
  /// How recent a sign-in must be before deleting the account without asking
  /// the user to confirm it is them. Firebase's own limit is about 5 minutes.
  static const Duration recentLoginWindow = Duration(minutes: 5);

  final AuthRemoteDataSource _auth;
  final GoogleSignInClient _google;
  final UserProfileRemoteDataSource _profiles;
  final AccountDataEraser _eraser;
  final LocalUserState _localState;
  final double _defaultBudget;
  final DateTime Function() _clock;
  @override
  final AppLogger logger;

  AuthRepositoryImpl({
    required AuthRemoteDataSource auth,
    required GoogleSignInClient google,
    required UserProfileRemoteDataSource profiles,
    required AccountDataEraser eraser,
    required LocalUserState localState,
    required double defaultBudget,
    DateTime Function()? clock,
    this.logger = const AppLogger(),
  }) : _auth = auth,
       _google = google,
       _profiles = profiles,
       _eraser = eraser,
       _localState = localState,
       _defaultBudget = defaultBudget,
       _clock = clock ?? DateTime.now;

  @override
  Stream<AppUser?> authStateChanges() => _auth.userChanges().handleError(
    (Object error, StackTrace stackTrace) => logger.warning(
      'Auth state stream error: $error',
      stackTrace: stackTrace,
    ),
  );

  @override
  Future<Result<AppUser?>> getCurrentUser() =>
      guard(() async => _auth.currentUser);

  @override
  Future<Result<AppUser>> signUpWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) => guard(() async {
    final user = await _auth.createUser(email: email, password: password);
    // The account exists from here on, so the remaining steps never undo the
    // sign-up: the verify screen can resend the email, the name can be set
    // in Account, and the profile is created again on the first verified
    // visit (see SettingsRepositoryImpl).
    await _bestEffort(
      'set display name',
      () => _auth.updateDisplayName(displayName),
    );
    await _bestEffort('send verification email', _auth.sendEmailVerification);
    await _bestEffort(
      'create profile',
      () => _profiles.create(
        user.uid,
        UserProfile(
          displayName: displayName,
          email: email,
          budget: _defaultBudget,
        ),
      ),
    );
    return user.copyWith(displayName: displayName);
  });

  @override
  Future<Result<AppUser>> signInWithEmail({
    required String email,
    required String password,
  }) => guard(() => _auth.signInWithEmail(email: email, password: password));

  @override
  Future<Result<AppUser>> signInWithGoogle() => guard(() async {
    final idToken = await _google.authenticate();
    final user = await _auth.signInWithGoogle(idToken);
    await _bestEffort('create profile', () => _ensureProfile(user));
    return user;
  });

  @override
  Future<Result<AppUser>> linkPendingGoogleCredential({
    required String email,
    required String password,
  }) => guard(() async {
    if (!_auth.hasPendingGoogleCredential) {
      throw const AuthException(AuthException.noPendingCredential);
    }
    await _auth.signInWithEmail(email: email, password: password);
    return _auth.linkPendingGoogleCredential();
  });

  @override
  Future<Result<void>> signOut() => guard(() async {
    if (_auth.currentUser?.hasGoogle ?? false) {
      await _bestEffort('Google sign-out', _google.signOut);
    }
    await _auth.signOut();
  });

  @override
  Future<Result<void>> sendEmailVerification() =>
      guard(_auth.sendEmailVerification);

  @override
  Future<Result<AppUser>> reloadUser() => guard(_auth.reload);

  @override
  Future<Result<void>> sendPasswordReset(String email) =>
      guard(() => _auth.sendPasswordReset(email));

  @override
  Future<Result<AppUser>> updateDisplayName(String displayName) =>
      guard(() async {
        final user = _requireUser();
        await _ensureProfile(user);
        await _profiles.updateDisplayName(user.uid, displayName);
        await _auth.updateDisplayName(displayName);
        return _auth.reload();
      });

  @override
  Future<Result<void>> deleteAccount({Reauthentication? reauthentication}) =>
      guard(() async {
        final user = _requireUser();
        switch (reauthentication) {
          case null:
            // Check before deleting anything, so Firebase can never refuse
            // the last step after the data is already gone.
            if (!_signedInRecently()) {
              throw const AuthException('requires-recent-login');
            }
          case PasswordReauthentication(:final password):
            await _auth.reauthenticateWithPassword(password);
          case GoogleReauthentication():
            await _auth.reauthenticateWithGoogle(await _google.authenticate());
        }
        await _deletionStep(
          'delete receipts',
          () => _eraser.deleteAllReceipts(user.uid),
          "We couldn't delete all of your receipts, so your account was not "
              'deleted. Please check your connection and try again.',
        );
        await _deletionStep(
          'delete profile',
          () => _eraser.deleteProfile(user.uid),
          'Your receipts were deleted, but your profile could not be. Your '
              'account was not deleted. Please try again.',
        );
        await _deletionStep(
          'delete sign-in account',
          _auth.deleteUser,
          'Your receipts and profile were deleted, but your sign-in account '
              'could not be. Please sign in again and retry.',
        );
        await _deletionStep(
          'clear local data',
          () => _localState.clear(uid: user.uid),
          'Your account was deleted, but some data on this device could not '
              'be cleared. Please restart the app.',
        );
      });

  AppUser _requireUser() =>
      _auth.currentUser ??
      (throw const AuthException(AuthException.notSignedIn));

  bool _signedInRecently() {
    final last = _auth.lastSignInTime;
    return last != null && _clock().difference(last) < recentLoginWindow;
  }

  Future<void> _ensureProfile(AppUser user) => _profiles.ensure(
    user.uid,
    UserProfile(
      displayName: user.displayName ?? '',
      email: user.email ?? '',
      photoUrl: user.photoUrl,
      budget: _defaultBudget,
    ),
  );

  /// Runs a step whose failure must not fail the whole action; logs it.
  Future<void> _bestEffort(String step, Future<void> Function() body) async {
    try {
      await body();
    } on Object catch (error, stackTrace) {
      logger.warning('$step failed: $error', stackTrace: stackTrace);
    }
  }

  /// Runs one account-deletion step. A failure stops the deletion and says
  /// exactly what was and was not deleted.
  Future<void> _deletionStep(
    String step,
    Future<void> Function() body,
    String userMessage,
  ) async {
    try {
      await body();
    } on Object catch (error) {
      throw AuthFailure(
        AuthFailureReason.accountDeletionIncomplete,
        userMessage: userMessage,
        technicalMessage: '$step failed: $error',
      );
    }
  }
}
