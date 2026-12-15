import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/utils/learning_duration_formatter.dart';

void main() {
  group('formatLearningDuration', () {
    test('zero segundos -> 0s (texto válido, nunca vazio)', () {
      expect(formatLearningDuration(0), '0s');
      expect(formatLearningDuration(-5), '0s');
    });

    test('segundos puros < 1min -> Ns', () {
      expect(formatLearningDuration(42), '42s');
      expect(formatLearningDuration(7), '7s');
    });

    test('minutos com segundos -> "Mm Ss"', () {
      expect(formatLearningDuration(65), '1m 05s');
      expect(formatLearningDuration(690), '11m 30s');
    });

    test('horas -> "Hh MMm"', () {
      expect(formatLearningDuration(3600), '1h 00m');
      expect(formatLearningDuration(3600 + 300), '1h 05m');
    });

    test('grandes valores não estouram', () {
      expect(formatLearningDuration(3600), '1h 00m');
      expect(formatLearningDuration(7200 + 45 + 9), '2h 00m');
    });
  });
}