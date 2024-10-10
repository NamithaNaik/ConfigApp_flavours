import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idap_configuration_app/data/repository/auth_repository.dart';

part 'auth_event.dart';

part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthenticationRepository authRepo;
  late StreamSubscription<AuthenticationStatus>
      _authenticationStatusSubscription;

  AuthBloc({required this.authRepo}) : super(const AuthState.unknown()) {
    _authenticationStatusSubscription = authRepo.status.listen(
      (status) {
        switch (status) {
          case AuthenticationStatus.authenticated:
            add(AuthSuccess());
          case AuthenticationStatus.failedAuth:
            add(AuthFailed());
          case AuthenticationStatus.sessionExpired:
            add(SessionExpiredEvent());
          case AuthenticationStatus.noSession:
            add(NoExistingSessionFound());
          case AuthenticationStatus.unauthenticated:
            add(Unauthenticated());

          default:
        }
      },
    );

    on<AuthInitiated>((event, emit) async {
      emit(const AuthState.authenticating());
      await authRepo.logIn(
          event.username, event.password, event.stayLoggedIn, event.loginType);
    });

    on<AuthSuccess>((event, emit) {
      emit(const AuthState.authenticated());
    });

    on<AuthFailed>((event, emit) {
      emit(const AuthState.failedAuth());
    });

    on<AuthenticationLogoutRequested>((event, emit) {
      authRepo.logOut();
    });

    on<SessionResetRequested>((event, emit) {
      authRepo.reset();
    });

    on<TokenExpired>((event, emit) {
      emit(const AuthState.tokenExpired());
    });

    on<RefreshingToken>((event, emit) {
      emit(const AuthState.authenticating());
    });

    on<RefreshTokenSuccess>((event, emit) {
      emit(const AuthState.authenticated());
    });

    on<RefreshTokenFailed>((event, emit) {
      emit(const AuthState.sessionExpired());
    });

    on<SessionExpiredEvent>((event, emit) {
      emit(const AuthState.sessionExpired());
    });

    on<Unauthenticated>((event, emit) {
      emit(const AuthState.unauthenticated());
    });

    on<SSOAuthInitiated>((event, emit) {
      emit(const AuthState.ssoAuthInitiated());
      authRepo.loginWithSSO("okta");
    });

    on<SSOAuthSuccess>((event, emit) {
      emit(const AuthState.ssoAuthSuccess());
    });

    on<SSOAuthFailed>((event, emit) {
      emit(const AuthState.ssoAuthFailed());
    });

    on<SSOAuthLogout>((event, emit) {
      emit(const AuthState.unauthenticating());
    });

    on<CheckForExistingSession>((event, emit) {
      authRepo.checkAndUseExistingSession();
    });

    on<NoExistingSessionFound>((event, emit) {
      emit(const AuthState.noSession());
    });
  }
}
