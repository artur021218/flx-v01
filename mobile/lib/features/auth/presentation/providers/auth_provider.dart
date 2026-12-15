import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../app/route_guard.dart';

import 'auth_state.dart';
import '../../data/auth_repository.dart';
import '../../domain/login_request.dart';
import '../../domain/register_request.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repository) : super(const AuthState.initializing());

  final AuthRepository _repository;

  /// Checks whether a persisted session exists and sets state accordingly.
  Future<void> checkSession() async {
    state = const AuthState.initializing();

    try {
      final hasSession = await _repository.hasSession();

      if (!hasSession) {
        state = const AuthState.unauthenticated();
        routeGuard.setAuthenticated(false);
        return;
      }

      // Session exists – consider the user authenticated.
      state = const AuthState.authenticated();
      routeGuard.setAuthenticated(true);
    } catch (_) {
      await _repository.clearSession();
      state = const AuthState.unauthenticated();
      routeGuard.setAuthenticated(false);
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = const AuthState.authenticating();

    try {
      await _repository.login(LoginRequest(email: email, password: password));

      state = const AuthState.authenticated();
      routeGuard.setAuthenticated(true);
    } catch (_) {
      state = const AuthState.unauthenticated();
      routeGuard.setAuthenticated(false);
      rethrow;
    }
  }

  /// Registers a new account, then auto-logs-in on success.
  Future<void> register({
    required String email,
    required String password,
    String? firstName,
    String? lastName,
    required String birthday,
    required String gender,
  }) async {
    state = const AuthState.authenticating();

    try {
      await _repository.register(
        RegisterRequest(
          email: email,
          password: password,
          firstName: firstName,
          lastName: lastName,
          birthday: birthday,
          gender: gender,
        ),
      );
      // Auto-login: obtain tokens right after registration.
      await _repository.login(LoginRequest(email: email, password: password));
      state = const AuthState.authenticated();
      routeGuard.setAuthenticated(true);
    } catch (_) {
      state = const AuthState.unauthenticated();
      routeGuard.setAuthenticated(false);
      rethrow;
    }
  }

  Future<void> logout() async {
    await _repository.logout();

    state = const AuthState.unauthenticated();
    routeGuard.setAuthenticated(false);
  }

  Future<void> refresh() async {
    try {
      await _repository.refresh();

      state = const AuthState.authenticated();
      routeGuard.setAuthenticated(true);
    } catch (_) {
      await _repository.clearSession();

      state = const AuthState.unauthenticated();
      routeGuard.setAuthenticated(false);
    }
  }
}
