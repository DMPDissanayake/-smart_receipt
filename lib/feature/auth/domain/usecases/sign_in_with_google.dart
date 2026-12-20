import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/repositories/auth_repository.dart';

/// Signs in with Google. A closed account picker fails with
/// `googleSignInCancelled`, which callers treat as a no-op.
class SignInWithGoogle implements UseCase<AppUser, NoParams> {
  final AuthRepository _repository;
  const SignInWithGoogle(this._repository);

  @override
  Future<Result<AppUser>> call(NoParams params) =>
      _repository.signInWithGoogle();
}
