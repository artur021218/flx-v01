class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.birthday,
    this.gender,
    required this.isActive,
    required this.isEmailVerified,
    required this.createdAt,
  });

  final String id;
  final String email;
  final String? firstName;
  final String? lastName;

  /// Data de nascimento em `YYYY-MM-DD` (quando o backend a devolve).
  final String? birthday;

  /// Valores canônicos: male | female | other.
  final String? gender;

  final bool isActive;
  final bool isEmailVerified;
  final DateTime createdAt;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      birthday: json['birthday'] as String?,
      gender: json['gender'] as String?,
      isActive: json['isActive'] as bool,
      isEmailVerified: json['isEmailVerified'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'birthday': birthday,
      'gender': gender,
      'isActive': isActive,
      'isEmailVerified': isEmailVerified,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
