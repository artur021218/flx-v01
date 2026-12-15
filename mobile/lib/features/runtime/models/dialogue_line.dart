class DialogueLine {
  const DialogueLine({
    required this.id,
    required this.dialogueId,
    required this.order,
    required this.text,
    required this.translation,
    required this.speaker,
    this.audioUrl,
    this.notes,
    this.phonetic,
  });

  final String id;
  final String dialogueId;
  final int order;
  final String text;
  final String translation;
  final String speaker;

  final String? audioUrl;
  final String? notes;
  final String? phonetic;

  factory DialogueLine.fromJson(Map<String, dynamic> json) {
    return DialogueLine(
      id: json['id'] as String,
      dialogueId: json['dialogueId'] as String,
      order: json['order'] as int,
      text: json['text'] as String,
      translation: (json['translation'] ?? '') as String,
      speaker: json['speaker'] as String,
      audioUrl: json['audioUrl'] as String?,
      notes: json['notes'] as String?,
      phonetic: json['phonetic'] as String?,
    );
  }
}
