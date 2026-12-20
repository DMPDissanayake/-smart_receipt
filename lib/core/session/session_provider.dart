import 'package:smart_receipt/core/error/exceptions.dart';

/// Who is signed in, for data sources and repositories that scope their data
/// by user. Implemented by the auth feature; registered in core/di.
class SessionUser {
  final String uid;
  final String? displayName;
  final String? email;

  const SessionUser({required this.uid, this.displayName, this.email});
}

abstract interface class SessionProvider {
  /// The signed-in user, or null when signed out.
  SessionUser? get currentUser;
}

extension RequireSession on SessionProvider {
  /// The signed-in user; throws [AuthException] when there is none.
  SessionUser get requireUser =>
      currentUser ?? (throw const AuthException(AuthException.notSignedIn));
}
