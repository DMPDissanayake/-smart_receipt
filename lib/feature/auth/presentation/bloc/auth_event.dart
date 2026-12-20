import 'package:equatable/equatable.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Start listening to the auth state. Add once, when the app starts.
final class AuthSubscriptionRequested extends AuthEvent {
  const AuthSubscriptionRequested();
}

/// A newer user than the stream has delivered, e.g. after "I have verified"
/// reloaded the user.
final class AuthUserRefreshed extends AuthEvent {
  final AppUser user;
  const AuthUserRefreshed(this.user);

  @override
  List<Object?> get props => [user];
}

final class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}
