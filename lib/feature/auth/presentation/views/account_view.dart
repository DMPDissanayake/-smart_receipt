import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/entities/reauthentication.dart';
import 'package:smart_receipt/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_receipt/feature/auth/presentation/bloc/auth_event.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/account_cubit.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/form_status.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/password_prompt_dialog.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/user_avatar.dart';
import 'package:smart_receipt/shared/error/error_snackbar.dart';
import 'package:smart_receipt/shared/widgets/app_button_outline.dart';
import 'package:smart_receipt/shared/widgets/app_text_field.dart';
import 'package:smart_receipt/shared/widgets/busy_app_button.dart';
import 'package:smart_receipt/shared/widgets/confirmation_dialog.dart';
import 'package:smart_receipt/shared/widgets/receipt_app_bar.dart';
import 'package:smart_receipt/utils/app_dimensions.dart';

/// Profile, sign out and account deletion.
class AccountView extends StatelessWidget {
  const AccountView({super.key});

  static const String deleteTitle = 'Delete account?';
  static const String deleteMessage =
      'This permanently deletes your account and all of your receipts on '
      "every device. This can't be undone.";

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<AccountCubit>(),
    child: const _AccountBody(),
  );
}

class _AccountBody extends StatefulWidget {
  const _AccountBody();

  @override
  State<_AccountBody> createState() => _AccountBodyState();
}

class _AccountBodyState extends State<_AccountBody> {
  late final TextEditingController _name;

  AppUser? get _user => context.read<AuthBloc>().state.user;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: _user?.displayName ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _confirmDelete() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => ConfirmationDialog(
        title: AccountView.deleteTitle,
        content: AccountView.deleteMessage,
        confirmText: 'Delete',
        onCancel: () => Navigator.of(dialogContext).pop(),
        onConfirm: () {
          Navigator.of(dialogContext).pop();
          final user = _user;
          if (user != null) context.read<AccountCubit>().deleteAccount(user);
        },
      ),
    );
  }

  Future<void> _reauthenticate(ReauthMethod method, AppUser user) async {
    final cubit = context.read<AccountCubit>();
    switch (method) {
      case ReauthMethod.password:
        final password = await showPasswordPrompt(
          context,
          title: 'Confirm it is you',
          message: 'Enter your password to delete your account.',
          confirmText: 'Delete',
        );
        if (password == null) return cubit.cancelReauth();
        await cubit.deleteAccount(
          user,
          reauthentication: PasswordReauthentication(password),
        );
      case ReauthMethod.google:
        if (!mounted) return;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => ConfirmationDialog(
            title: 'Confirm it is you',
            content: 'Choose your Google account again to delete your account.',
            confirmText: 'Continue',
            onCancel: () => Navigator.of(dialogContext).pop(false),
            onConfirm: () => Navigator.of(dialogContext).pop(true),
          ),
        );
        if (confirmed != true) return cubit.cancelReauth();
        await cubit.deleteAccount(
          user,
          reauthentication: const GoogleReauthentication(),
        );
    }
  }

  void _onState(BuildContext context, AccountState state) {
    final messenger = ScaffoldMessenger.of(context);
    final user = _user;
    if (state.reauthNeeded case final method? when user != null) {
      _reauthenticate(method, user);
    }
    switch (state.status) {
      case AccountStatus.nameSaved:
        if (state.updatedUser case final updated?) {
          context.read<AuthBloc>().add(AuthUserRefreshed(updated));
        }
        messenger.showSnackBar(const SnackBar(content: Text('Name updated.')));
      case AccountStatus.failure when isFormLevel(state.failure):
        showFailureSnackBar(messenger, state.failure!);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.initColors();
    final user = context.select<AuthBloc, AppUser?>((bloc) => bloc.state.user);
    return Scaffold(
      appBar: const RcepitAppBar(title: 'Account'),
      backgroundColor: colors.nonChangeWhite,
      body: SafeArea(
        child: BlocConsumer<AccountCubit, AccountState>(
          listenWhen: (previous, current) => previous != current,
          listener: _onState,
          builder: (context, state) {
            final busy = state.isBusy;
            return SingleChildScrollView(
              padding: EdgeInsets.all(24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: UserAvatar(user: user, radius: 40.r),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    user?.email ?? '',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppDimensions.kFontSize14,
                      color: colors.blackTextColor.withValues(alpha: 0.6),
                    ),
                  ),
                  if (user?.hasGoogle ?? false)
                    const Text(
                      'Signed in with Google',
                      textAlign: TextAlign.center,
                    ),
                  SizedBox(height: 28.h),
                  AppTextField(
                    controller: _name,
                    label: 'Display name',
                    isEnable: !busy,
                    maxLength: 50,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.name],
                    errorText: fieldError(state.failure, AuthField.displayName),
                    onSubmit: (_) =>
                        context.read<AccountCubit>().updateName(_name.text),
                  ),
                  SizedBox(height: 12.h),
                  BusyAppButton(
                    text: 'Save name',
                    loading: state.status == AccountStatus.savingName,
                    onPressed: busy
                        ? null
                        : () => context.read<AccountCubit>().updateName(
                            _name.text,
                          ),
                  ),
                  SizedBox(height: 32.h),
                  AppButtonOutline(
                    buttonText: 'Sign out',
                    hasBorder: true,
                    height: 44.h,
                    onTapButton: () {
                      if (busy) return;
                      context.read<AuthBloc>().add(
                        const AuthSignOutRequested(),
                      );
                    },
                  ),
                  SizedBox(height: 40.h),
                  Text(
                    'Danger zone',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colors.errorColor,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  BusyAppButton(
                    text: 'Delete account',
                    color: colors.errorColor,
                    textColor: colors.nonChangeWhite,
                    loading: state.status == AccountStatus.deleting,
                    onPressed: busy || user == null ? null : _confirmDelete,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
