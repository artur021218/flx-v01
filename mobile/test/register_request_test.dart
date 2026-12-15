import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/features/auth/domain/register_request.dart';

void main() {
  test('RegisterRequest serializa birthday/gender no payload', () {
    const request = RegisterRequest(
      email: 'ana@flylang.dev',
      password: 'TestPass123!',
      firstName: 'Ana',
      lastName: 'Silva',
      birthday: '2010-05-05',
      gender: 'female',
    );

    expect(request.toJson(), {
      'email': 'ana@flylang.dev',
      'password': 'TestPass123!',
      'firstName': 'Ana',
      'lastName': 'Silva',
      'birthday': '2010-05-05',
      'gender': 'female',
    });
  });
}