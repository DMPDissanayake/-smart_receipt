import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/form_status.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/sign_up_cubit.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/auth_layout.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/email_field.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/password_field.dart';
import 'package:smart_receipt/shared/error/error_snackbar.dart';
import 'package:smart_receipt/shared/widgets/app_text_field.dart';
import 'package:smart_receipt/shared/widgets/busy_app_button.dart';

/// Creating an account. On success the auth gate shows the verify-email
/// screen; nothing here navigates.
class SignUpView extends StatelessWidget {
  const SignUpView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<SignUpCubit>(),
    child: const _SignUpForm(),
  );
}

class _SignUpForm extends StatefulWidget {
  const _SignUpForm();

  @override
  State<_SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<_SignUpForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  @override
  void dispose() {
    for (final controller in [_name, _email, _password, _confirm]) {
      controller.dispose();
    }
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<SignUpCubit>().submit(
      displayName: _name.text,
      email: _email.text,
      password: _password.text,
      confirmPassword: _confirm.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignUpCubit, SignUpState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == FormStatus.failure && isFormLevel(state.failure)) {
          showFailureSnackBar(
            ScaffoldMessenger.of(context),
            state.failure!,
            onRetry: _submit,
          );
        }
      },
      builder: (context, state) {
        final busy = state.isBusy;
        final failure = state.failure;
        return AuthLayout(
          showBack: true,
          title: 'Create your account',
          subtitle: 'Your receipts are saved to your account and synced.',
          children: [
            AppTextField(
              controller: _name,
              label: 'Name',
              hint: 'Your name',
              isEnable: !busy,
              maxLength: 50,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              errorText: fieldError(failure, AuthField.displayName),
            ),
            SizedBox(height: 16.h),
            EmailField(
              controller: _email,
              enabled: !busy,
              errorText: fieldError(failure, AuthField.email),
              onSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            SizedBox(height: 16.h),
            PasswordField(
              controller: _password,
              focusNode: _passwordFocus,
              enabled: !busy,
              isNewPassword: true,
              textInputAction: TextInputAction.next,
              errorText: fieldError(failure, AuthField.password),
              onSubmitted: (_) => _confirmFocus.requestFocus(),
            ),
            SizedBox(height: 6.h),
            const Text(
              'At least 8 characters, with a letter and a number.',
              style: TextStyle(fontSize: 12),
            ),
            SizedBox(height: 16.h),
            PasswordField(
              controller: _confirm,
              focusNode: _confirmFocus,
              label: 'Confirm password',
              enabled: !busy,
              isNewPassword: true,
              errorText: fieldError(failure, AuthField.confirmPassword),
              onSubmitted: (_) => _submit(),
            ),
            SizedBox(height: 24.h),
            BusyAppButton(
              text: 'Create account',
              loading: busy,
              onPressed: busy ? null : _submit,
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Flexible(child: Text('Already have an account?')),
                AuthLinkButton(
                  text: 'Sign in',
                  onPressed: busy ? null : () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
