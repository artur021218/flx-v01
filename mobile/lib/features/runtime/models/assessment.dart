class Assessment {
  const Assessment({
    required this.id,
    required this.lessonId,
    required this.title,
    required this.description,
    required this.passingScore,
    required this.maxAttempts,
    required this.timeLimitSeconds,
    required this.published,
  });

  final String id;
  final String lessonId;

  final String title;
  final String description;

  final int passingScore;
  final int maxAttempts;
  final int timeLimitSeconds;

  final bool published;

  factory Assessment.fromJson(Map<String, dynamic> json) {
    return Assessment(
      id: json['id'] as String,
      lessonId: json['lessonId'] as String,
      title: json['title'] as String,
      description: (json['description'] ?? '') as String,
      passingScore: (json['passingScore'] ?? 0) as int,
      maxAttempts: (json['maxAttempts'] ?? 0) as int,
      timeLimitSeconds: (json['timeLimitSeconds'] ?? 0) as int,
      published: (json['published'] ?? false) as bool,
    );
  }
}
