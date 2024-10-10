part of 'auth_bloc.dart';

sealed class AuthEvent {
  const AuthEvent();
}

final class AuthInitiated extends AuthEvent {
  String username;
  String password;
  bool stayLoggedIn;
  String loginType;
  AuthInitiated(
      {required this.username,
      required this.password,
      required this.stayLoggedIn,
      required this.loginType});
}

final class AuthSuccess extends AuthEvent {}

final class AuthFailed extends AuthEvent {}

final class AuthenticationLogoutRequested extends AuthEvent {}

final class Unauthenticated extends AuthEvent {}

final class SessionExpiredEvent extends AuthEvent {}

final class TokenExpired extends AuthEvent {}

final class RefreshingToken extends AuthEvent {}

final class RefreshTokenSuccess extends AuthEvent {}

final class RefreshTokenFailed extends AuthEvent {}


final class SSOAuthInitiated extends AuthEvent {}

final class SSOAuthSuccess extends AuthEvent {}

final class SSOAuthFailed extends AuthEvent {}

final class SSOAuthLogout extends AuthEvent {}

final class CheckForExistingSession extends AuthEvent {}

final class NoExistingSessionFound extends AuthEvent {}

final class SessionResetRequested extends AuthEvent {}
