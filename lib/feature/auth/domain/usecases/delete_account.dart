import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/entities/reauthentication.dart';
import 'package:smart_receipt/feature/auth/domain/repositories/auth_repository.dart';
import 'package:smart_receipt/feature/auth/domain/validation/auth_validators.dart';

/// Deletes the account and all of its data. Pass a [Reauthentication] after
/// a `requiresRecentLogin` failure.
class DeleteAccount implements UseCase<void, Reauthentication?> {
  final AuthRepository _repository;
  const DeleteAccount(this._repository);

  @override
  Future<Result<void>> call(Reauthentication? reauthentication) async {
    if (reauthentication case PasswordReauthentication(:final password)) {
      final invalid = AuthValidators.existingPassword(password);
      if (invalid != null) return Err(invalid);
    }
    return _repository.deleteAccount(reauthentication: reauthentication);
  }
}
