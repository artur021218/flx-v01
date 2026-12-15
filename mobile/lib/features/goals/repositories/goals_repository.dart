import 'package:mobile/core/api/api_client.dart';
import '../models/goal_model.dart';

/// Repository de metas — consome GET /goals/current e GET /streak (real).
///
/// Erros de rede/API são propagados; o provider expõe estado de erro,
/// nunca metas fictícias ou zeros artificiais.
class GoalsRepository {
  final ApiClient _api;

  GoalsRepository(this._api);

  Future<GoalModel> getGoals() async {
    final res = await _api.get<Map<String, dynamic>>('/goals/current');
    return GoalModel.fromGoals(res.data!);
  }

  Future<Map<String, dynamic>> getStreak() async {
    final res = await _api.get<Map<String, dynamic>>('/streak');
    return res.data!;
  }
}