import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_receipt/feature/auth/presentation/bloc/auth_event.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/verify_email_cubit.dart';
import 'package:smart_receipt/feature/auth/presentation/widgets/auth_layout.dart';
import 'package:smart_receipt/shared/error/error_snackbar.dart';
import 'package:smart_receipt/shared/widgets/app_button_outline.dart';
import 'package:smart_receipt/shared/widgets/busy_app_button.dart';
import 'package:smart_receipt/utils/enums.dart';

/// Blocks the app until the email is verified.
class VerifyEmailView extends StatelessWidget {
  final String email;

  const VerifyEmailView({super.key, required this.email});

  static const String notVerifiedYet =
      "Your email isn't verified yet. Open the link in the email we sent, "
      'then try again.';
  static const String sent = 'Verification email sent.';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<VerifyEmailCubit>(),
    child: BlocConsumer<VerifyEmailCubit, VerifyEmailState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.verifiedUser != current.verifiedUser,
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        if (state.verifiedUser case final user?) {
          context.read<AuthBloc>().add(AuthUserRefreshed(user));
          return;
        }
        switch (state.status) {
          case VerifyEmailStatus.notVerifiedYet:
            messenger.showSnackBar(
              const SnackBar(content: Text(notVerifiedYet)),
            );
          case VerifyEmailStatus.sent:
            messenger.showSnackBar(const SnackBar(content: Text(sent)));
          case VerifyEmailStatus.failure:
            showFailureSnackBar(messenger, state.failure!);
          default:
            break;
        }
      },
      builder: (context, state) {
        final cubit = context.read<VerifyEmailCubit>();
        final resendLabel = state.cooldown > 0
            ? 'Resend email in ${state.cooldown}s'
            : 'Resend email';
        return AuthLayout(
          title: 'Verify your email',
          subtitle:
              'We sent a link to $email. Open it, then come back and tap '
              '"I have verified".',
          children: [
            BusyAppButton(
              text: 'I have verified',
              loading: state.isChecking,
              onPressed: state.isChecking ? null : cubit.checkVerified,
            ),
            SizedBox(height: 12.h),
            Semantics(
              button: true,
              enabled: state.canResend,
              label: resendLabel,
              excludeSemantics: true,
              child: AppButtonOutline(
                buttonText: resendLabel,
                hasBorder: true,
                height: 44.h,
                buttonType: state.canResend
                    ? ButtonType.enabled
                    : ButtonType.disabled,
                onTapButton: cubit.resend,
              ),
            ),
            SizedBox(height: 24.h),
            AuthLinkButton(
              text: 'Sign out',
              onPressed: () =>
                  context.read<AuthBloc>().add(const AuthSignOutRequested()),
            ),
          ],
        );
      },
    ),
  );
}
