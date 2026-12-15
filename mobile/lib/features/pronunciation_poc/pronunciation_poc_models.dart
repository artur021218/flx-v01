/// Modelos do POC de Pronunciation Assessment (isolado — fora do Gold Path).
/// A resposta normalizada vem do backend (/poc/pronunciation/assess).
/// `rawResponse` NUNCA é enviado à UI (uso diagnóstico de tooling).
library;

class PocPhrase {
  const PocPhrase({
    required this.id,
    required this.text,
    required this.domain,
    required this.cefrLevel,
  });

  final String id;
  final String text;
  final String domain;
  final String cefrLevel;

  factory PocPhrase.fromJson(Map<String, dynamic> json) {
    return PocPhrase(
      id: json['id'] as String,
      text: json['text'] as String,
      domain: json['domain'] as String,
      cefrLevel: json['cefrLevel'] as String? ?? '',
    );
  }
}

class PocEngineInfo {
  const PocEngineInfo({required this.id, required this.configured});

  final String id;
  final bool configured;

  factory PocEngineInfo.fromJson(Map<String, dynamic> json) {
    return PocEngineInfo(
      id: json['id'] as String,
      configured: json['configured'] as bool? ?? false,
    );
  }
}

class PocWord {
  const PocWord({this.word = '', this.score, this.errorType});

  final String word;
  final double? score;
  final String? errorType;

  factory PocWord.fromJson(Map<String, dynamic> json) {
    return PocWord(
      word: json['word'] as String? ?? '',
      score: (json['score'] as num?)?.toDouble(),
      errorType: json['errorType'] as String?,
    );
  }
}

class PocPhoneme {
  const PocPhoneme({this.phoneme = '', this.score, this.errorType, this.word});

  final String phoneme;
  final double? score;
  final String? errorType;
  final String? word;

  factory PocPhoneme.fromJson(Map<String, dynamic> json) {
    return PocPhoneme(
      phoneme: json['phoneme'] as String? ?? '',
      score: (json['score'] as num?)?.toDouble(),
      errorType: json['errorType'] as String?,
      word: json['word'] as String?,
    );
  }
}

class PocError {
  const PocError({this.errorType = '', this.word, this.phoneme, this.message});

  final String errorType;
  final String? word;
  final String? phoneme;
  final String? message;

  factory PocError.fromJson(Map<String, dynamic> json) {
    return PocError(
      errorType: json['errorType'] as String? ?? '',
      word: json['word'] as String?,
      phoneme: json['phoneme'] as String?,
      message: json['message'] as String?,
    );
  }
}

class PocResult {
  const PocResult({
    required this.engine,
    this.engineVersion,
    required this.referenceText,
    required this.language,
    required this.variant,
    this.overallScore,
    this.pronunciationScore,
    this.fluencyScore,
    this.completenessScore,
    this.words = const [],
    this.phonemes = const [],
    this.errors = const [],
    this.latencyMs = 0,
  });

  final String engine;
  final String? engineVersion;
  final String referenceText;
  final String language;
  final String variant;
  final double? overallScore;
  final double? pronunciationScore;
  final double? fluencyScore;
  final double? completenessScore;
  final List<PocWord> words;
  final List<PocPhoneme> phonemes;
  final List<PocError> errors;
  final int latencyMs;

  factory PocResult.fromJson(Map<String, dynamic> json) {
    return PocResult(
      engine: json['engine'] as String? ?? '',
      engineVersion: json['engineVersion'] as String?,
      referenceText: json['referenceText'] as String? ?? '',
      language: json['language'] as String? ?? 'en',
      variant: json['variant'] as String? ?? '',
      overallScore: (json['overallScore'] as num?)?.toDouble(),
      pronunciationScore: (json['pronunciationScore'] as num?)?.toDouble(),
      fluencyScore: (json['fluencyScore'] as num?)?.toDouble(),
      completenessScore: (json['completenessScore'] as num?)?.toDouble(),
      words: (json['wordResults'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PocWord.fromJson)
          .toList(),
      phonemes: (json['phonemeResults'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PocPhoneme.fromJson)
          .toList(),
      errors: (json['errors'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PocError.fromJson)
          .toList(),
      latencyMs: json['latencyMs'] as int? ?? 0,
    );
  }
}
