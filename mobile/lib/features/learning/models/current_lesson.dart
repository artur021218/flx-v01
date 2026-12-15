class CurrentLesson {
  final String lessonId;
  final String title;
  final int unitNumber;
  final int lessonNumber;
  final String courseCode;

  const CurrentLesson({
    required this.lessonId,
    required this.title,
    required this.unitNumber,
    required this.lessonNumber,
    required this.courseCode,
  });

  factory CurrentLesson.fromJson(Map<String, dynamic> json) {
    return CurrentLesson(
      lessonId: json['lessonId'] as String,
      title: json['title'] as String,
      unitNumber: json['unitNumber'] as int,
      lessonNumber: json['lessonNumber'] as int,
      courseCode: json['courseCode'] as String,
    );
  }
}
