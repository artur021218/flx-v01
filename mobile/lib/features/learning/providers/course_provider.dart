import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/current_lesson.dart';
import '../../../core/providers/core_providers.dart';
import '../models/course.dart';
import '../repositories/course_repository.dart';

final courseRepositoryProvider = Provider<CourseRepository>((ref) {
  return CourseRepository(ref.read(apiClientProvider));
});

final coursesProvider = FutureProvider<List<Course>>((ref) async {
  return ref.read(courseRepositoryProvider).getCourses();
});

final courseProvider = FutureProvider.family<Course, String>((ref, code) async {
  return ref.read(courseRepositoryProvider).getCourseByCode(code);
});

final currentLessonProvider = FutureProvider<CurrentLesson>((ref) async {
  return ref.read(courseRepositoryProvider).getCurrentLesson();
});
