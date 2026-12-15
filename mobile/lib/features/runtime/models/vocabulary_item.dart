class VocabularyItem {
  final String id;
  final String word;
  final String? translation;
  final String? phonetic;
  final String? example;
  final int order;

  const VocabularyItem({
    required this.id,
    required this.word,
    this.translation,
    this.phonetic,
    this.example,
    required this.order,
  });

  factory VocabularyItem.fromJson(Map<String, dynamic> json) {
    return VocabularyItem(
      id: json['id'],
      word: json['word'] ?? '',
      translation: json['translation'],
      phonetic: json['phonetic'],
      example: json['example'],
      order: json['order'] ?? 0,
    );
  }
}
