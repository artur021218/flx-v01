import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/learning_profile/learning_profile_provider.dart';
import 'package:mobile/features/onboarding/onboarding_provider.dart';
import 'package:mobile/features/onboarding/steps/interests_step.dart';
import 'package:mobile/features/onboarding/steps/language_variant_step.dart';
import 'package:mobile/features/onboarding/steps/summary_step.dart';
import 'package:mobile/features/profile/models/language.dart';
import 'package:mobile/features/profile/models/onboarding_profile.dart';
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

/// Impede o `SummaryStep` de disparar HTTP real (GET /profile/learning) no
/// teste — evita timer pendente do Dio (invariante do flutter_test).
class _NoopLearningProfileNotifier extends LearningProfileNotifier {
  _NoopLearningProfileNotifier() : super(ApiClient(_FakeTokenStorage()));

  @override
  Future<void> load() async {
    state = const LearningProfileState(status: LearningProfileStatus.idle);
  }
}

class _FakeProfileRepository extends ProfileRepository {
  _FakeProfileRepository({required this.profile, this.saveError})
    : super(ApiClient(_FakeTokenStorage()));

  final OnboardingProfile profile;
  final Object? saveError;
  final Completer<void> saveCompleter = Completer<void>();
  OnboardingSubmission? submitted;
  int saveCalls = 0;
  bool holdSave = false;

  @override
  Future<OnboardingProfile> getOnboarding() async => profile;

  @override
  Future<void> saveOnboarding(OnboardingSubmission submission) async {
    saveCalls++;
    submitted = submission;
    if (saveError != null) throw saveError!;
    if (holdSave) await saveCompleter.future;
  }
}

const _savedProfile = OnboardingProfile(
  nativeLanguage: 'Português',
  nativeVariant: 'pt-STD',
  targetLanguage: 'Inglês',
  targetVariant: 'en-STD',
  goal: 'conversation',
  dailyMinutes: 20,
  proficiencyLevel: 'Intermediário',
  interests: ['Tecnologia', 'Viagens'],
  avatarUrl: 'avatar_f2.png',
  avatarBackgroundColor: '#FFFF9800',
  country: 'BR',
  timeZone: 'America/Sao_Paulo',
);

/// Catálogo espelho do backend para o teste do step de idioma/variante.
const _fakeCatalog = [
  LanguageModel(
    code: 'pt',
    name: 'Portuguese',
    nativeName: 'Português',
    variants: [
      LanguageVariantModel(
        code: 'pt-STD',
        name: 'Portuguese Standard',
        nativeName: 'Português Padrão',
        isDefault: true,
      ),
      LanguageVariantModel(
        code: 'pt-BR',
        name: 'Brazil',
        nativeName: 'Português do Brasil',
        isDefault: false,
      ),
    ],
  ),
  LanguageModel(
    code: 'en',
    name: 'English',
    nativeName: 'English',
    variants: [
      LanguageVariantModel(
        code: 'en-STD',
        name: 'English Standard',
        nativeName: 'English Standard',
        isDefault: true,
      ),
    ],
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Em widget tests (VM) o canal FlutterTimezone real nunca responde dentro do
  // FakeAsync → `load()` trava. Mock libera a resolução imediata do contexto.
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_timezone'),
          (call) async =>
              call.method == 'getLocalTimezone' ? 'America/Sao_Paulo' : null,
        );
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_timezone'),
          null,
        );
  });

  test('entry loads saved profile into the temporary editing buffer', () async {
    final repository = _FakeProfileRepository(profile: _savedProfile);
    final notifier = OnboardingNotifier(repository);

    await notifier.load();

    expect(notifier.state.nativeLanguage, 'Português');
    expect(notifier.state.targetLanguage, 'Inglês');
    expect(notifier.state.objective, 'Conversar com confiança no dia a dia');
    expect(notifier.state.availability, '10 a 20 minutos');
    expect(notifier.state.level, 'Intermediário');
    expect(notifier.state.interests, ['Tecnologia', 'Viagens']);
    expect(notifier.state.avatar, 'avatar_f2.png');
    expect(notifier.state.avatarBackgroundColor?.toARGB32(), 0xFFFF9800);
    expect(notifier.state.country, 'BR');
    expect(notifier.state.timeZone, 'America/Sao_Paulo');
  });

  test(
    'first onboarding remains empty while submission uses visual defaults',
    () async {
      final repository = _FakeProfileRepository(
        profile: const OnboardingProfile(),
      );
      final notifier = OnboardingNotifier(repository);

      await notifier.load();
      expect(notifier.state.nativeLanguage, isNull);
      expect(notifier.state.avatar, isNull);
      expect(notifier.state.avatarBackgroundColor, isNull);

      notifier
        ..setNativeLanguage('Português')
        ..setNativeVariant('pt-STD')
        ..setTargetLanguage('Inglês')
        ..setTargetVariant('en-STD')
        ..setObjective('Viajar e me comunicar em viagens')
        ..setLevel('Básico')
        ..setInterests(['Viagens'])
        ..setAvailability('5 a 10 minutos')
        ..setCountry('BR')
        ..setTimeZone('America/Sao_Paulo');

      expect(await notifier.submit(), isTrue);
      expect(repository.submitted?.goal, 'travel');
      expect(repository.submitted?.dailyMinutes, 10);
      expect(repository.submitted?.avatarUrl, 'avatar_f1.png');
      expect(repository.submitted?.avatarBackgroundColor, '#FF2196F3');
      expect(repository.submitted?.country, 'BR');
      expect(repository.submitted?.timeZone, 'America/Sao_Paulo');
    },
  );

  test('a pending save blocks double submission', () async {
    final repository = _FakeProfileRepository(profile: _savedProfile)
      ..holdSave = true;
    final notifier = OnboardingNotifier(repository);
    await notifier.load();

    final first = notifier.submit();
    final second = await notifier.submit();

    expect(second, isFalse);
    expect(repository.saveCalls, 1);
    expect(notifier.state.isSubmitting, isTrue);

    repository.saveCompleter.complete();
    expect(await first, isTrue);
  });

  testWidgets('re-entry allows toggling and changing pre-selected interests', (
    tester,
  ) async {
    const savedInterests = OnboardingProfile(
      interests: ['Tecnologia', 'Viagens', 'Negócios'],
    );
    final repository = _FakeProfileRepository(profile: savedInterests);
    final notifier = OnboardingNotifier(repository);
    await notifier.load();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingProvider.overrideWith((ref) => notifier),
          learningProfileProvider.overrideWith(
            (ref) => _NoopLearningProfileNotifier(),
          ),
          languagesProvider.overrideWith(
            (ref) async => const <LanguageModel>[],
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: InterestsStep())),
      ),
    );

    expect(notifier.state.interests, ['Tecnologia', 'Viagens', 'Negócios']);

    // A selected card can still be toggled off after re-entry.
    await tester.tap(find.text('Viagens'));
    await tester.pump();
    expect(notifier.state.interests, ['Tecnologia', 'Negócios']);

    // A new card can be selected after freeing a slot.
    await tester.tap(find.text('Cultura'));
    await tester.pump();
    expect(notifier.state.interests, ['Tecnologia', 'Negócios', 'Cultura']);

    // With three selected, choosing another card replaces the oldest one.
    await tester.tap(find.text('Saúde'));
    await tester.pump();
    expect(notifier.state.interests, ['Negócios', 'Cultura', 'Saúde']);
  });

  testWidgets(
    'summary exposes country and IANA timezone as editable on desktop',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final repository = _FakeProfileRepository(profile: _savedProfile);
      final notifier = OnboardingNotifier(repository);
      await notifier.load();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            onboardingProvider.overrideWith((ref) => notifier),
            learningProfileProvider.overrideWith(
              (ref) => _NoopLearningProfileNotifier(),
            ),
            languagesProvider.overrideWith(
              (ref) async => const <LanguageModel>[],
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: SummaryStep())),
        ),
      );

      final editableFieldFinder = find.byWidgetPredicate(
        (w) => w is EditableText && !w.readOnly,
      );
      expect(editableFieldFinder, findsNWidgets(2));

      await tester.enterText(find.byType(TextFormField).at(0), 'PT');
      expect(notifier.state.country, 'PT');
      debugDefaultTargetPlatformOverride = null;
      debugDefaultTargetPlatformOverride = null;
    },
  );

  testWidgets('summary makes country and timezone read-only on Android', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final repository = _FakeProfileRepository(profile: _savedProfile);
    final notifier = OnboardingNotifier(repository);
    await notifier.load();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingProvider.overrideWith((ref) => notifier),
          learningProfileProvider.overrideWith(
            (ref) => _NoopLearningProfileNotifier(),
          ),
          languagesProvider.overrideWith(
            (ref) async => const <LanguageModel>[],
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: SummaryStep())),
      ),
    );

    final readOnlyFieldFinder = find.byWidgetPredicate(
      (w) => w is EditableText && w.readOnly,
    );
    expect(readOnlyFieldFinder, findsNWidgets(2));
    debugDefaultTargetPlatformOverride = null;
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('re-entry maps saved language to catalog code + default variant', (
    tester,
  ) async {
    final repository = _FakeProfileRepository(profile: _savedProfile);
    final notifier = OnboardingNotifier(repository);
    await notifier.load();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingProvider.overrideWith((ref) => notifier),
          languagesProvider.overrideWith((ref) async => _fakeCatalog),
        ],
        child: const MaterialApp(home: Scaffold(body: LanguageVariantStep())),
      ),
    );
    await tester.pumpAndSettle();

    // archived value maps onto catalog code + default variant.
    expect(notifier.state.nativeLanguage, 'pt');
    expect(notifier.state.nativeVariant, 'pt-STD');
    // Legacy localized name not in catalog is preserved with its stored variant.
    expect(notifier.state.targetLanguage, 'Ingl\u00EAs');
    expect(notifier.state.targetVariant, 'en-STD');
    // Flag shows on the selected combo (visual only).
    expect(find.text('\u{1F1F5}\u{1F1F9} Portugu\u00EAs'), findsOneWidget);
  });
  test('empty country or timezone blocks final submission', () async {
    final repository = _FakeProfileRepository(profile: _savedProfile);
    final notifier = OnboardingNotifier(repository);
    await notifier.load();
    notifier.setCountry('');

    expect(await notifier.submit(), isFalse);
    expect(repository.saveCalls, 0);
    expect(notifier.state.error, contains('país e um fuso horário'));
  });

  test('save failure retains context answers and allows retry', () async {
    final repository = _FakeProfileRepository(
      profile: _savedProfile,
      saveError: Exception('offline'),
    );
    final notifier = OnboardingNotifier(repository);
    await notifier.load();

    expect(await notifier.submit(), isFalse);
    expect(notifier.state.nativeLanguage, 'Português');
    expect(notifier.state.interests, ['Tecnologia', 'Viagens']);
    expect(notifier.state.country, 'BR');
    expect(notifier.state.timeZone, 'America/Sao_Paulo');
    expect(notifier.state.isSubmitting, isFalse);
    expect(notifier.state.error, isNotNull);
  });
}
