import 'package:equatable/equatable.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  /// The signed-in user, if any.
  AppUser? get user => null;

  @override
  List<Object?> get props => [user];
}

/// Waiting for the first auth state (shown as a loading screen).
final class AuthUnknown extends AuthState {
  const AuthUnknown();
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Signed in with email and password, email not verified yet: the app is
/// blocked until it is.
final class AuthUnverified extends AuthState {
  @override
  final AppUser user;
  const AuthUnverified(this.user);
}

final class AuthAuthenticated extends AuthState {
  @override
  final AppUser user;
  const AuthAuthenticated(this.user);
}

/// An auth action (such as signing out) failed. [user] is who is still
/// signed in, so the gate keeps showing the right screen.
final class AuthError extends AuthState {
  final Failure failure;
  @override
  final AppUser? user;
  const AuthError(this.failure, {this.user});

  @override
  List<Object?> get props => [failure, user];
}
