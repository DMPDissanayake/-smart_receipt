import 'package:google_sign_in/google_sign_in.dart';
import 'package:smart_receipt/core/error/exceptions.dart';

/// The Google account picker, behind an interface so tests can fake it.
abstract interface class GoogleSignInClient {
  /// Shows the account picker and returns the Google ID token.
  ///
  /// Throws [AuthException] with [AuthException.googleSignInCancelled] when
  /// the user closes the picker, or [AuthException.googleSignInFailed].
  Future<String> authenticate();

  /// Forgets the chosen account, so the next sign-in shows the picker.
  Future<void> signOut();

  /// Signs out and revokes the app's access (used when deleting an account).
  Future<void> disconnect();
}

/// The [AuthException] code for a google_sign_in error code.
///
/// Only an explicit cancel is silent. Android's Credential Manager also
/// reports some configuration errors as `canceled`; docs/FIREBASE_SETUP.md
/// explains how to check the SHA fingerprints when that happens.
String googleSignInErrorCode(GoogleSignInExceptionCode code) => switch (code) {
  GoogleSignInExceptionCode.canceled => AuthException.googleSignInCancelled,
  _ => AuthException.googleSignInFailed,
};

/// [GoogleSignInClient] over the google_sign_in 7.x plugin.
///
/// No client ids are passed in code: Android reads the web client id from
/// google-services.json and iOS reads `GIDClientID` from Info.plist.
class GoogleSignInPluginClient implements GoogleSignInClient {
  final GoogleSignIn _signIn;
  Future<void>? _initialized;

  GoogleSignInPluginClient([GoogleSignIn? signIn])
    : _signIn = signIn ?? GoogleSignIn.instance;

  Future<void> _ensureInitialized() => _initialized ??= _signIn.initialize();

  @override
  Future<String> authenticate() async {
    try {
      await _ensureInitialized();
      final account = await _signIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthException(
          AuthException.googleSignInFailed,
          message: 'Google returned no ID token',
        );
      }
      return idToken;
    } on GoogleSignInException catch (error) {
      throw AuthException(
        googleSignInErrorCode(error.code),
        message: 'Google sign-in: ${error.code.name}',
        cause: error,
      );
    }
  }

  @override
  Future<void> signOut() async {
    await _ensureInitialized();
    await _signIn.signOut();
  }

  @override
  Future<void> disconnect() async {
    await _ensureInitialized();
    await _signIn.disconnect();
  }
}
