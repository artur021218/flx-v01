import 'assessment.dart';
import 'dialogue.dart';
import 'exercise.dart';
import 'grammar.dart';
import 'vocabulary.dart';

class RuntimeLesson {
  const RuntimeLesson({
    required this.id,
    required this.title,
    required this.description,
    required this.dialogues,
    required this.vocabulary,
    required this.grammar,
    required this.exercises,
    required this.assessments,
  });

  final String id;
  final String title;
  final String description;

  final List<Dialogue> dialogues;
  final List<Vocabulary> vocabulary;
  final List<Grammar> grammar;
  final List<Exercise> exercises;
  final List<Assessment> assessments;

  factory RuntimeLesson.fromJson(Map<String, dynamic> json) {
    final lesson = json['lesson'] as Map<String, dynamic>;

    return RuntimeLesson(
      id: lesson['id'] as String,
      title: lesson['title'] as String,
      description: (lesson['description'] ?? '') as String,

      dialogues: (json['dialogues'] as List<dynamic>? ?? [])
          .map((e) => Dialogue.fromJson(e as Map<String, dynamic>))
          .toList(),

      vocabulary: (json['vocabulary'] as List<dynamic>? ?? [])
          .map((e) => Vocabulary.fromJson(e as Map<String, dynamic>))
          .toList(),

      grammar: (json['grammar'] as List<dynamic>? ?? [])
          .map((e) => Grammar.fromJson(e as Map<String, dynamic>))
          .toList(),

      exercises: (json['exercises'] as List<dynamic>? ?? [])
          .map((e) => Exercise.fromJson(e as Map<String, dynamic>))
          .toList(),

      assessments: (json['assessments'] as List<dynamic>? ?? [])
          .map((e) => Assessment.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
