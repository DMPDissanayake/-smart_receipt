import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_receipt/core/di/injection_container.dart';
import 'package:smart_receipt/core/theme/app_colors.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_receipt/feature/auth/presentation/bloc/auth_event.dart';
import 'package:smart_receipt/feature/auth/presentation/bloc/auth_state.dart';
import 'package:smart_receipt/feature/auth/presentation/views/auth_routes.dart';
import 'package:smart_receipt/feature/auth/presentation/views/login_view.dart';
import 'package:smart_receipt/feature/auth/presentation/views/verify_email_view.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/migration_cubit.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_bloc.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/bloc/receipt_state.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/views/home_view.dart';
import 'package:smart_receipt/feature/smart_receipt/presentation/views/migration_view.dart';
import 'package:smart_receipt/shared/error/error_snackbar.dart';
import 'package:smart_receipt/utils/app_constants.dart';
import 'package:smart_receipt/utils/navigation_routes.dart';

class SmartResept extends StatelessWidget {
  const SmartResept({super.key});

  /// App-wide messenger, so errors are shown once, whichever screen is on
  /// top. Only one of the gate's apps is mounted at a time.
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>(
      create: (_) => sl<AuthBloc>()..add(const AuthSubscriptionRequested()),
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        builder: (_, _) => const AuthGate(),
      ),
    );
  }
}

/// Loading → Login → Verify email → Home, from the [AuthBloc] state.
///
/// Each step is its own app, so signing out or switching accounts drops the
/// whole navigation stack, and the signed-in app is keyed by uid: its
/// user-scoped blocs (receipts, migration) are created for that user and
/// closed with the session, so nothing leaks to the next account.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  /// The screen an [AuthError] stands for: whoever is still signed in.
  static AuthState screenStateOf(AuthState state) =>
      state is AuthError ? AuthBloc.stateFor(state.user) : state;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (_, state) => state is AuthError,
      listener: (_, state) {
        final messenger = SmartResept.messengerKey.currentState;
        if (state is AuthError && messenger != null) {
          showFailureSnackBar(messenger, state.failure);
        }
      },
      buildWhen: (previous, current) =>
          screenStateOf(previous) != screenStateOf(current),
      builder: (context, state) => switch (screenStateOf(state)) {
        AuthUnknown() || AuthError() => _app(
          key: const ValueKey('auth-loading'),
          home: const _Splash(),
        ),
        AuthUnauthenticated() => _app(
          key: const ValueKey('signed-out'),
          home: const LoginView(),
          onGenerateRoute: AuthRoutes.generateRoute,
        ),
        AuthUnverified(:final user) => _app(
          key: ValueKey('unverified-${user.uid}'),
          home: VerifyEmailView(email: user.email ?? ''),
        ),
        AuthAuthenticated(:final user) => _SignedInApp(
          key: ValueKey('signed-in-${user.uid}'),
          user: user,
        ),
      },
    );
  }
}

MaterialApp _app({
  required Key key,
  required Widget home,
  RouteFactory? onGenerateRoute,
}) => MaterialApp(
  key: key,
  debugShowCheckedModeBanner: false,
  scaffoldMessengerKey: SmartResept.messengerKey,
  title: AppConstants.appName,
  home: home,
  onGenerateRoute: onGenerateRoute,
  theme: ThemeData(
    fontFamily: 'Poppins',
    primaryColor: AppColors.initColors().primaryColor,
    scaffoldBackgroundColor: AppColors.initColors().nonChangeWhite,
  ),
);

/// The app for one verified user. Its blocs live exactly as long as the
/// session.
class _SignedInApp extends StatelessWidget {
  final AppUser user;
  const _SignedInApp({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ReceiptBloc>(create: (_) => sl<ReceiptBloc>()),
        BlocProvider<MigrationCubit>(
          create: (_) => sl<MigrationCubit>()..start(),
        ),
      ],
      child: BlocListener<ReceiptBloc, ReceiptState>(
        listenWhen: (_, state) =>
            state is ReceiptOperationState && !state.isSuccess,
        listener: (_, state) {
          final failure = (state as ReceiptOperationState).failure;
          final messenger = SmartResept.messengerKey.currentState;
          if (failure != null && messenger != null) {
            showFailureSnackBar(messenger, failure);
          }
        },
        child: _app(
          key: const ValueKey('home'),
          home: const MigrationGate(child: HomeView()),
          onGenerateRoute: Routes.generateRoute,
        ),
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.initColors().nonChangeWhite,
    body: const Center(
      child: CircularProgressIndicator(semanticsLabel: 'Loading'),
    ),
  );
}
