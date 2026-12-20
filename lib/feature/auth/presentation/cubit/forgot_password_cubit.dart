import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/send_password_reset.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/form_status.dart';

class ForgotPasswordState extends Equatable {
  final FormStatus status;
  final Failure? failure;

  const ForgotPasswordState({this.status = FormStatus.idle, this.failure});

  bool get isBusy => status == FormStatus.submitting;

  /// The confirmation never says whether the email has an account.
  bool get sent => status == FormStatus.success;

  @override
  List<Object?> get props => [status, failure];
}

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  final SendPasswordReset _sendPasswordReset;

  ForgotPasswordCubit(this._sendPasswordReset)
    : super(const ForgotPasswordState());

  Future<void> submit(String email) async {
    if (state.isBusy) return;
    emit(const ForgotPasswordState(status: FormStatus.submitting));
    final result = await _sendPasswordReset(email);
    emit(
      result.fold(
        onSuccess: (_) => const ForgotPasswordState(status: FormStatus.success),
        onFailure: (failure) =>
            ForgotPasswordState(status: FormStatus.failure, failure: failure),
      ),
    );
  }
}
