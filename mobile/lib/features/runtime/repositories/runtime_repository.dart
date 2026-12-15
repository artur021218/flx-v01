import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../models/runtime_lesson.dart';

class RuntimeRepository {
  RuntimeRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<RuntimeLesson> getLesson(String lessonId) async {
    final Response response = await _apiClient.get(
      '/runtime/lessons/$lessonId',
    );

    return RuntimeLesson.fromJson(response.data as Map<String, dynamic>);
  }

  /// Starts a lesson-backed Activity by asking the backend to resolve the
  /// Lesson→Activity mapping. The backend is the authority: it decides each
  /// next Activity and signals `LESSON_CONTENT_PENDING`/`COURSE_COMPLETED`
  /// via HTTP 409 (mapped upstream by [RuntimeNotifier.startFromLesson]).
  Future<Map<String, dynamic>> startForLesson(String lessonId) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/activity-session/for-lesson',
      data: {'lessonId': lessonId},
    );
    return response.data!;
  }
}

