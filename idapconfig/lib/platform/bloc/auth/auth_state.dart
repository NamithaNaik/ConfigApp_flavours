part of 'auth_bloc.dart';

class AuthState extends Equatable {
  final AuthenticationStatus status;

  const AuthState.unknown({this.status = AuthenticationStatus.unknown});
  const AuthState.authenticating({this.status = AuthenticationStatus.authenticating});
  const AuthState.reauthenticating({this.status = AuthenticationStatus.reauthenticating});
  const AuthState.authenticated({this.status = AuthenticationStatus.authenticated});
  const AuthState.failedAuth({this.status = AuthenticationStatus.failedAuth});
  const AuthState.successAuth({this.status = AuthenticationStatus.successAuth});
  const AuthState.unauthenticating({this.status = AuthenticationStatus.unauthenticating});
  const AuthState.unauthenticated({this.status = AuthenticationStatus.unauthenticated});
  const AuthState.tokenExpired({this.status = AuthenticationStatus.tokenExpired});
  const AuthState.sessionExpired({this.status = AuthenticationStatus.sessionExpired});
  const AuthState.ssoAuthInitiated({this.status = AuthenticationStatus.ssoAuthInitiated});
  const AuthState.ssoAuthSuccess({this.status = AuthenticationStatus.ssoAuthSuccess});
  const AuthState.ssoAuthFailed({this.status = AuthenticationStatus.ssoAuthFailed});
  const AuthState.noSession({this.status = AuthenticationStatus.noSession});
  const AuthState.sessionReset({this.status = AuthenticationStatus.sessionReset});
  
  
  
  @override
  get props => [status];
}
