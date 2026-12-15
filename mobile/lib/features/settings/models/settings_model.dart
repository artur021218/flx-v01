class SettingsModel {
  const SettingsModel({
    this.userId,
    this.notificationsEnabled,
    this.theme,
    this.voiceSpeed,
    this.microphoneEnabled,
    this.speakerEnabled,
    this.updatedAt,
  });

  final String? userId;
  final bool? notificationsEnabled;
  final String? theme;
  final double? voiceSpeed;
  final bool? microphoneEnabled;
  final bool? speakerEnabled;
  final DateTime? updatedAt;

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      userId: json['userId'] as String?,
      notificationsEnabled: json['notificationsEnabled'] as bool?,
      theme: json['theme'] as String?,
      voiceSpeed: (json['voiceSpeed'] as num?)?.toDouble(),
      microphoneEnabled: json['microphoneEnabled'] as bool?,
      speakerEnabled: json['speakerEnabled'] as bool?,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.tryParse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        if (userId != null) 'userId': userId,
        if (notificationsEnabled != null)
          'notificationsEnabled': notificationsEnabled,
        if (theme != null) 'theme': theme,
        if (voiceSpeed != null) 'voiceSpeed': voiceSpeed,
        if (microphoneEnabled != null)
          'microphoneEnabled': microphoneEnabled,
        if (speakerEnabled != null) 'speakerEnabled': speakerEnabled,
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      };
}

/// Payload restrito do `PUT /profile/preferences`.
///
/// Serializa APENAS os campos autorizados e preenchidos (o backend usa
/// `forbidNonWhitelisted: true` — campos não suportados causam 400).
/// `userId`/`updatedAt` são gerenciados pelo servidor e NUNCA enviados.
class SettingsUpdate {
  const SettingsUpdate({
    this.notificationsEnabled,
    this.theme,
    this.voiceSpeed,
    this.microphoneEnabled,
    this.speakerEnabled,
  });

  final bool? notificationsEnabled;
  final String? theme;
  final double? voiceSpeed;
  final bool? microphoneEnabled;
  final bool? speakerEnabled;

  Map<String, dynamic> toJson() => {
        if (notificationsEnabled != null)
          'notificationsEnabled': notificationsEnabled,
        if (theme != null) 'theme': theme,
        if (voiceSpeed != null) 'voiceSpeed': voiceSpeed,
        if (microphoneEnabled != null)
          'microphoneEnabled': microphoneEnabled,
        if (speakerEnabled != null) 'speakerEnabled': speakerEnabled,
      };
}