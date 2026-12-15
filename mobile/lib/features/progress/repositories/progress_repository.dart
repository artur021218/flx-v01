import 'package:mobile/core/api/api_client.dart';
import '../models/progress_model.dart';

class ProgressRepository {
  final ApiClient _api;

  ProgressRepository(this._api);

  /// Busca o progresso real no backend (`GET /progress`).
  ///
  /// B3-10: erro de rede/API é propagado (o notifier expõe estado de erro) —
  /// nenhum fallback local fabrica dados fictícios de progresso.
  Future<ProgressModel> getProgress() async {
    final res = await _api.get<Map<String, dynamic>>('/progress');
    return ProgressModel.fromJson(res.data!);
  }
}