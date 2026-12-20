import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:smart_receipt/feature/auth/data/datasources/account_data_eraser.dart';
import 'package:smart_receipt/core/di/modules/smart_receipt_module.dart';
import 'package:smart_receipt/core/session/session_provider.dart';
import 'package:smart_receipt/feature/auth/data/datasources/auth_remote_data_source.dart';
import 'package:smart_receipt/feature/auth/data/datasources/auth_session_provider.dart';
import 'package:smart_receipt/feature/auth/data/datasources/google_sign_in_client.dart';
import 'package:smart_receipt/feature/auth/data/datasources/local_user_state.dart';
import 'package:smart_receipt/feature/auth/data/datasources/user_profile_remote_data_source.dart';
import 'package:smart_receipt/feature/auth/data/repositories/auth_repository_impl.dart';
import 'package:smart_receipt/feature/auth/domain/repositories/auth_repository.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/delete_account.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/ensure_verified_user.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/get_current_user.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/link_google_account.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/observe_auth_state.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/reload_user.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/send_email_verification.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/send_password_reset.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/sign_in_with_email.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/sign_in_with_google.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/sign_out.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/sign_up_with_email.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/update_display_name.dart';
import 'package:smart_receipt/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/account_cubit.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/login_cubit.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/sign_up_cubit.dart';
import 'package:smart_receipt/feature/auth/presentation/cubit/verify_email_cubit.dart';
import 'package:smart_receipt/feature/smart_receipt/domain/entities/user_settings.dart';

/// Registers everything the auth feature needs.
void registerAuthModule(GetIt sl) {
  registerAuthData(sl);
  registerAuthPresentation(sl);
}

/// Firebase instances, data sources and the repository.
void registerAuthData(GetIt sl) {
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => FirebaseAuthDataSource(sl()),
  );
  sl.registerLazySingleton<GoogleSignInClient>(GoogleSignInPluginClient.new);
  sl.registerLazySingleton<UserProfileRemoteDataSource>(
    () => FirestoreUserProfileDataSource(sl()),
  );
  sl.registerLazySingleton<AccountDataEraser>(
    () => FirestoreAccountDataEraser(sl()),
  );
  sl.registerLazySingleton<SessionProvider>(() => AuthSessionProvider(sl()));
  sl.registerLazySingleton<LocalUserState>(
    () => CompositeLocalUserState([
      (_) => sl<GoogleSignInClient>().disconnect(),
      ...localUserStateSteps(sl),
    ]),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      auth: sl(),
      google: sl(),
      profiles: sl(),
      eraser: sl(),
      localState: sl(),
      defaultBudget: UserSettings.defaults.monthlyBudget,
      logger: sl(),
    ),
  );
}

/// Use cases, blocs and cubits. Needs only [AuthRepository], so
/// tests can register a fake and reuse this wiring.
void registerAuthPresentation(GetIt sl) {
  sl.registerLazySingleton(() => ObserveAuthState(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  sl.registerLazySingleton(() => EnsureVerifiedUser(sl()));
  sl.registerLazySingleton(() => SignUpWithEmail(sl()));
  sl.registerLazySingleton(() => SignInWithEmail(sl()));
  sl.registerLazySingleton(() => SignInWithGoogle(sl()));
  sl.registerLazySingleton(() => LinkGoogleAccount(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => SendEmailVerification(sl()));
  sl.registerLazySingleton(() => ReloadUser(sl()));
  sl.registerLazySingleton(() => SendPasswordReset(sl()));
  sl.registerLazySingleton(() => UpdateDisplayName(sl()));
  sl.registerLazySingleton(() => DeleteAccount(sl()));

  sl.registerFactory(() => AuthBloc(observeAuthState: sl(), signOut: sl()));
  sl.registerFactory(
    () => LoginCubit(
      signInWithEmail: sl(),
      signInWithGoogle: sl(),
      linkGoogleAccount: sl(),
    ),
  );
  sl.registerFactory(() => SignUpCubit(sl()));
  sl.registerFactory(() => ForgotPasswordCubit(sl()));
  sl.registerFactory(
    () => VerifyEmailCubit(sendEmailVerification: sl(), reloadUser: sl()),
  );
  sl.registerFactory(
    () => AccountCubit(updateDisplayName: sl(), deleteAccount: sl()),
  );
}
