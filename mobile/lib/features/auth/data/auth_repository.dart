import '../../../core/api/api_client.dart';
import '../../../core/storage/token_storage.dart';

import '../domain/login_request.dart';
import '../domain/login_response.dart';
import '../domain/register_request.dart';
import '../domain/user_model.dart';
import 'package:dio/dio.dart';

class AuthRepository {
  const AuthRepository({required this.apiClient, required this.tokenStorage});

  final ApiClient apiClient;
  final TokenStorage tokenStorage;

  Future<UserModel> register(RegisterRequest request) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/auth/register',
      data: request.toJson(),
    );

    return UserModel.fromJson(response.data!);
  }

  Future<LoginResponse> login(LoginRequest request) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/auth/login',
      data: request.toJson(),
    );

    final login = LoginResponse.fromJson(response.data!);

    await tokenStorage.saveAccessToken(login.accessToken);

    await tokenStorage.saveRefreshToken(login.refreshToken);

    return login;
  }

  Future<void> logout() async {
    final refreshToken = await tokenStorage.getRefreshToken();

    if (refreshToken == null) {
      return;
    }

    try {
      await apiClient.post(
        '/auth/logout',
        data: {'refreshToken': refreshToken},
      );
    } on DioException {
      // Mesmo que a API falhe,
      // removemos os tokens locais.
    }

    await tokenStorage.clearTokens();
  }

  Future<void> refresh() async {
    final refreshToken = await tokenStorage.getRefreshToken();

    if (refreshToken == null) {
      throw Exception('Refresh token not found.');
    }

    final response = await apiClient.post<Map<String, dynamic>>(
      '/auth/refresh',
      data: {'refreshToken': refreshToken},
    );

    final data = response.data!;

    await tokenStorage.saveAccessToken(data['accessToken'] as String);

    await tokenStorage.saveRefreshToken(data['refreshToken'] as String);
  }

  Future<void> forgotPassword(String email) async {
    await apiClient.post(
      '/auth/forgot-password',
      data: {'email': email},
    );
  }

  Future<bool> hasSession() {
    return tokenStorage.hasTokens();
  }

  Future<void> clearSession() {
    return tokenStorage.clearTokens();
  }
}
