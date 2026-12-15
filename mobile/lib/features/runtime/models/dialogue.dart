import 'dialogue_line.dart';

class Dialogue {
  const Dialogue({
    required this.id,
    required this.lessonId,
    required this.title,
    required this.description,
    required this.order,
    required this.estimatedMinutes,
    required this.scenario,
    required this.lines,
  });

  final String id;
  final String lessonId;

  final String title;
  final String description;

  final int order;
  final int estimatedMinutes;

  final String scenario;

  final List<DialogueLine> lines;

  factory Dialogue.fromJson(Map<String, dynamic> json) {
    return Dialogue(
      id: json['id'] as String,
      lessonId: json['lessonId'] as String,
      title: json['title'] as String,
      description: (json['description'] ?? '') as String,
      order: json['order'] as int,
      estimatedMinutes: (json['estimatedMinutes'] ?? 0) as int,
      scenario: (json['scenario'] ?? '') as String,
      lines: (json['lines'] as List<dynamic>)
          .map((e) => DialogueLine.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
