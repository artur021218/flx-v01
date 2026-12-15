import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/learning_profile/learning_profile_provider.dart';
import 'package:mobile/features/onboarding/onboarding_provider.dart';
import 'package:mobile/features/onboarding/steps/avatar_selection_step.dart';
import 'package:mobile/features/onboarding/steps/summary_step.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/profile/models/language.dart';
import 'package:mobile/features/profile/providers/languages_provider.dart';
import 'package:mobile/features/profile/repositories/profile_repository.dart';

class _FakeTokenStorage extends TokenStorage {
  @override
  Future<void> clearTokens() async {}
  @override
  Future<String?> getAccessToken() async => null;
  @override
  Future<String?> getRefreshToken() async => null;
  @override
  Future<bool> hasTokens() async => true;
  @override
  Future<void> saveAccessToken(String token) async {}
  @override
  Future<void> saveRefreshToken(String token) async {}
}

/// Impede o `SummaryStep` de disparar HTTP real (GET /profile/learning) no teste.
class _NoopLearningProfileNotifier extends LearningProfileNotifier {
  _NoopLearningProfileNotifier() : super(ApiClient(_FakeTokenStorage()));

  @override
  Future<void> load() async {
    state = const LearningProfileState(status: LearningProfileStatus.idle);
  }
}

void main() {
  Future<void> pumpStep(
    WidgetTester tester,
    Widget step, {
    required double height,
    double width = 320,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(home: Scaffold(body: step)),
      ),
    );
    await tester.pump();
  }

  testWidgets('avatar step fits the available onboarding height', (
    tester,
  ) async {
    await pumpStep(
      tester,
      const AvatarSelectionStep(),
      width: 768,
      height: 568,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Personalize seu avatar'), findsOneWidget);
    expect(find.text('Avatar'), findsOneWidget);
  });

  testWidgets('avatar options fit a narrow mobile viewport', (tester) async {
    await pumpStep(tester, const AvatarSelectionStep(), height: 568);

    expect(tester.takeException(), isNull);
  });

  testWidgets('summary step fits the available onboarding height', (
    tester,
  ) async {
    await pumpStep(
      tester,
      ProviderScope(
        overrides: [
          onboardingProvider.overrideWith((ref) {
            final notifier = OnboardingNotifier(
              ProfileRepository(ApiClient(_FakeTokenStorage())),
            );
            notifier.setNativeLanguage('Português');
            notifier.setTargetLanguage('Inglês');
            notifier.setObjective('Avançar na carreira e no trabalho');
            notifier.setLevel('Intermediário');
            notifier.setInterests(['Tecnologia', 'Negócios']);
            notifier.setAvailability('10 a 20 minutos');
            notifier.setAvatar('avatar_f1.png');
            return notifier;
          }),
          learningProfileProvider.overrideWith(
            (ref) => _NoopLearningProfileNotifier(),
          ),
          languagesProvider.overrideWith(
            (ref) async => const <LanguageModel>[],
          ),
        ],
        child: const SummaryStep(),
      ),
      width: 768,
      height: 632,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Revise suas escolhas'), findsOneWidget);
    expect(find.textContaining('Tempo diário'), findsOneWidget);
  });
}
