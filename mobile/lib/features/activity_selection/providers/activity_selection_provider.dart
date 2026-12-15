import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/providers/core_providers.dart';

enum ActivitySelectionStatus {
  idle,
  loadingRecommended,
  loadingCatalog,
  loaded,
  creatingSession,
  sessionReady,
  error,
}

class ActivitySelectionState {
  final ActivitySelectionStatus status;
  final Map<String, dynamic>? recommended;
  final List<Map<String, dynamic>> catalog;
  final Map<String, dynamic>? selectedActivity;
  final String? sessionId;
  final String? error;

  const ActivitySelectionState({
    this.status = ActivitySelectionStatus.idle,
    this.recommended,
    this.catalog = const [],
    this.selectedActivity,
    this.sessionId,
    this.error,
  });

  ActivitySelectionState copyWith({
    ActivitySelectionStatus? status,
    Map<String, dynamic>? recommended,
    List<Map<String, dynamic>>? catalog,
    Map<String, dynamic>? selectedActivity,
    String? sessionId,
    String? error,
    bool clearError = false,
  }) {
    return ActivitySelectionState(
      status: status ?? this.status,
      recommended: recommended ?? this.recommended,
      catalog: catalog ?? this.catalog,
      selectedActivity: selectedActivity ?? this.selectedActivity,
      sessionId: sessionId ?? this.sessionId,
      error: clearError ? null : error ?? this.error,
    );
  }

  bool get isLoading =>
      status == ActivitySelectionStatus.loadingRecommended ||
      status == ActivitySelectionStatus.loadingCatalog ||
      status == ActivitySelectionStatus.creatingSession;
}

final activitySelectionProvider =
    StateNotifierProvider<ActivitySelectionNotifier, ActivitySelectionState>((
      ref,
    ) {
      return ActivitySelectionNotifier(ref.read(apiClientProvider));
    });

class ActivitySelectionNotifier extends StateNotifier<ActivitySelectionState> {
  ActivitySelectionNotifier(this._api) : super(const ActivitySelectionState());

  final ApiClient _api;

  Future<void> load() async {
    state = state.copyWith(
      status: ActivitySelectionStatus.loadingRecommended,
      clearError: true,
    );

    // A recomendação é opcional: uma falha aqui NÃO deve impedir o catálogo.
    // Endpoint real: GET /recommendation/current (rota /activities/recommended
    // não existe no backend).
    Map<String, dynamic>? recommended;
    try {
      final recRes =
          await _api.get<Map<String, dynamic>>('/recommendation/current');
      final data = recRes.data;
      if (data != null && data['activityId'] is String) {
        recommended = data;
      }
    } catch (_) {
      recommended = null;
    }

    state = state.copyWith(
      status: ActivitySelectionStatus.loadingCatalog,
      recommended: recommended,
    );

    try {
      final catRes = await _api.get<List<dynamic>>('/activities');
      final catalog = (catRes.data as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      state = state.copyWith(
        status: ActivitySelectionStatus.loaded,
        catalog: catalog,
      );
    } catch (e) {
      state = state.copyWith(
        status: ActivitySelectionStatus.error,
        error: e.toString(),
      );
    }
  }

  Future<void> selectActivity(String activityId) async {
    final catalog = state.catalog;
    // Busca a atividade no catálogo real. Evita firstWhere com orElse tipado,
    // que é frágil quando o valor do mapa é inferido como Map<String, Object>.
    Map<String, dynamic>? activity;
    for (final a in catalog) {
      if (a['id'] == activityId) {
        activity = a;
        break;
      }
    }

    state = state.copyWith(
      selectedActivity: activity ?? state.recommended,
    );
  }

  Future<void> startActivity(String activityId) async {
    state = state.copyWith(status: ActivitySelectionStatus.creatingSession);

    try {
      final res = await _api.post<Map<String, dynamic>>(
        '/activity-session',
        data: {'activityId': activityId},
      );

      final data = res.data!;
      state = state.copyWith(
        status: ActivitySelectionStatus.sessionReady,
        sessionId: data['sessionId'] as String?,
      );
    } catch (e) {
      state = state.copyWith(
        status: ActivitySelectionStatus.error,
        error: e.toString(),
      );
    }
  }
}
