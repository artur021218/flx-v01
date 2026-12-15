import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/core/storage/local_storage_service.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/onboarding/onboarding_screen.dart';
import 'package:mobile/features/profile/models/language.dart';
import 'package:mobile/features/profile/models/onboarding_profile.dart';
import 'package:mobile/features/profile/providers/languages_provider.dart';
import 'package:mobile/features/profile/providers/profile_provider.dart';
import 'package:mobile/features/profile/repositories/profile_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TokenStorage extends TokenStorage {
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

class _Repository extends ProfileRepository {
  _Repository({
    this.failSave = false,
    this.initialInterests = const <String>['Tecnologia'],
    this.emptyLanguage = false,
    this.emptyTarget = false,
  }) : super(ApiClient(_TokenStorage()));

  final bool failSave;
  final List<String> initialInterests;
  final bool emptyLanguage;
  final bool emptyTarget;
  int saveCalls = 0;

  @override
  Future<OnboardingProfile> getOnboarding() async => OnboardingProfile(
    nativeLanguage: emptyLanguage ? null : 'pt',
    nativeVariant: emptyLanguage ? null : 'pt-STD',
    targetLanguage: emptyTarget ? null : 'en',
    targetVariant: emptyTarget ? null : 'en-STD',
    goal: 'conversation',
    dailyMinutes: 20,
    proficiencyLevel: 'Intermediário',
    interests: initialInterests,
    avatarUrl: 'avatar_f1.png',
    avatarBackgroundColor: '#FF2196F3',
    country: 'PT',
    timeZone: 'Europe/Lisbon',
  );

  OnboardingSubmission? submission;

  @override
  Future<void> saveOnboarding(OnboardingSubmission submission) async {
    saveCalls++;
    this.submission = submission;
    if (failSave) throw Exception('offline');
  }
}

final _catalog = [
  LanguageModel(
    code: 'pt',
    name: 'Portuguese',
    nativeName: 'Português',
    variants: const [
      LanguageVariantModel(
        code: 'pt-STD',
        name: 'Portuguese Standard',
        nativeName: 'Português Padrão',
        isDefault: true,
      ),
      LanguageVariantModel(
        code: 'pt-BR',
        name: 'Brazil',
        nativeName: 'Brasil',
        isDefault: false,
      ),
      LanguageVariantModel(
        code: 'pt-PT',
        name: 'Portugal',
        nativeName: 'Portugal',
        isDefault: false,
      ),
      LanguageVariantModel(
        code: 'pt-AO',
        name: 'Angola',
        nativeName: 'Angola',
        isDefault: false,
      ),
    ],
  ),
  LanguageModel(
    code: 'en',
    name: 'English',
    nativeName: 'English',
    variants: const [
      LanguageVariantModel(
        code: 'en-STD',
        name: 'English Standard',
        nativeName: 'English Standard',
        isDefault: true,
      ),
    ],
  ),
  LanguageModel(
    code: 'fr',
    name: 'French',
    nativeName: 'Français',
    variants: const [
      LanguageVariantModel(
        code: 'fr-STD',
        name: 'French Standard',
        nativeName: 'Français Standard',
        isDefault: true,
      ),
    ],
  ),
  LanguageModel(
    code: 'es',
    name: 'Spanish',
    nativeName: 'Español',
    variants: const [
      LanguageVariantModel(
        code: 'es-STD',
        name: 'Spanish Standard',
        nativeName: 'Español Estándar',
        isDefault: true,
      ),
    ],
  ),
  LanguageModel(
    code: 'de',
    name: 'German',
    nativeName: 'Deutsch',
    variants: const [
      LanguageVariantModel(
        code: 'de-STD',
        name: 'German Standard',
        nativeName: 'Deutsch Standard',
        isDefault: true,
      ),
    ],
  ),
  LanguageModel(
    code: 'it',
    name: 'Italian',
    nativeName: 'Italiano',
    variants: const [
      LanguageVariantModel(
        code: 'it-STD',
        name: 'Italian Standard',
        nativeName: 'Italiano Standard',
        isDefault: true,
      ),
    ],
  ),
];

void main() {
  Future<(GoRouter, SharedPreferences)> pumpFlow(
    WidgetTester tester,
    _Repository repository, {
    String start = '/onboarding?step=summary',
  }) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    // Em widget tests (VM) o plugin FlutterTimezone nunca responde ao method
    // channel, travando o load do onboarding em isLoading (spinner infinito
    // => pumpAndSettle timed out). Mock do canal resolve o contexto imediato.
    const timezoneChannel = MethodChannel('flutter_timezone');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      timezoneChannel,
      (call) async {
        if (call.method == 'getLocalTimezone') return 'Europe/Lisbon';
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        timezoneChannel,
        null,
      ),
    );

    final router = GoRouter(
      initialLocation: start,
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) {
            final step = state.uri.queryParameters['step'];
            // Mesma regra do router real: key por valor recria o State e
            // reposiciona o PageView quando o ?step= muda.
            return OnboardingScreen(
              key: ValueKey(step ?? 'start'),
              initialStep: step,
            );
          },
        ),
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: Text('HOME')),
        ),
        // Sequência pós-cadastro (rotas stub para validar navegação).
        GoRoute(
          path: '/learning-profile',
          builder: (_, _) => const Scaffold(body: Text('PERFIL')),
        ),
        GoRoute(
          path: '/mic-test',
          builder: (_, _) => const Scaffold(body: Text('MIC')),
        ),
        GoRoute(
          path: '/ready',
          builder: (_, _) => const Scaffold(body: Text('READY')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(repository),
          languagesProvider.overrideWith((ref) async => _catalog),
          localStorageServiceProvider.overrideWithValue(
            LocalStorageService(preferences),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    return (router, preferences);
  }

  Future<void> reachInterests(WidgetTester tester) async {
    // 0..2 – Idioma/variante, objetivo e nível. Na Tela 1 o CTA é "Continuar".
    for (var page = 0; page < 3; page++) {
      final label = page == 0 ? 'Continuar' : 'Próximo';
      await tester.tap(find.widgetWithText(FilledButton, label));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('only final confirmation writes and successful save navigates', (
    tester,
  ) async {
    // Início no resumo final (passo 7) com dados já carregados.
    final repository = _Repository();
    final (_, preferences) = await pumpFlow(tester, repository);

    expect(repository.saveCalls, 0);

    await tester.tap(find.widgetWithText(FilledButton, 'Continuar'));
    await tester.pumpAndSettle();

    expect(repository.saveCalls, 1);
    expect(repository.submission?.country, 'PT');
    expect(repository.submission?.timeZone, 'Europe/Lisbon');
    expect(repository.submission?.interests, ['Tecnologia']);
    expect(repository.submission?.toJson()['timezone'], 'Europe/Lisbon');
    expect(preferences.getBool('onboarding_completed'), isTrue);
    // Após salvar, finaliza e vai para a Home.
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('failed save retains onboarding and blocks navigation', (
    tester,
  ) async {
    final repository = _Repository(failSave: true);
    final (_, preferences) = await pumpFlow(tester, repository);

    await tester.tap(find.widgetWithText(FilledButton, 'Continuar'));
    await tester.pumpAndSettle();

    expect(repository.saveCalls, 1);
    expect(preferences.getBool('onboarding_completed'), isNull);
    expect(find.text('HOME'), findsNothing);
    expect(
      find.textContaining('Não foi possível salvar seu perfil'),
      findsOneWidget,
    );
    expect(find.text('Revise suas escolhas'), findsOneWidget);
  });

  testWidgets(
    'interesses: mínimo 1 obrigatório (sem Pular e sem avançar vazio)',
    (tester) async {
      // Perfil SEM interesses (aluno novo): não pode passar do passo sem escolher.
      final repository = _Repository(initialInterests: const <String>[]);
      await pumpFlow(tester, repository, start: '/onboarding');

      await reachInterests(tester);

      expect(find.text('Quais temas você mais gosta?'), findsOneWidget);
      // Regra definitiva: interesses NÃO podem ser pulados.
      expect(find.text('Pular'), findsNothing);

      FilledButton nextButton() => tester.widget<FilledButton>(
        find.ancestor(
          of: find.text('Próximo'),
          matching: find.byType(FilledButton),
        ),
      );

      // Sem seleção, o avanço fica bloqueado.
      expect(nextButton().onPressed, isNull);

      await tester.tap(find.text('Esportes'));
      await tester.pumpAndSettle();

      // Após escolher ao menos 1, o avanço é liberado.
      expect(nextButton().onPressed, isNotNull);
    },
  );

  testWidgets(
    'combos dependentes: variantes por idioma e troca descarta variante',
    (tester) async {
      final repository = _Repository(emptyLanguage: true, emptyTarget: true);
      await pumpFlow(tester, repository, start: '/onboarding');

      FilledButton nextButton() => tester.widget<FilledButton>(
        find.ancestor(
          of: find.text('Continuar'),
          matching: find.byType(FilledButton),
        ),
      );

      expect(find.text('Pular'), findsNothing);
      expect(nextButton().onPressed, isNull);
      expect(find.text('Seu idioma nativo'), findsOneWidget);
      expect(find.text('Idioma que deseja aprender'), findsOneWidget);

      Future<void> pickFrom(int fieldIndex, String itemText) async {
        await tester.tap(find.byType(DropdownButton<String>).at(fieldIndex));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining(itemText).last);
        await tester.pumpAndSettle();
      }

      // Seleciona Português nativo → variante default (Português Internacional).
      await pickFrom(0, '\u{1F1F5}\u{1F1F9} Portugu\u00EAs');
      expect(
        find.textContaining('Portugu\u00EAs Internacional'),
        findsOneWidget,
      );

      // Muda a variante nativa para uma variante regional (Brasil).
      await pickFrom(1, 'Brasil');
      expect(find.textContaining('Brasil'), findsOneWidget);

      // Troca o idioma nativo para English → a variante anterior (Brasil) é
      // descartada e a variante default de English assume (English International).
      await pickFrom(0, '\u{1F1EC}\u{1F1E7} English');
      expect(find.textContaining('Brasil'), findsNothing);
      expect(find.textContaining('English International'), findsOneWidget);

      // Troca de volta para Português → variante default de pt (sem Brasil).
      await pickFrom(0, '\u{1F1F5}\u{1F1F9} Portugu\u00EAs');
      expect(find.textContaining('Brasil'), findsNothing);
      expect(
        find.textContaining('Portugu\u00EAs Internacional'),
        findsOneWidget,
      );

      // Seleciona o idioma alvo → Tela 1 completa, avanço liberado.
      await pickFrom(2, '\u{1F1EC}\u{1F1E7} English');

      expect(nextButton().onPressed, isNotNull);
    },
  );

  testWidgets(
    'combo alvo reabre em seqüência (abrir→selecionar→reabrir→variante→…)',
    (tester) async {
      // Regressão do bug §7: o combo do idioma a aprender não pode "travar"
      // após uma seleção. Repete a operação várias vezes intercalando variante.
      final repository = _Repository(emptyLanguage: true, emptyTarget: true);
      await pumpFlow(tester, repository, start: '/onboarding');

      Future<void> pickFrom(int fieldIndex, String itemText) async {
        final combo = find.byType(DropdownButton<String>).at(fieldIndex);
        await tester.ensureVisible(combo);
        await tester.pumpAndSettle();
        await tester.tap(combo);
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining(itemText).last);
        await tester.pumpAndSettle();
      }

      // Libera o combo de variante para habilitar o combo de idioma alvo.
      await pickFrom(0, '\u{1F1F5}\u{1F1F9} Portugu\u00EAs');

      // Ciclo completo sobre o idioma alvo: reabrir deve funcionar sempre.
      await pickFrom(2, '\u{1F1EC}\u{1F1E7} English');
      await pickFrom(2, '\u{1F1EB}\u{1F1F7} Fran\u00E7ais');
      await pickFrom(2, '\u{1F1F5}\u{1F1F9} Portugu\u00EAs');
      // Altera a variante alvo e volta a abrir o idioma.
      await pickFrom(3, 'Brasil');
      await pickFrom(2, '\u{1F1EC}\u{1F1E7} English');
      await pickFrom(2, '\u{1F1EB}\u{1F1F7} Fran\u00E7ais');
      await pickFrom(2, '\u{1F1F5}\u{1F1F9} Portugu\u00EAs');
      await pickFrom(2, '\u{1F1EC}\u{1F1E7} English');

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'catálogo de variantes por idioma: matriz pt/en/es/de/fr/it nos dois blocos '
    '(cada idioma mostra exatamente as suas variantes)',
    (tester) async {
      final repository = _Repository(emptyLanguage: true, emptyTarget: true);
      await pumpFlow(tester, repository, start: '/onboarding');

      // Índices dos combos na Tela 1 (nativo idioma/variante e alvo idioma/variante).
      const nativeLang = 0,
          nativeVariant = 1,
          targetLang = 2,
          targetVariant = 3;

      Future<void> pickFrom(int fieldIndex, String itemText) async {
        final combo = find.byType(DropdownButton<String>).at(fieldIndex);
        await tester.ensureVisible(combo);
        await tester.pumpAndSettle();
        await tester.tap(combo);
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining(itemText).last);
        await tester.pumpAndSettle();
      }

      Future<void> open(int fieldIndex) async {
        final combo = find.byType(DropdownButton<String>).at(fieldIndex);
        await tester.ensureVisible(combo);
        await tester.pumpAndSettle();
        await tester.tap(combo);
        await tester.pumpAndSettle();
      }

      Future<void> close() async {
        // Com o menu aberto, a barreira do overlay cobre a tela inteira: um
        // toque em ponto neutro (longe do menu e dos botões) apenas fecha o
        // menu, sem selecionar item nenhum.
        await tester.tapAt(const Offset(400, 60));
        await tester.pumpAndSettle();
      }

      // Matriz oficial de variantes por idioma (rótulos de apresentação).
      final byLang = <String, List<String>>{
        'pt': ['Português Internacional', 'Angola', 'Brasil', 'Portugal'],
        'en': ['English International'],
        'es': ['Español International'],
        'de': ['Deutsch International'],
        'fr': ['Français International'],
        'it': ['Italiano International'],
      };
      final allLabels = byLang.values.expand((items) => items).toList();

      const langFlags = {
        'pt': '\u{1F1F5}\u{1F1F9} Portugu\u00EAs',
        'en': '\u{1F1EC}\u{1F1E7} English',
        'es': '\u{1F1EA}\u{1F1F8} Espa\u00F1ol',
        'de': '\u{1F1E9}\u{1F1EA} Deutsch',
        'fr': '\u{1F1EB}\u{1F1F7} Fran\u00E7ais',
        'it': '\u{1F1EE}\u{1F1F9} Italiano',
      };

      // Rótulo de apresentação da variante (mesma regra da Tela 1) para saber o
      // que o OUTRO bloco está exibindo no momento — e não confundir a variante
      // do outro bloco com o conteúdo do menu que está aberto.
      String? variantLabelOf(String? code) {
        if (code == null) return null;
        for (final language in _catalog) {
          for (final variant in language.variants) {
            if (variant.code == code) {
              if (code.toUpperCase().endsWith('-STD')) {
                final suffix = language.code == 'pt'
                    ? 'Internacional'
                    : 'International';
                return '${language.nativeName} $suffix';
              }
              return variant.nativeName.isNotEmpty
                  ? variant.nativeName
                  : variant.name;
            }
          }
        }
        return null;
      }

      String? otherVisibleLabel(int variantIndex) {
        final otherVariantIndex = variantIndex == nativeVariant
            ? targetVariant
            : nativeVariant;
        final other = tester.widget<DropdownButton<String>>(
          find.byType(DropdownButton<String>).at(otherVariantIndex),
        );
        return variantLabelOf(other.value);
      }

      // Mesma verificação para o bloco nativo (0/1) e o bloco alvo (2/3):
      // cada idioma abre o seu combo de variante e apresenta EXATAMENTE as
      // variantes que lhe pertencem — sem sobras de outros idiomas.
      for (final (langIndex, variantIndex) in [
        (nativeLang, nativeVariant),
        (targetLang, targetVariant),
      ]) {
        for (final lang in byLang.keys) {
          final expected = byLang[lang]!;
          final otherLabel = otherVisibleLabel(variantIndex);
          await pickFrom(langIndex, langFlags[lang]!);
          await open(variantIndex);

          for (final label in expected) {
            expect(find.textContaining(label), findsWidgets);
          }
          for (final label in allLabels.where(
            (l) => !expected.contains(l) && l != otherLabel,
          )) {
            expect(find.textContaining(label), findsNothing);
          }
          await close();
        }
      }

      // Troca de idioma recalcula a variante (não mantém a variante antiga).
      // pt + Brasil → en (descarta Brasil, assume English International).
      await pickFrom(targetLang, langFlags['pt']!);
      await pickFrom(targetVariant, 'Brasil');
      expect(find.textContaining('Brasil'), findsOneWidget);

      await pickFrom(targetLang, langFlags['en']!);
      expect(find.textContaining('Brasil'), findsNothing);
      expect(find.textContaining('English International'), findsOneWidget);

      // en → pt (descarta English International, assume Português Internacional).
      await pickFrom(targetLang, langFlags['pt']!);
      expect(find.textContaining('English International'), findsNothing);
      expect(find.textContaining('Português Internacional'), findsOneWidget);

      // pt → Español (descarta Brasil, assume Español International) → pt.
      await pickFrom(targetLang, langFlags['es']!);
      expect(find.textContaining('Brasil'), findsNothing);
      expect(find.textContaining('Español International'), findsOneWidget);

      await pickFrom(targetLang, langFlags['pt']!);
      expect(find.textContaining('Español International'), findsNothing);
      expect(find.textContaining('Português Internacional'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'etapas obrigatórias (Língua→Disponibilidade): nenhuna expone o botón Pular',
    (tester) async {
      final repository = _Repository();
      await pumpFlow(tester, repository, start: '/onboarding');

      Future<void> assertNoPularAndAdvance(int page) async {
        expect(find.text('Pular'), findsNothing);
        // Tela 1 usa "Continuar"; as demais etapas obrigatórias usam "Próximo".
        final label = page == 0 ? 'Continuar' : 'Próximo';
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      // Etapas obrigatórias: Idioma → Nível → Interesses → Disponibilidade.
      // 4 cliques levam do idioma até Disponibilidade (0 → 1 Obj. → 2 Nível →
      // 3 Interesses → 4 Disponibilidade). Nenhuma expõe o 'Pular'.
      for (var i = 0; i < 4; i++) {
        await assertNoPularAndAdvance(i);
      }
      expect(find.text('Pular'), findsNothing);
    },
  );

  testWidgets(
    'summary: oferece "Alterar escolhas" e leva à primeira etapa do onboarding',
    (tester) async {
      final repository = _Repository();
      await pumpFlow(tester, repository, start: '/onboarding?step=summary');

      expect(find.text('Revise suas escolhas'), findsOneWidget);
      expect(
        find.widgetWithText(TextButton, 'Alterar escolhas'),
        findsOneWidget,
      );

      // "Alterar escolhas" NÃO deve criar conta nova: leva à primeira etapa
      // do onboarding para re-editar e reenviar (update) les atualizaciones.
      await tester.ensureVisible(
        find.widgetWithText(TextButton, 'Alterar escolhas'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Alterar escolhas'));
      await tester.pumpAndSettle();

      expect(find.text('Alterar escolhas'), findsNothing);
      expect(find.text('Revise suas escolhas'), findsNothing);
      expect(repository.saveCalls, 0);
      // Retorna à Tela 1, cujo CTA é "Continuar" (design de referência).
      expect(find.widgetWithText(FilledButton, 'Continuar'), findsOneWidget);
    },
  );
}
