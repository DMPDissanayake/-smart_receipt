import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';
import 'package:smart_receipt/feature/auth/presentation/views/forgot_password_view.dart';
import 'package:smart_receipt/feature/auth/presentation/views/sign_up_view.dart';

/// Routes of the signed-out app (its home is the login screen).
class AuthRoutes {
  static const String kSignUpView = 'kSignUpView';
  static const String kForgotPasswordView = 'kForgotPasswordView';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    final Widget child = switch (settings.name) {
      kSignUpView => const SignUpView(),
      kForgotPasswordView => const ForgotPasswordView(),
      _ => const Scaffold(body: Center(child: Text('Invalid Route'))),
    };
    return PageTransition(
      settings: settings,
      child: child,
      type: PageTransitionType.fade,
    );
  }
}
