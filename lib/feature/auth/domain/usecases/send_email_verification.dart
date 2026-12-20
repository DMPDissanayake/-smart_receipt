import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/repositories/auth_repository.dart';

/// Sends the verification email again.
class SendEmailVerification implements UseCase<void, NoParams> {
  final AuthRepository _repository;
  const SendEmailVerification(this._repository);

  @override
  Future<Result<void>> call(NoParams params) =>
      _repository.sendEmailVerification();
}
