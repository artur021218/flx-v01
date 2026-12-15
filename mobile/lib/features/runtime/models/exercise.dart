import 'exercise_option.dart';

class Exercise {
  const Exercise({
    required this.id,
    required this.lessonId,
    required this.type,
    required this.question,
    required this.instruction,
    required this.difficulty,
    required this.order,
    required this.options,
  });

  final String id;
  final String lessonId;

  final String type;
  final String question;
  final String instruction;

  /// Backend envia int
  final int difficulty;

  final int order;

  final List<ExerciseOption> options;

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String,
      lessonId: json['lessonId'] as String,
      type: json['type'] as String,
      question: json['question'] as String,
      instruction: (json['instruction'] ?? '') as String,
      difficulty: (json['difficulty'] ?? 0) as int,
      order: (json['order'] ?? 0) as int,
      options: (json['options'] as List<dynamic>? ?? [])
          .map((e) => ExerciseOption.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
