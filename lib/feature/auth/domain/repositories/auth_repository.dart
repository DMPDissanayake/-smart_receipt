import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/entities/reauthentication.dart';

/// Sign-in, sign-up and account management. Every method returns a [Result]
/// and never throws; [authStateChanges] never emits an error.
abstract interface class AuthRepository {
  /// The signed-in user, or null when signed out. Emits the current value
  /// first, then every sign-in, sign-out and profile change.
  Stream<AppUser?> authStateChanges();

  /// The signed-in user now, or a null value when signed out.
  Future<Result<AppUser?>> getCurrentUser();

  /// Creates the account, sets the display name, sends the verification
  /// email and creates the profile document.
  Future<Result<AppUser>> signUpWithEmail({
    required String displayName,
    required String email,
    required String password,
  });

  Future<Result<AppUser>> signInWithEmail({
    required String email,
    required String password,
  });

  /// Fails with `accountExistsWithDifferentCredential` (carrying the email)
  /// when the email already has a password account; finish with
  /// [linkPendingGoogleCredential].
  Future<Result<AppUser>> signInWithGoogle();

  /// Signs in with the password and links the Google credential kept from
  /// the failed [signInWithGoogle].
  Future<Result<AppUser>> linkPendingGoogleCredential({
    required String email,
    required String password,
  });

  Future<Result<void>> signOut();
  Future<Result<void>> sendEmailVerification();

  /// Refreshes the user from the server, e.g. after the email is verified.
  Future<Result<AppUser>> reloadUser();
  Future<Result<void>> sendPasswordReset(String email);
  Future<Result<AppUser>> updateDisplayName(String displayName);

  /// Deletes the user's receipts, profile and sign-in account, then local
  /// user state, in that order.
  ///
  /// Without [reauthentication], fails with `requiresRecentLogin` before
  /// deleting anything when the last sign-in is not recent.
  Future<Result<void>> deleteAccount({Reauthentication? reauthentication});
}
