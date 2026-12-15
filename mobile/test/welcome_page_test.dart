import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/onboarding/welcome_page.dart';
import 'package:mobile/features/profile/models/profile.dart';
import 'package:mobile/features/profile/providers/profile_provider.dart';
import 'package:mobile/features/profile/repositories/profile_repository.dart';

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

class _Repository extends ProfileRepository {
  _Repository() : super(ApiClient(_Storage()));
}

class _FakeProfileNotifier extends ProfileNotifier {
  _FakeProfileNotifier(bool completed) : super(_Repository()) {
    state = ProfileState(
      status: ProfileStatus.loaded,
      data: ProfileModel(
        userId: 'u1',
        language: 'pt',
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        onboardingCompleted: completed,
      ),
    );
  }

  @override
  Future<void> load() async {}
}

void main() {
  // InkRipple evita o splash InkSparkle (asset ausente no test bundle).
  final theme = ThemeData(splashFactory: InkRipple.splashFactory);

  Future<void> pumpWelcome(WidgetTester tester, bool completed) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileNotifierProvider.overrideWith(
            (ref) => _FakeProfileNotifier(completed),
          ),
        ],
        child: MaterialApp(home: const WelcomePage(), theme: theme),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Welcome contextual (fonte de verdade: /profile/me)', () {
    testWidgets('conta nova: CTA Começar e NÃO existe "Pular onboarding"', (
      tester,
    ) async {
      await pumpWelcome(tester, false);

      expect(find.widgetWithText(FilledButton, 'Começar'), findsOneWidget);
      expect(find.text('Pular onboarding'), findsNothing);
    });

    testWidgets(
      'conta existente com onboarding completo: "Vamos aprender más!" '
      'sem Começar e sem "Pular onboarding"',
      (tester) async {
        await pumpWelcome(tester, true);

        expect(
          find.widgetWithText(FilledButton, 'Vamos aprender mais!'),
          findsOneWidget,
        );
        expect(find.widgetWithText(FilledButton, 'Começar'), findsNothing);
        expect(find.text('Pular onboarding'), findsNothing);
      },
    );
  });
}
