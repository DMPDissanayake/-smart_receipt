import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_receipt/core/usecase/usecase.dart';
import 'package:smart_receipt/feature/auth/domain/entities/app_user.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/observe_auth_state.dart';
import 'package:smart_receipt/feature/auth/domain/usecases/sign_out.dart';
import 'package:smart_receipt/feature/auth/presentation/bloc/auth_event.dart';
import 'package:smart_receipt/feature/auth/presentation/bloc/auth_state.dart';

/// Who is signed in, and whether they may use the app. Driven by
/// [ObserveAuthState]; the auth gate builds the app from this state.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ObserveAuthState _observeAuthState;
  final SignOut _signOut;

  AuthBloc({
    required ObserveAuthState observeAuthState,
    required SignOut signOut,
  }) : _observeAuthState = observeAuthState,
       _signOut = signOut,
       super(const AuthUnknown()) {
    on<AuthSubscriptionRequested>(_onSubscribe, transformer: restartable());
    on<AuthUserRefreshed>((event, emit) => emit(stateFor(event.user)));
    on<AuthSignOutRequested>(_onSignOut, transformer: droppable());
  }

  /// The state for [user]: email and password users must verify first.
  static AuthState stateFor(AppUser? user) => switch (user) {
    null => const AuthUnauthenticated(),
    AppUser(isVerified: true) => AuthAuthenticated(user),
    _ => AuthUnverified(user),
  };

  Future<void> _onSubscribe(
    AuthSubscriptionRequested event,
    Emitter<AuthState> emit,
  ) => emit.forEach<AppUser?>(_observeAuthState(), onData: stateFor);

  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    final user = state.user;
    final result = await _signOut(const NoParams());
    // On success the auth stream reports the sign-out.
    if (result.failureOrNull() case final failure?) {
      emit(AuthError(failure, user: user));
    }
  }
}
