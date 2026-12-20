import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_receipt/core/error/failures.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/entities/reauthentication.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/delete_account.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/update_display_name.dart';

enum AccountStatus { idle, savingName, nameSaved, deleting, deleted, failure }

/// How the user must confirm it is them before deleting the account.
enum ReauthMethod { password, google }

class AccountState extends Equatable {
  final AccountStatus status;
  final Failure? failure;
  final AppUser? updatedUser;

  /// Set when deletion needs a recent sign-in: the view asks for it.
  final ReauthMethod? reauthNeeded;

  const AccountState({
    this.status = AccountStatus.idle,
    this.failure,
    this.updatedUser,
    this.reauthNeeded,
  });

  bool get isBusy =>
      status == AccountStatus.savingName || status == AccountStatus.deleting;

  @override
  List<Object?> get props => [status, failure, updatedUser, reauthNeeded];
}

class AccountCubit extends Cubit<AccountState> {
  final UpdateDisplayName _updateDisplayName;
  final DeleteAccount _deleteAccount;

  AccountCubit({
    required UpdateDisplayName updateDisplayName,
    required DeleteAccount deleteAccount,
  }) : _updateDisplayName = updateDisplayName,
       _deleteAccount = deleteAccount,
       super(const AccountState());

  Future<void> updateName(String name) async {
    if (state.isBusy) return;
    emit(const AccountState(status: AccountStatus.savingName));
    final result = await _updateDisplayName(name);
    emit(
      result.fold(
        onSuccess: (user) =>
            AccountState(status: AccountStatus.nameSaved, updatedUser: user),
        onFailure: (failure) =>
            AccountState(status: AccountStatus.failure, failure: failure),
      ),
    );
  }

  /// Deletes the account. Without [reauthentication], an old sign-in comes
  /// back as [AccountState.reauthNeeded] for [user]'s provider.
  Future<void> deleteAccount(
    AppUser user, {
    Reauthentication? reauthentication,
  }) async {
    if (state.isBusy) return;
    emit(const AccountState(status: AccountStatus.deleting));
    final result = await _deleteAccount(reauthentication);
    emit(switch (result.failureOrNull()) {
      null => const AccountState(status: AccountStatus.deleted),
      AuthFailure(reason: AuthFailureReason.requiresRecentLogin) =>
        AccountState(
          reauthNeeded: user.hasPassword
              ? ReauthMethod.password
              : ReauthMethod.google,
        ),
      AuthFailure(reason: AuthFailureReason.googleSignInCancelled) =>
        const AccountState(),
      final failure => AccountState(
        status: AccountStatus.failure,
        failure: failure,
      ),
    });
  }

  void cancelReauth() => emit(const AccountState());
}
