import 'package:mobile/core/api/api_client.dart';
import '../models/achievement_model.dart';

/// Repository de conquistas — consome `GET /achievements` real.
///
/// Erros de rede ou payload inválido são propagados ao provider. Nenhum
/// fallback local é usado.
class AchievementsRepository {
  final ApiClient _api;

  AchievementsRepository(this._api);

  Future<List<AchievementModel>> getAchievements() async {
    final response = await _api.get<List<dynamic>>('/achievements');
    final payload = response.data;

    if (payload == null) {
      throw const FormatException('Achievements response is empty');
    }

    return payload
        .map((item) {
          if (item is! Map) {
            throw const FormatException('Achievement item is not an object');
          }
          return AchievementModel.fromJson(Map<String, dynamic>.from(item));
        })
        .toList(growable: false);
  }
}
