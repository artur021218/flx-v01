import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../models/language.dart';

class LanguagesRepository {
  LanguagesRepository(this._apiClient);

  final ApiClient _apiClient;

  /// Catálogo de idiomas + variantes (GET /languages).
  Future<List<LanguageModel>> getLanguages() async {
    final Response<List<dynamic>> response = await _apiClient
        .get<List<dynamic>>('/languages');
    final data = response.data;
    if (data == null) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(LanguageModel.fromJson)
        .toList(growable: false);
  }
}
