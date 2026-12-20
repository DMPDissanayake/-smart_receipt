import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/repositories/auth_repository.dart';

/// Fetches the latest user from the server, e.g. to see a verified email.
class ReloadUser implements UseCase<AppUser, NoParams> {
  final AuthRepository _repository;
  const ReloadUser(this._repository);

  @override
  Future<Result<AppUser>> call(NoParams params) => _repository.reloadUser();
}
