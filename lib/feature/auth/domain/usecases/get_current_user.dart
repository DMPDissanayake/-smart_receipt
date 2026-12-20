import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/repositories/auth_repository.dart';

/// The signed-in user now, or a null value when signed out.
class GetCurrentUser implements UseCase<AppUser?, NoParams> {
  final AuthRepository _repository;
  const GetCurrentUser(this._repository);

  @override
  Future<Result<AppUser?>> call(NoParams params) =>
      _repository.getCurrentUser();
}
