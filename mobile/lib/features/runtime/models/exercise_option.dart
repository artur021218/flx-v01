class ExerciseOption {
  const ExerciseOption({
    required this.id,
    required this.exerciseId,
    required this.text,
    required this.isCorrect,
    required this.order,
  });

  final String id;
  final String exerciseId;

  final String text;
  final bool isCorrect;

  final int order;

  factory ExerciseOption.fromJson(Map<String, dynamic> json) {
    return ExerciseOption(
      id: json['id'] as String,
      exerciseId: json['exerciseId'] as String,
      text: json['text'] as String,
      isCorrect: json['isCorrect'] as bool,
      order: (json['order'] ?? 0) as int,
    );
  }
}
