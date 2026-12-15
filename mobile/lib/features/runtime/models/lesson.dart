class Lesson {
  final String id;
  final String title;
  final String? description;
  final int order;

  const Lesson({
    required this.id,
    required this.title,
    this.description,
    required this.order,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      order: json['order'] ?? 0,
    );
  }
}
