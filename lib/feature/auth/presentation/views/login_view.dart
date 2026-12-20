import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/form_status.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/login_cubit.dart';
import 'package:smart_receipt/feature/auth/presentation/views/auth_routes.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/auth_layout.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/email_field.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/google_sign_in_button.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/password_field.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/password_prompt_dialog.dart';
import 'package:smart_receipt/shared/error/error_snackbar.dart';
import 'package:smart_receipt/shared/widgets/busy_app_button.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => sl<LoginCubit>(), child: const _LoginForm());
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<LoginCubit>().signIn(
      email: _email.text,
      password: _password.text,
    );
  }

  Future<void> _askPasswordToLink(String email) async {
    final cubit = context.read<LoginCubit>();
    final password = await showPasswordPrompt(
      context,
      title: 'Connect Google sign-in',
      message:
          'You already have an account for $email. Enter its password to '
          'connect Google sign-in to it.',
      confirmText: 'Connect',
    );
    if (password == null) {
      cubit.cancelLink();
    } else {
      await cubit.linkGoogle(password);
    }
  }

  void _onState(BuildContext context, LoginState state) {
    final failure = state.failure;
    if (state.status == FormStatus.failure && isFormLevel(failure)) {
      showFailureSnackBar(
        ScaffoldMessenger.of(context),
        failure!,
        onRetry: state.linkEmail == null ? _submit : null,
      );
    }
    final linkEmail = state.linkEmail;
    if (linkEmail != null && !state.isBusy) _askPasswordToLink(linkEmail);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, LoginState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.linkEmail != current.linkEmail,
      listener: _onState,
      builder: (context, state) {
        final busy = state.isBusy;
        return AuthLayout(
          title: 'Welcome back',
          subtitle: 'Sign in to keep your receipts safe and in sync.',
          children: [
            EmailField(
              controller: _email,
              enabled: !busy,
              errorText: fieldError(state.failure, AuthField.email),
              onSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            SizedBox(height: 16.h),
            PasswordField(
              controller: _password,
              focusNode: _passwordFocus,
              enabled: !busy,
              errorText: fieldError(state.failure, AuthField.password),
              onSubmitted: (_) => _submit(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: AuthLinkButton(
                text: 'Forgot password?',
                onPressed: busy
                    ? null
                    : () => Navigator.of(
                        context,
                      ).pushNamed(AuthRoutes.kForgotPasswordView),
              ),
            ),
            SizedBox(height: 8.h),
            BusyAppButton(
              text: 'Sign in',
              loading: busy && !state.googleBusy,
              onPressed: busy ? null : _submit,
            ),
            SizedBox(height: 20.h),
            const _OrDivider(),
            SizedBox(height: 20.h),
            GoogleSignInButton(
              loading: state.googleBusy,
              onPressed: busy
                  ? null
                  : () => context.read<LoginCubit>().signInWithGoogle(),
            ),
            SizedBox(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Flexible(child: Text("Don't have an account?")),
                AuthLinkButton(
                  text: 'Sign up',
                  onPressed: busy
                      ? null
                      : () => Navigator.of(
                          context,
                        ).pushNamed(AuthRoutes.kSignUpView),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    final color = AppColors.initColors().blackTextColor.withValues(alpha: 0.2);
    return ExcludeSemantics(
      child: Row(
        children: [
          Expanded(child: Divider(color: color)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: const Text('or'),
          ),
          Expanded(child: Divider(color: color)),
        ],
      ),
    );
  }
}
