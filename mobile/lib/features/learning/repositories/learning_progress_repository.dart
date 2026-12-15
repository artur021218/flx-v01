import '../../../core/api/api_client.dart';

import '../models/learning_progress.dart';

class LearningProgressRepository {
  LearningProgressRepository(this._api);

  final ApiClient _api;

  Future<LearningProgress> getProgress(String lessonId) async {
    final response = await _api.get('/learning/progress/$lessonId');

    return LearningProgress.fromJson(response.data);
  }

  Future<LearningProgress> startLesson(String lessonId) async {
    final response = await _api.post('/learning/progress/$lessonId/start');

    return LearningProgress.fromJson(response.data);
  }

  Future<LearningProgress> updateProgress({
    required String lessonId,
    required int progress,
    int? currentDialogue,
    int? currentExercise,
  }) async {
    final response = await _api.put(
      '/learning/progress/$lessonId',
      data: {
        'progress': progress,
        'currentDialogue': currentDialogue,
        'currentExercise': currentExercise,
      },
    );

    return LearningProgress.fromJson(response.data);
  }

  Future<LearningProgress> completeLesson(String lessonId) async {
    final response = await _api.post('/learning/progress/$lessonId/complete');

    return LearningProgress.fromJson(response.data);
  }
}
