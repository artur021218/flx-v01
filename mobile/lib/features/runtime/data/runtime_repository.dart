import '../../../../core/api/api_client.dart';

import '../models/lesson_runtime.dart';

class RuntimeRepository {
  RuntimeRepository(this._api);

  final ApiClient _api;

  Future<LessonRuntime> getLesson(String lessonId) async {
    final response = await _api.dio.get('/runtime/lessons/$lessonId');

    return LessonRuntime.fromJson(response.data);
  }
}
