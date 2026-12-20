import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/repositories/auth_repository.dart';

/// Succeeds with the user only when someone is signed in and verified.
/// Guards actions that cost money or send data off the device, such as AI
/// requests.
class EnsureVerifiedUser implements UseCase<AppUser, NoParams> {
  final AuthRepository _repository;
  const EnsureVerifiedUser(this._repository);

  @override
  Future<Result<AppUser>> call(NoParams params) async {
    final result = await _repository.getCurrentUser();
    return switch (result) {
      Success(value: final user?) when user.isVerified => Success(user),
      Success(value: _?) => Err(
        AuthFailure(AuthFailureReason.emailNotVerified),
      ),
      Success() => Err(AuthFailure(AuthFailureReason.notSignedIn)),
      Err(:final failure) => Err(failure),
    };
  }
}
