import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/providers/core_providers.dart';

enum RecommendationStatus { loading, loaded, error }

class RecommendationState {
  final RecommendationStatus status;
  final String? activityId;
  final String? title;
  final String? reason;
  final int? estimatedMinutes;
  final String? error;

  const RecommendationState({
    this.status = RecommendationStatus.loading,
    this.activityId,
    this.title,
    this.reason,
    this.estimatedMinutes,
    this.error,
  });

  RecommendationState copyWith({
    RecommendationStatus? status,
    String? activityId,
    String? title,
    String? reason,
    int? estimatedMinutes,
    String? error,
  }) {
    return RecommendationState(
      status: status ?? this.status,
      activityId: activityId ?? this.activityId,
      title: title ?? this.title,
      reason: reason ?? this.reason,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      error: error ?? this.error,
    );
  }
}

final recommendationProvider =
    StateNotifierProvider<RecommendationNotifier, RecommendationState>((ref) {
      return RecommendationNotifier(ref.read(apiClientProvider));
    });

class RecommendationNotifier extends StateNotifier<RecommendationState> {
  RecommendationNotifier(this._api) : super(const RecommendationState());

  final ApiClient _api;

  Future<void> load() async {
    state = const RecommendationState(status: RecommendationStatus.loading);

    try {
      final res = await _api.get<Map<String, dynamic>>(
        '/recommendation/current',
      );
      final data = res.data!;

      state = RecommendationState(
        status: RecommendationStatus.loaded,
        activityId: data['activityId'] as String?,
        title: data['title'] as String?,
        reason: data['reason'] as String?,
        estimatedMinutes: data['estimatedMinutes'] as int?,
      );
    } catch (e) {
      state = RecommendationState(
        status: RecommendationStatus.error,
        error: e.toString(),
      );
    }
  }
}
