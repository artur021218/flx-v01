import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../core/api/api_client.dart';
import '../../core/providers/core_providers.dart';

enum LearningProfileStatus { idle, saving, success, error }

class LearningProfileState {
  final LearningProfileStatus status;
  final String? error;

  /// Valores persistidos em `fl_learning_profile` (para o resumo final).
  final String? learningStyle;
  final String? interactionStyle;
  final String? feedbackStyle;
  final String? communicationStyle;

  const LearningProfileState({
    this.status = LearningProfileStatus.idle,
    this.error,
    this.learningStyle,
    this.interactionStyle,
    this.feedbackStyle,
    this.communicationStyle,
  });

  LearningProfileState copyWith({
    LearningProfileStatus? status,
    String? error,
    String? learningStyle,
    String? interactionStyle,
    String? feedbackStyle,
    String? communicationStyle,
  }) {
    return LearningProfileState(
      status: status ?? this.status,
      error: error,
      learningStyle: learningStyle ?? this.learningStyle,
      interactionStyle: interactionStyle ?? this.interactionStyle,
      feedbackStyle: feedbackStyle ?? this.feedbackStyle,
      communicationStyle: communicationStyle ?? this.communicationStyle,
    );
  }

  bool get isLoading => status == LearningProfileStatus.saving;
}

final learningProfileProvider =
    StateNotifierProvider<LearningProfileNotifier, LearningProfileState>((ref) {
      return LearningProfileNotifier(ref.read(apiClientProvider));
    });

class LearningProfileNotifier extends StateNotifier<LearningProfileState> {
  LearningProfileNotifier(this._api) : super(const LearningProfileState());

  final ApiClient _api;

  Future<void> load() async {
    if (state.isLoading) return;

    state = state.copyWith(status: LearningProfileStatus.saving, error: null);

    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/profile/learning',
      );
      final data = response.data;

      state = state.copyWith(
        status: LearningProfileStatus.idle,
        learningStyle: data?['learningStyle'] as String?,
        interactionStyle: data?['interactionStyle'] as String?,
        feedbackStyle: data?['feedbackStyle'] as String?,
        communicationStyle: data?['communicationStyle'] as String?,
      );
    } on DioException catch (error) {
      state = state.copyWith(
        status: LearningProfileStatus.error,
        error: error.toString(),
      );
    } catch (error) {
      state = state.copyWith(
        status: LearningProfileStatus.error,
        error: error.toString(),
      );
    }
  }

  Future<void> submit({
    required String learningStyle,
    required String interactionStyle,
    String difficultyPreference = 'balanced',
    String feedbackStyle = 'encouraging',
    String communicationStyle = 'all',
  }) async {
    state = state.copyWith(status: LearningProfileStatus.saving, error: null);

    try {
      await _api.put(
        '/profile/learning',
        data: {
          'learningStyle': learningStyle,
          'interactionStyle': interactionStyle,
          'difficultyPreference': difficultyPreference,
          'feedbackStyle': feedbackStyle,
          'communicationStyle': communicationStyle,
        },
      );

      state = state.copyWith(
        status: LearningProfileStatus.success,
        learningStyle: learningStyle,
        interactionStyle: interactionStyle,
        feedbackStyle: feedbackStyle,
        communicationStyle: communicationStyle,
      );
    } catch (e) {
      state = state.copyWith(
        status: LearningProfileStatus.error,
        error: e.toString(),
      );
    }
  }
}
