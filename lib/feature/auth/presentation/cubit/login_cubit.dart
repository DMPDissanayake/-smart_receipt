import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/result/result.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/email_password_params.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/link_google_account.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/sign_in_with_email.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/sign_in_with_google.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/form_status.dart';

class LoginState extends Equatable {
  final FormStatus status;
  final Failure? failure;

  /// Which button is busy, so only it shows a spinner.
  final bool googleBusy;

  /// Set when Google found an existing password account for this email:
  /// the view asks for the password to link the two.
  final String? linkEmail;

  const LoginState({
    this.status = FormStatus.idle,
    this.failure,
    this.googleBusy = false,
    this.linkEmail,
  });

  bool get isBusy => status == FormStatus.submitting;

  @override
  List<Object?> get props => [status, failure, googleBusy, linkEmail];
}

/// The login screen: email and password, Google, and linking Google to an
/// existing password account. Success needs no navigation: the auth gate
/// reacts to the new auth state.
class LoginCubit extends Cubit<LoginState> {
  final SignInWithEmail _signInWithEmail;
  final SignInWithGoogle _signInWithGoogle;
  final LinkGoogleAccount _linkGoogleAccount;

  LoginCubit({
    required SignInWithEmail signInWithEmail,
    required SignInWithGoogle signInWithGoogle,
    required LinkGoogleAccount linkGoogleAccount,
  }) : _signInWithEmail = signInWithEmail,
       _signInWithGoogle = signInWithGoogle,
       _linkGoogleAccount = linkGoogleAccount,
       super(const LoginState());

  Future<void> signIn({required String email, required String password}) =>
      _run(
        () => _signInWithEmail(
          EmailPasswordParams(email: email, password: password),
        ),
      );

  Future<void> signInWithGoogle() async {
    if (state.isBusy) return;
    emit(const LoginState(status: FormStatus.submitting, googleBusy: true));
    final result = await _signInWithGoogle(const NoParams());
    switch (result.failureOrNull()) {
      case null:
        emit(const LoginState(status: FormStatus.success));
      case AuthFailure(reason: AuthFailureReason.googleSignInCancelled):
        emit(const LoginState());
      case AuthFailure(
            reason: AuthFailureReason.accountExistsWithDifferentCredential,
            :final email,
          )
          when email != null:
        emit(LoginState(linkEmail: email));
      case final failure:
        emit(LoginState(status: FormStatus.failure, failure: failure));
    }
  }

  /// Signs in to [LoginState.linkEmail]'s account and links Google to it.
  Future<void> linkGoogle(String password) {
    final email = state.linkEmail;
    if (email == null) return Future.value();
    return _run(
      () => _linkGoogleAccount(
        EmailPasswordParams(email: email, password: password),
      ),
      keepLinkEmail: true,
    );
  }

  void cancelLink() => emit(const LoginState());

  Future<void> _run(
    Future<Result<AppUser>> Function() action, {
    bool keepLinkEmail = false,
  }) async {
    if (state.isBusy) return;
    final linkEmail = keepLinkEmail ? state.linkEmail : null;
    emit(LoginState(status: FormStatus.submitting, linkEmail: linkEmail));
    final result = await action();
    emit(
      result.fold(
        onSuccess: (_) => const LoginState(status: FormStatus.success),
        onFailure: (failure) => LoginState(
          status: FormStatus.failure,
          failure: failure,
          linkEmail: linkEmail,
        ),
      ),
    );
  }
}
