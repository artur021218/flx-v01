import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/learning_profile/learning_profile_provider.dart';
import 'package:mobile/features/onboarding/ready_screen.dart';
import 'package:mobile/features/speech/screens/mic_test_screen.dart';

class _Storage extends TokenStorage {
  @override
  Future<void> clearTokens() async {}
  @override
  Future<String?> getAccessToken() async => null;
  @override
  Future<String?> getRefreshToken() async => null;
  @override
  Future<bool> hasTokens() async => false;
  @override
  Future<void> saveAccessToken(String token) async {}
  @override
  Future<void> saveRefreshToken(String token) async {}
}

class _FakeLearningNotifier extends LearningProfileNotifier {
  _FakeLearningNotifier() : super(ApiClient(_Storage())) {
    state = const LearningProfileState(
      status: LearningProfileStatus.success,
      learningStyle: 'visual',
      interactionStyle: 'active',
      feedbackStyle: 'encouraging',
    );
  }
}

void main() {
  // InkRipple evita o splash InkSparkle (asset ausente no test bundle).
  final theme = ThemeData(splashFactory: InkRipple.splashFactory);

  group('MicTestScreen (iniciar teste + detecção por amplitude)', () {
    Future<void> pumpMic(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(home: const MicTestScreen(), theme: theme),
        ),
      );
    }

    testWidgets('estado inicial pede para iniciar o teste', (tester) async {
      await pumpMic(tester);

      expect(find.text('Teste de microfone'), findsNWidgets(2));
      expect(find.text('Toque no microfone para começar'), findsOneWidget);
      expect(find.byIcon(Icons.mic), findsOneWidget);
    });

    test('microphoneHeard decide pelo limiar de amplitude', () {
      expect(microphoneHeard(0.0), isFalse);
      expect(microphoneHeard(0.04), isFalse);
      expect(microphoneHeard(0.05), isFalse);
      expect(microphoneHeard(0.3), isTrue);
    });
  });

  group('ReadyScreen (resumo real)', () {
    testWidgets('mostra dados salvos do Learning Profile', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learningProfileProvider.overrideWith(
              (ref) => _FakeLearningNotifier(),
            ),
          ],
          child: MaterialApp(home: const ReadyScreen(), theme: theme),
        ),
      );

      expect(find.text('Tudo pronto! 🎉'), findsOneWidget);
      expect(find.text('Com imagens e vídeos'), findsOneWidget);
      expect(find.text('Gosto de participar'), findsOneWidget);
      expect(find.text('Incentivo e motivação'), findsOneWidget);
    });
  });
}