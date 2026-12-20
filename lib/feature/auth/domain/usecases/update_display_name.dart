import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/repositories/auth_repository.dart';
import 'package:smart_receipt/feature/auth/domain/validation/auth_validators.dart';

/// Changes the display name (2 to 50 characters).
class UpdateDisplayName implements UseCase<AppUser, String> {
  final AuthRepository _repository;
  const UpdateDisplayName(this._repository);

  @override
  Future<Result<AppUser>> call(String displayName) async {
    final invalid = AuthValidators.displayName(displayName);
    if (invalid != null) return Err(invalid);
    return _repository.updateDisplayName(displayName.trim());
  }
}
