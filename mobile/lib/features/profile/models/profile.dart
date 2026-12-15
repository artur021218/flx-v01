class ProfileModel {
  const ProfileModel({
    required this.userId,
    this.firstName,
    this.lastName,
    required this.language,
    this.currentCourseId,
    this.timeZone,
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
    this.onboardingCompleted = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String userId;
  final String? firstName;
  final String? lastName;
  final String language;
  final String? currentCourseId;
  final String? timeZone;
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
  final bool onboardingCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      userId: json['userId'] as String,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      language: json['language'] as String,
      currentCourseId: json['currentCourseId'] as String?,
      timeZone: json['timeZone'] as String?,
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
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'firstName': firstName,
    'lastName': lastName,
    'language': language,
    'currentCourseId': currentCourseId,
    'timeZone': timeZone,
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
    'onboardingCompleted': onboardingCompleted,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}

/// Compatibility alias for existing Profile consumers.
typedef Profile = ProfileModel;

class ProfileUpdate {
  const ProfileUpdate({this.firstName, this.lastName, this.timeZone});

  final String? firstName;
  final String? lastName;
  final String? timeZone;

  Map<String, dynamic> toJson() => {
    if (firstName != null) 'firstName': firstName,
    if (lastName != null) 'lastName': lastName,
    if (timeZone != null) 'timeZone': timeZone,
  };
}
