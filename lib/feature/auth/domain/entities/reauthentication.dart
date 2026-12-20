import 'package:equatable/equatable.dart';

/// How the user confirms their identity before a sensitive action, such as
/// deleting the account.
sealed class Reauthentication extends Equatable {
  const Reauthentication();

  @override
  List<Object?> get props => [];
}

/// Email and password users type their password again.
final class PasswordReauthentication extends Reauthentication {
  final String password;
  const PasswordReauthentication(this.password);

  @override
  List<Object?> get props => [password];
}

/// Google users pick their Google account again.
final class GoogleReauthentication extends Reauthentication {
  const GoogleReauthentication();
}
