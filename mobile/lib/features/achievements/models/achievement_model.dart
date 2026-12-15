/// DTO do payload real de `GET /achievements`.
///
/// Backend atual envia `unlocked`; `isUnlocked` também é aceito para manter
/// compatibilidade com a forma expandida do contrato. Nenhum dado local é
/// criado quando API falha.
class AchievementModel {
  final String id;
  final String? code;
  final String title;
  final String description;
  final String? icon;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final double progress;

  const AchievementModel({
    required this.id,
    this.code,
    required this.title,
    required this.description,
    this.icon,
    required this.isUnlocked,
    this.unlockedAt,
    required this.progress,
  });

  factory AchievementModel.fromJson(Map<String, dynamic> json) {
    final unlockedAtValue = json['unlockedAt'];

    return AchievementModel(
      id: _requiredString(json, 'id'),
      code: _optionalString(json['code']),
      title: _requiredString(json, 'title'),
      description: _requiredString(json, 'description'),
      icon: _optionalString(json['icon']),
      isUnlocked:
          _readBool(json['isUnlocked']) ?? _readBool(json['unlocked']) ?? false,
      unlockedAt: unlockedAtValue is String
          ? DateTime.tryParse(unlockedAtValue)
          : null,
      progress: ((json['progress'] as num?)?.toDouble() ?? 0).clamp(0, 100),
    );
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String && value.isNotEmpty) return value;
    throw FormatException('Achievement field "$key" is required');
  }

  static String? _optionalString(Object? value) =>
      value is String ? value : null;

  static bool? _readBool(Object? value) => value is bool ? value : null;
}
