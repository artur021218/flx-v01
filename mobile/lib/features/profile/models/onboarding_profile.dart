class OnboardingProfile {
  const OnboardingProfile({
    this.nativeLanguage,
    this.nativeVariant,
    this.targetLanguage,
    this.targetVariant,
    this.goal,
    this.dailyMinutes,
    this.proficiencyLevel,
    this.interests = const [],
    this.avatarUrl,
    this.avatarBackgroundColor,
    this.country,
    this.timeZone,
  });

  final String? nativeLanguage;
  final String? nativeVariant;
  final String? targetLanguage;
  final String? targetVariant;
  final String? goal;
  final int? dailyMinutes;
  final String? proficiencyLevel;
  final List<String> interests;
  final String? avatarUrl;
  final String? avatarBackgroundColor;
  final String? country;
  final String? timeZone;

  factory OnboardingProfile.fromJson(Map<String, dynamic> json) {
    return OnboardingProfile(
      nativeLanguage: json['nativeLanguage'] as String?,
      nativeVariant: json['nativeVariant'] as String?,
      targetLanguage: json['targetLanguage'] as String?,
      targetVariant: json['targetVariant'] as String?,
      goal: json['goal'] as String?,
      dailyMinutes: (json['dailyMinutes'] as num?)?.toInt(),
      proficiencyLevel: json['proficiencyLevel'] as String?,
      interests: (json['interests'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
      avatarUrl: json['avatarUrl'] as String?,
      avatarBackgroundColor: json['avatarBackgroundColor'] as String?,
      country: json['country'] as String?,
      timeZone: (json['timezone'] ?? json['timeZone']) as String?,
    );
  }
}

class OnboardingSubmission {
  const OnboardingSubmission({
    required this.nativeLanguage,
    this.nativeVariant,
    required this.targetLanguage,
    this.targetVariant,
    required this.goal,
    required this.dailyMinutes,
    required this.proficiencyLevel,
    required this.interests,
    required this.avatarUrl,
    required this.avatarBackgroundColor,
    required this.country,
    required this.timeZone,
  });

  final String nativeLanguage;
  final String? nativeVariant;
  final String targetLanguage;
  final String? targetVariant;
  final String goal;
  final int dailyMinutes;
  final String proficiencyLevel;
  final List<String> interests;
  final String avatarUrl;
  final String avatarBackgroundColor;
  final String country;
  final String timeZone;

  Map<String, dynamic> toJson() => {
    'nativeLanguage': nativeLanguage,
    'nativeVariant': nativeVariant,
    'targetLanguage': targetLanguage,
    'targetVariant': targetVariant,
    'goal': goal,
    'dailyMinutes': dailyMinutes,
    'proficiencyLevel': proficiencyLevel,
    'interests': interests,
    'avatarUrl': avatarUrl,
    'avatarBackgroundColor': avatarBackgroundColor,
    'country': country,
    'timezone': timeZone,
  };
}
