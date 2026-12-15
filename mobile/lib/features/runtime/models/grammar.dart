class Grammar {
  const Grammar({
    required this.id,
    required this.lessonId,
    required this.title,
    required this.explanation,
    required this.order,
    required this.example,
    required this.summary,
  });

  final String id;
  final String lessonId;

  final String title;
  final String explanation;

  final int order;

  final String example;
  final String summary;

  factory Grammar.fromJson(Map<String, dynamic> json) {
    return Grammar(
      id: json['id'] as String,
      lessonId: json['lessonId'] as String,
      title: json['title'] as String,
      explanation: (json['explanation'] ?? '') as String,
      order: (json['order'] ?? 0) as int,
      example: (json['example'] ?? '') as String,
      summary: (json['summary'] ?? '') as String,
    );
  }
}
