import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../models/settings_model.dart';

class SettingsRepository {
  SettingsRepository(this._apiClient);

  final ApiClient _apiClient;

  /// Consome `GET /profile/preferences`.
  ///
  /// Contrato B4-30: sem registro em `fl_preferences` o backend responde
  /// HTTP 200 com corpo vazio (0 bytes) — motivo pelo qual este método
  /// retorna `null` para ausência, sem fabricar defaults.
  Future<SettingsModel?> getPreferences() async {
    final Response<dynamic> response = await _apiClient.get<dynamic>(
      '/profile/preferences',
    );
    final data = response.data;
    if (data == null) return null;
    if (data is String && data.trim().isEmpty) return null;
    if (data is Map<String, dynamic>) return SettingsModel.fromJson(data);
    return null;
  }

  /// Consome `PUT /profile/preferences` (upsert) com payload restrito.
  Future<SettingsModel> updatePreferences(SettingsUpdate update) async {
    final Response<dynamic> response = await _apiClient.put<dynamic>(
      '/profile/preferences',
      data: update.toJson(),
    );
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw StateError('Resposta inválida de /profile/preferences');
    }
    return SettingsModel.fromJson(data);
  }
}