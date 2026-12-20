import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/repositories/auth_repository.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/email_password_params.dart';
import 'package:smart_receipt/feature/auth/domain/validation/auth_validators.dart';

/// Finishes a Google sign-in for an email that already has a password
/// account: signs in with the password, then links Google to the account.
class LinkGoogleAccount implements UseCase<AppUser, EmailPasswordParams> {
  final AuthRepository _repository;
  const LinkGoogleAccount(this._repository);

  @override
  Future<Result<AppUser>> call(EmailPasswordParams params) async {
    final invalid = AuthValidators.existingPassword(params.password);
    if (invalid != null) return Err(invalid);
    return _repository.linkPendingGoogleCredential(
      email: params.email.trim(),
      password: params.password,
    );
  }
}
