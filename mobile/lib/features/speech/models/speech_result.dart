class SpeechResult {
  final String text;
  final double confidence;
  final double duration;

  const SpeechResult({
    required this.text,
    required this.confidence,
    required this.duration,
  });

  factory SpeechResult.fromJson(
    Map<String, dynamic> json,
  ) {
    return SpeechResult(
      text: json['text'] as String,
      confidence:
          (json['confidence'] as num).toDouble(),
      duration:
          (json['duration'] as num).toDouble(),
    );
  }
}