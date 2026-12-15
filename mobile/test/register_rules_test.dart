import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/features/auth/domain/registration_rules.dart';

void main() {
  group('calculateAge', () {
    final asOf = DateTime(2026, 8, 16);

    test('exato 5 anos (mesmo dia)', () {
      expect(calculateAge(DateTime(2021, 8, 16), asOf: asOf), 5);
    });

    test('dia antes do 5º aniversário => 4', () {
      expect(calculateAge(DateTime(2021, 8, 17), asOf: asOf), 4);
    });

    test('exato 99 anos', () {
      expect(calculateAge(DateTime(1927, 8, 16), asOf: asOf), 99);
    });

    test('100 anos', () {
      expect(calculateAge(DateTime(1926, 8, 16), asOf: asOf), 100);
    });

    test('data futura => negativo', () {
      expect(calculateAge(DateTime(2027, 8, 16), asOf: asOf), -1);
    });
  });

  group('validateBirthDate', () {
    final asOf = DateTime(2026, 8, 16);

    test('nulo => obrigatória', () {
      expect(
        validateBirthDate(birthDate: null, asOf: asOf),
        regBirthDateRequiredMessage,
      );
    });

    test('5 anos => válido', () {
      expect(
        validateBirthDate(birthDate: DateTime(2021, 8, 16), asOf: asOf),
        isNull,
      );
    });

    test('4 anos => mensagem de mínimo', () {
      expect(
        validateBirthDate(birthDate: DateTime(2021, 8, 17), asOf: asOf),
        regBirthDateMinimumAgeMessage,
      );
    });

    test('99 anos => válido', () {
      expect(
        validateBirthDate(birthDate: DateTime(1927, 8, 16), asOf: asOf),
        isNull,
      );
    });

    test('100 anos => mensagem de máximo', () {
      expect(
        validateBirthDate(birthDate: DateTime(1926, 8, 16), asOf: asOf),
        regBirthDateMaximumAgeMessage,
      );
    });

    test('data futura => mensagem própria', () {
      expect(
        validateBirthDate(birthDate: DateTime(2027, 8, 16), asOf: asOf),
        regBirthDateFutureMessage,
      );
    });
  });

  test('formatBirthDateIso produz YYYY-MM-DD', () {
    expect(formatBirthDateIso(DateTime(2021, 3, 5)), '2021-03-05');
    expect(formatBirthDateIso(DateTime(2026, 12, 31)), '2026-12-31');
  });

  test('formatBirthDateBr produz DD/MM/AAAA', () {
    expect(formatBirthDateBr(DateTime(2021, 3, 5)), '05/03/2021');
  });
}