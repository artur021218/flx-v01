class LessonRuntime {
  final Map<String, dynamic> data;

  const LessonRuntime({required this.data});

  factory LessonRuntime.fromJson(Map<String, dynamic> json) {
    return LessonRuntime(data: json);
  }
}
