// lib/core/storage/web_token_storage.dart

import 'secure_storage_service.dart';
import 'token_storage.dart';

class WebTokenStorage implements TokenStorage {
  final SecureStorageService _storage = SecureStorageService();

  @override
  Future<void> saveAccessToken(String token) {
    return _storage.saveAccessToken(token);
  }

  @override
  Future<void> saveRefreshToken(String token) {
    return _storage.saveRefreshToken(token);
  }

  @override
  Future<String?> getAccessToken() {
    return _storage.getAccessToken();
  }

  @override
  Future<String?> getRefreshToken() {
    return _storage.getRefreshToken();
  }

  @override
  Future<void> clearTokens() {
    return _storage.clearTokens();
  }

  @override
  Future<bool> hasTokens() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<String?> readToken() async {
    return getAccessToken();
  }

  @override
  Future<void> deleteToken() {
    return clearTokens();
  }
}
