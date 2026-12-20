import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/reload_user.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/send_email_verification.dart';

/// Counts down from `seconds` to 0, one value per second. Swappable so
/// tests control time.
typedef CooldownTicker = Stream<int> Function(int seconds);

Stream<int> secondsTicker(int seconds) => Stream.periodic(
  const Duration(seconds: 1),
  (tick) => seconds - tick - 1,
).take(seconds);

enum VerifyEmailStatus {
  idle,
  sending,
  sent,
  checking,
  notVerifiedYet,
  failure,
}

class VerifyEmailState extends Equatable {
  final VerifyEmailStatus status;
  final int cooldown;
  final Failure? failure;

  /// Set once the reloaded user is verified.
  final AppUser? verifiedUser;

  const VerifyEmailState({
    this.status = VerifyEmailStatus.idle,
    this.cooldown = 0,
    this.failure,
    this.verifiedUser,
  });

  bool get canResend => cooldown == 0 && status != VerifyEmailStatus.sending;
  bool get isChecking => status == VerifyEmailStatus.checking;

  VerifyEmailState copyWith({
    VerifyEmailStatus? status,
    int? cooldown,
    Failure? failure,
    AppUser? verifiedUser,
  }) => VerifyEmailState(
    status: status ?? this.status,
    cooldown: cooldown ?? this.cooldown,
    failure: failure,
    verifiedUser: verifiedUser ?? this.verifiedUser,
  );

  @override
  List<Object?> get props => [status, cooldown, failure, verifiedUser];
}

/// The verify-email screen: resend with a cooldown, and "I have verified".
class VerifyEmailCubit extends Cubit<VerifyEmailState> {
  static const int cooldownSeconds = 60;

  final SendEmailVerification _sendEmailVerification;
  final ReloadUser _reloadUser;
  final CooldownTicker _ticker;
  StreamSubscription<int>? _countdown;

  VerifyEmailCubit({
    required SendEmailVerification sendEmailVerification,
    required ReloadUser reloadUser,
    CooldownTicker ticker = secondsTicker,
  }) : _sendEmailVerification = sendEmailVerification,
       _reloadUser = reloadUser,
       _ticker = ticker,
       super(const VerifyEmailState());

  Future<void> resend() async {
    if (!state.canResend) return;
    emit(state.copyWith(status: VerifyEmailStatus.sending));
    final result = await _sendEmailVerification(const NoParams());
    if (result.failureOrNull() case final failure?) {
      emit(state.copyWith(status: VerifyEmailStatus.failure, failure: failure));
      return;
    }
    emit(
      state.copyWith(status: VerifyEmailStatus.sent, cooldown: cooldownSeconds),
    );
    await _countdown?.cancel();
    _countdown = _ticker(cooldownSeconds).listen(
      (left) => emit(state.copyWith(cooldown: left, failure: state.failure)),
    );
  }

  Future<void> checkVerified() async {
    if (state.isChecking) return;
    emit(state.copyWith(status: VerifyEmailStatus.checking));
    final result = await _reloadUser(const NoParams());
    emit(
      result.fold(
        onSuccess: (user) => user.isVerified
            ? state.copyWith(status: VerifyEmailStatus.idle, verifiedUser: user)
            : state.copyWith(status: VerifyEmailStatus.notVerifiedYet),
        onFailure: (failure) =>
            state.copyWith(status: VerifyEmailStatus.failure, failure: failure),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _countdown?.cancel();
    return super.close();
  }
}
