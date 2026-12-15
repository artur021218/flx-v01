class Course {
  const Course({
    required this.id,
    required this.code,
    required this.languageId,
    required this.level,
    required this.version,
    required this.title,
    required this.description,
    required this.isDefault,
    required this.isPublished,
  });

  final String id;
  final String code;
  final String languageId;
  final String level;
  final int version;
  final String title;
  final String description;
  final bool isDefault;
  final bool isPublished;

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      code: json['code'] as String,
      languageId: json['languageId'] as String,
      level: json['level'] as String,
      version: json['version'] as int,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      isDefault: json['isDefault'] as bool,
      isPublished: json['isPublished'] as bool,
    );
  }
}
