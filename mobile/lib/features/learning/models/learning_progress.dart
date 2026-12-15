class LearningProgress {
  final String id;
  final String userId;
  final String lessonId;

  final String status;

  final int progress;

  final int? currentDialogue;
  final int? currentExercise;

  final DateTime? startedAt;
  final DateTime? completedAt;

  final DateTime createdAt;
  final DateTime updatedAt;

  const LearningProgress({
    required this.id,
    required this.userId,
    required this.lessonId,
    required this.status,
    required this.progress,
    this.currentDialogue,
    this.currentExercise,
    this.startedAt,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LearningProgress.fromJson(Map<String, dynamic> json) {
    return LearningProgress(
      id: json['id'],
      userId: json['userId'],
      lessonId: json['lessonId'],

      status: json['status'],

      progress: json['progress'] ?? 0,

      currentDialogue: json['currentDialogue'],
      currentExercise: json['currentExercise'],

      startedAt: json['startedAt'] != null
          ? DateTime.parse(json['startedAt'])
          : null,

      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,

      createdAt: DateTime.parse(json['createdAt']),

      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
