import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/repositories/auth_repository.dart';
import 'package:smart_receipt/feature/auth/domain/validation/auth_validators.dart';

/// Sends a password reset email.
///
/// An unknown email also succeeds, so the screen never reveals whether an
/// email is registered.
class SendPasswordReset implements UseCase<void, String> {
  final AuthRepository _repository;
  const SendPasswordReset(this._repository);

  @override
  Future<Result<void>> call(String email) async {
    final invalid = AuthValidators.email(email);
    if (invalid != null) return Err(invalid);
    final result = await _repository.sendPasswordReset(email.trim());
    return switch (result) {
      Err(failure: AuthFailure(reason: AuthFailureReason.userNotFound)) =>
        const Success(null),
      _ => result,
    };
  }
}
