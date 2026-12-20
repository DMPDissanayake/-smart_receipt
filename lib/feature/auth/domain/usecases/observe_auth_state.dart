import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/repositories/auth_repository.dart';

/// The signed-in user over time; null while signed out. Never errors.
class ObserveAuthState {
  final AuthRepository _repository;
  const ObserveAuthState(this._repository);

  Stream<AppUser?> call() => _repository.authStateChanges();
}
