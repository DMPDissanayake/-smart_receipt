import 'package:smart_receipt/core/session/session_provider.dart';
import 'package:smart_receipt/feature/auth/data/datasources/auth_remote_data_source.dart';

/// [SessionProvider] backed by Firebase Auth's current user.
class AuthSessionProvider implements SessionProvider {
  final AuthRemoteDataSource _auth;
  const AuthSessionProvider(this._auth);

  @override
  SessionUser? get currentUser {
    final user = _auth.currentUser;
    return user == null
        ? null
        : SessionUser(
            uid: user.uid,
            displayName: user.displayName,
            email: user.email,
          );
  }
}
