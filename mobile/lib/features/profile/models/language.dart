/// Variante de um idioma (ex: `pt-BR`). `isDefault` marca a variante padrão
/// usada como fallback para usuários antigos sem variante.
class LanguageVariantModel {
  const LanguageVariantModel({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.isDefault,
  });

  final String code;
  final String name;
  final String nativeName;
  final bool isDefault;

  factory LanguageVariantModel.fromJson(Map<String, dynamic> json) {
    return LanguageVariantModel(
      code: json['code'] as String,
      name: json['name'] as String? ?? '',
      nativeName: json['nativeName'] as String? ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}

/// Idioma do catálogo (`fl_language`), com suas variantes.
class LanguageModel {
  const LanguageModel({
    required this.code,
    required this.name,
    required this.nativeName,
    this.variants = const [],
  });

  final String code;
  final String name;
  final String nativeName;
  final List<LanguageVariantModel> variants;

  factory LanguageModel.fromJson(Map<String, dynamic> json) {
    return LanguageModel(
      code: json['code'] as String,
      name: json['name'] as String? ?? '',
      nativeName: json['nativeName'] as String? ?? '',
      variants: (json['variants'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(LanguageVariantModel.fromJson)
          .toList(growable: false),
    );
  }

  /// Variante padrão do idioma (primeira `isDefault`, senão a primeira listada).
  LanguageVariantModel? get defaultVariant {
    if (variants.isEmpty) return null;
    for (final variant in variants) {
      if (variant.isDefault) return variant;
    }
    return variants.first;
  }

  /// Casa um valor salvo (código, `name` ou `nativeName`) com este idioma.
  bool matches(String value) {
    final normalized = value.trim().toLowerCase();
    return code.toLowerCase() == normalized ||
        name.toLowerCase() == normalized ||
        nativeName.toLowerCase() == normalized;
  }
}
