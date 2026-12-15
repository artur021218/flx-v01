class GrammarRule {
  final String id;
  final String title;
  final String? description;
  final String? example;
  final String? notes;
  final int order;

  const GrammarRule({
    required this.id,
    required this.title,
    this.description,
    this.example,
    this.notes,
    required this.order,
  });

  factory GrammarRule.fromJson(Map<String, dynamic> json) {
    return GrammarRule(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'],
      example: json['example'],
      notes: json['notes'],
      order: json['order'] ?? 0,
    );
  }
}
