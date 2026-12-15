enum AuthStatus { initializing, authenticating, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;

  const AuthState._(this.status);

  const AuthState.initializing() : this._(AuthStatus.initializing);

  const AuthState.authenticating() : this._(AuthStatus.authenticating);

  const AuthState.authenticated() : this._(AuthStatus.authenticated);

  const AuthState.unauthenticated() : this._(AuthStatus.unauthenticated);

  bool get isInitializing => status == AuthStatus.initializing;

  bool get isAuthenticating => status == AuthStatus.authenticating;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  bool get isUnauthenticated => status == AuthStatus.unauthenticated;
}
