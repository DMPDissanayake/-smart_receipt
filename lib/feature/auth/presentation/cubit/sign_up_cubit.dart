import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/sign_up_with_email.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/form_status.dart';

class SignUpState extends Equatable {
  final FormStatus status;
  final Failure? failure;

  const SignUpState({this.status = FormStatus.idle, this.failure});

  bool get isBusy => status == FormStatus.submitting;

  @override
  List<Object?> get props => [status, failure];
}

class SignUpCubit extends Cubit<SignUpState> {
  final SignUpWithEmail _signUp;

  SignUpCubit(this._signUp) : super(const SignUpState());

  Future<void> submit({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    if (state.isBusy) return;
    if (password != confirmPassword && password.isNotEmpty) {
      emit(
        const SignUpState(
          status: FormStatus.failure,
          failure: passwordsDoNotMatch,
        ),
      );
      return;
    }
    emit(const SignUpState(status: FormStatus.submitting));
    final result = await _signUp(
      SignUpParams(displayName: displayName, email: email, password: password),
    );
    emit(
      result.fold(
        onSuccess: (_) => const SignUpState(status: FormStatus.success),
        onFailure: (failure) =>
            SignUpState(status: FormStatus.failure, failure: failure),
      ),
    );
  }
}
