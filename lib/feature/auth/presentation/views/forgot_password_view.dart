import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/form_status.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/auth_layout.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/email_field.dart';
import 'package:smart_receipt/shared/error/error_snackbar.dart';
import 'package:smart_receipt/shared/widgets/busy_app_button.dart';

class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  /// Shown after any accepted request, whether or not the email has an
  /// account.
  static const String sentMessage =
      "If an account exists for that email, you'll get a link to reset your "
      'password. Check your spam folder too.';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ForgotPasswordCubit>(),
    child: const _ForgotPasswordForm(),
  );
}

class _ForgotPasswordForm extends StatefulWidget {
  const _ForgotPasswordForm();

  @override
  State<_ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<_ForgotPasswordForm> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<ForgotPasswordCubit>().submit(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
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
      builder: (context, state) => AuthLayout(
        showBack: true,
        title: 'Reset your password',
        subtitle: "Enter your email and we'll send you a reset link.",
        children: [
          if (state.sent) ...[
            Semantics(
              liveRegion: true,
              child: const Text(
                ForgotPasswordView.sentMessage,
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 24.h),
            BusyAppButton(
              text: 'Back to sign in',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ] else ...[
            EmailField(
              controller: _email,
              enabled: !state.isBusy,
              textInputAction: TextInputAction.done,
              errorText: fieldError(state.failure, AuthField.email),
              onSubmitted: (_) => _submit(),
            ),
            SizedBox(height: 24.h),
            BusyAppButton(
              text: 'Send reset link',
              loading: state.isBusy,
              onPressed: state.isBusy ? null : _submit,
            ),
          ],
        ],
      ),
    );
  }
}
