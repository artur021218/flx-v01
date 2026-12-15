class Vocabulary {
  const Vocabulary({
    required this.id,
    required this.lessonId,
    required this.word,
    required this.translation,
    required this.order,
    required this.partOfSpeech,
    required this.difficulty,
    required this.example,
    this.phonetic,
  });

  final String id;
  final String lessonId;

  final String word;
  final String translation;

  final int order;

  final String partOfSpeech;
  final String difficulty;

  final String example;

  final String? phonetic;

  factory Vocabulary.fromJson(Map<String, dynamic> json) {
    return Vocabulary(
      id: json['id'] as String,
      lessonId: json['lessonId'] as String,
      word: json['word'] as String,
      translation: (json['translation'] ?? '') as String,
      phonetic: json['phonetic'] as String?,
      partOfSpeech: (json['partOfSpeech'] ?? '') as String,
      difficulty: (json['difficulty'] ?? '') as String,
      example: (json['example'] ?? '') as String,
      order: (json['order'] ?? 0) as int,
    );
  }
}
