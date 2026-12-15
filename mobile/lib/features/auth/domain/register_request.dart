class RegisterRequest {
  const RegisterRequest({
    required this.email,
    required this.password,
    this.firstName,
    this.lastName,
    required this.birthday,
    required this.gender,
  });

  final String email;
  final String password;
  final String? firstName;
  final String? lastName;

  /// Data de nascimento em `YYYY-MM-DD`.
  final String birthday;

  /// Valores canônicos: male | female | other.
  final String gender;

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
      'birthday': birthday,
      'gender': gender,
    };
  }
}
