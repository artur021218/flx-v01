import 'package:dio/dio.dart';
import '../models/current_lesson.dart';
import '../../../core/api/api_client.dart';
import '../models/course.dart';

class CourseRepository {
  CourseRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<Course>> getCourses() async {
    final Response response = await _apiClient.get('/courses');

    final List<dynamic> data = response.data as List<dynamic>;

    return data.map((e) => Course.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Course> getCourseByCode(String code) async {
    final Response response = await _apiClient.get('/courses/$code');

    return Course.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CurrentLesson> getCurrentLesson() async {
    final Response response = await _apiClient.get('/learning/current-lesson');

    return CurrentLesson.fromJson(response.data as Map<String, dynamic>);
  }
}
