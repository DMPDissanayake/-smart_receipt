import 'package:equatable/equatable.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/repositories/auth_repository.dart';
import 'package:smart_receipt/feature/auth/domain/validation/auth_validators.dart';

class SignUpParams extends Equatable {
  final String displayName;
  final String email;
  final String password;

  const SignUpParams({
    required this.displayName,
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [displayName, email, password];
}

/// Creates an email and password account after checking the input.
class SignUpWithEmail implements UseCase<AppUser, SignUpParams> {
  final AuthRepository _repository;
  const SignUpWithEmail(this._repository);

  @override
  Future<Result<AppUser>> call(SignUpParams params) async {
    final invalid =
        AuthValidators.displayName(params.displayName) ??
        AuthValidators.email(params.email) ??
        AuthValidators.newPassword(params.password);
    if (invalid != null) return Err(invalid);
    return _repository.signUpWithEmail(
      displayName: params.displayName.trim(),
      email: params.email.trim(),
      password: params.password,
    );
  }
}
