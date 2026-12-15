import 'package:shared_preferences/shared_preferences.dart';

/// Contrato base / Interface para armazenamento de tokens (Assíncrono)
abstract class TokenStorage {
  Future<void> saveAccessToken(String token);
  Future<void> saveRefreshToken(String token);
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> clearTokens();
  Future<bool> hasTokens();

  // Métodos de suporte para retrocompatibilidade
  Future<String?> readToken() async => getAccessToken();
  Future<void> deleteToken() async => clearTokens();
}

/// Implementação com SharedPreferences
class SharedPreferencesTokenStorage implements TokenStorage {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  final SharedPreferences _prefs;

  SharedPreferencesTokenStorage(this._prefs);

  @override
  Future<void> saveAccessToken(String token) async {
    await _prefs.setString(_accessTokenKey, token);
  }

  @override
  Future<void> saveRefreshToken(String token) async {
    await _prefs.setString(_refreshTokenKey, token);
  }

  @override
  Future<String?> getAccessToken() async {
    return _prefs.getString(_accessTokenKey);
  }

  @override
  Future<String?> getRefreshToken() async {
    return _prefs.getString(_refreshTokenKey);
  }

  @override
  Future<void> clearTokens() async {
    await _prefs.remove(_accessTokenKey);
    await _prefs.remove(_refreshTokenKey);
  }

  @override
  Future<bool> hasTokens() async {
    return _prefs.containsKey(_accessTokenKey) &&
        _prefs.containsKey(_refreshTokenKey);
  }

  @override
  Future<String?> readToken() async => getAccessToken();

  @override
  Future<void> deleteToken() async => clearTokens();
}
