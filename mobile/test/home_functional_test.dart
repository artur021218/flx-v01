import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/home/presentation/ux_020_030_jornada_2_tela_1.dart';
import 'package:mobile/features/goals/models/goal_model.dart';
import 'package:mobile/features/goals/providers/goals_provider.dart';
import 'package:mobile/features/goals/repositories/goals_repository.dart';
import 'package:mobile/features/learning/models/current_lesson.dart';
import 'package:mobile/features/learning/providers/course_provider.dart';
import 'package:mobile/features/profile/models/profile.dart';
import 'package:mobile/features/profile/providers/profile_provider.dart';
import 'package:mobile/features/progress/models/progress_model.dart';
import 'package:mobile/features/progress/providers/progress_provider.dart';
import 'package:mobile/features/progress/repositories/progress_repository.dart';
import 'package:mobile/features/recommendation/providers/recommendation_provider.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';

/// Saudações esperada, derivada da mesma regra do app (fonte única).
final _greeting = greetingForHour(DateTime.now().hour);

class _TokenStorage extends TokenStorage {
  @override
  Future<void> clearTokens() async {}
  @override
  Future<String?> getAccessToken() async => 't';
  @override
  Future<String?> getRefreshToken() async => 't';
  @override
  Future<bool> hasTokens() async => true;
  @override
  Future<void> saveAccessToken(String token) async {}
  @override
  Future<void> saveRefreshToken(String token) async {}
}

Profile _profile({String? firstName}) => Profile(
  userId: 'u1',
  firstName: firstName,
  language: 'pt',
  targetLanguage: 'Inglês',
  dailyMinutes: 20,
  onboardingCompleted: true,
  createdAt: DateTime(2026, 1, 1),
  updatedAt: DateTime(2026, 1, 1),
);

final _lesson = CurrentLesson(
  lessonId: 'l1',
  title: 'Conversa sobre viagens',
  unitNumber: 1,
  lessonNumber: 2,
  courseCode: 'A1',
);

class _FakeProgressNotifier extends ProgressNotifier {
  _FakeProgressNotifier(this._state)
    : super(ProgressRepository(ApiClient(_TokenStorage())));

  final ProgressState _state;

  @override
  Future<void> load() async {
    state = _state;
  }
}

class _FakeGoalsNotifier extends GoalsNotifier {
  _FakeGoalsNotifier(this._state)
    : super(GoalsRepository(ApiClient(_TokenStorage())));

  final GoalsState _state;

  @override
  Future<void> load() async {
    state = _state;
  }
}

class _FakeRecommendationNotifier extends RecommendationNotifier {
  _FakeRecommendationNotifier(this._state) : super(ApiClient(_TokenStorage()));

  final RecommendationState _state;

  @override
  Future<void> load() async {
    state = _state;
  }
}

/// Simula o Runtime existente: ao iniciar de uma lição, o backend cria a sessão
/// real (sessionId) — a Home apenas ouve e navega.
class _FakeRuntimeNotifier extends RuntimeNotifier {
  _FakeRuntimeNotifier() : super(ApiClient(_TokenStorage()));

  @override
  Future<StartLessonResult> startFromLesson(String lessonId) async {
    state = state.copyWith(status: RuntimeStatus.creatingSession);
    await Future<void>.delayed(Duration.zero);
    state = state.copyWith(
      status: RuntimeStatus.loadingRuntime,
      sessionId: 's1-from-lesson',
    );
    return StartLessonResult.started;
  }
}

Future<(GoRouter, void)> pumpHome(
  WidgetTester tester, {
  required bool profileOk,
  required bool progressOk,
  required bool lessonOk,
  required bool recommendationOk,
  bool recommendationEmpty = false,
  bool lessonError = false,
  int? exerciseSecondsToday,
}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final progressState = ProgressState(
    status: progressOk ? ProgressStatus.loaded : ProgressStatus.error,
    data: progressOk
        ? ProgressModel(
            xp: 1200,
            level: 'A2',
            streak: 12,
            studyMinutes: 100,
            dailyGoal: 20,
            todayMinutes: 12,
            weeklyGoal: 90,
            weeklyCompleted: 60,
            exerciseSecondsToday: exerciseSecondsToday ?? 720,
            competencies: [
              {'id': 'Speaking', 'score': 72, 'previousScore': 70},
              {'id': 'Vocabulary', 'score': 58, 'previousScore': 55},
              {'id': 'Pronunciation', 'score': 46, 'previousScore': 45},
            ],
            lastActivities: [],
          )
        : null,
  );

  final goalsState = GoalsState(
    status: GoalsStatus.loaded,
    data: const GoalModel(dailyMinutes: 20),
  );

  final recommendationState = RecommendationState(
    status: recommendationOk
        ? RecommendationStatus.loaded
        : RecommendationStatus.error,
    activityId: recommendationOk && !recommendationEmpty ? 'a1' : null,
    title: recommendationOk && !recommendationEmpty
        ? 'Conversação guiada'
        : null,
    reason: recommendationOk && !recommendationEmpty
        ? 'Baseado no seu progresso'
        : null,
    estimatedMinutes: recommendationOk && !recommendationEmpty ? 12 : null,
  );

  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(path: '/home', builder: (_, _) => const Ux020030Jornada2Tela1()),
      GoRoute(
        path: '/ux-020-040-jornada-2-tela-2',
        builder: (_, _) => const Scaffold(body: Text('UX-020-40-Tela2')),
      ),
      GoRoute(
        path: '/ux-020-030-jornada-2-tela-2',
        builder: (_, _) => const Scaffold(body: Text('UX-020-30-Tela2')),
      ),
      GoRoute(
        path: '/activities',
        builder: (_, _) => const Scaffold(body: Text('Activities-real')),
      ),
      GoRoute(
        path: '/progress',
        builder: (_, _) => const Scaffold(body: Text('Progress-real')),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, state) => const Scaffold(body: Text('Onboarding-summary')),
      ),
      GoRoute(
        path: '/profile',
        builder: (_, _) => const Scaffold(body: Text('Profile-real')),
      ),
      GoRoute(
        path: '/runtime/:sessionId',
        builder: (_, _) => const Scaffold(body: Text('Runtime-real')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileProvider.overrideWith(
          (ref) async => profileOk
              ? _profile(firstName: 'João')
              : throw Exception('profile erro'),
        ),
        progressProvider.overrideWith(
          (ref) => _FakeProgressNotifier(progressState),
        ),
        goalsProvider.overrideWith((ref) => _FakeGoalsNotifier(goalsState)),
        currentLessonProvider.overrideWith((ref) async {
          if (lessonError) throw Exception('lesson erro');
          return lessonOk ? _lesson : throw Exception('404');
        }),
        recommendationProvider.overrideWith(
          (ref) => _FakeRecommendationNotifier(recommendationState),
        ),
        runtimeProvider.overrideWith((ref) => _FakeRuntimeNotifier()),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return (router, null);
}

void main() {
  testWidgets('Profile carregado + Progress + Lesson + Recommendation', (
    tester,
  ) async {
    await pumpHome(
      tester,
      profileOk: true,
      progressOk: true,
      lessonOk: true,
      recommendationOk: true,
    );

    expect(find.text('$_greeting, João! 👋'), findsOneWidget);
    expect(find.text('🔥 12'), findsOneWidget);
    expect(find.text('Meta: 20 min'), findsOneWidget);
    expect(find.text('12m 00s'), findsOneWidget); // exercício do dia no anel
    expect(find.text('Conversação'), findsOneWidget);
    expect(find.text('Vocabulário'), findsOneWidget);
    expect(
      find.text('Conversação guiada'),
      findsOneWidget,
    ); // título da recomendação
    expect(find.text('Baseado no seu progresso'), findsWidgets);
    // Sem dados fictícios do mockup original:
    expect(find.textContaining('Ana'), findsNothing);
    expect(find.textContaining('Pratique uma conversa real'), findsNothing);
  });

  testWidgets(
    'CurrentLesson existente e Recommendation inexistente usa lição',
    (tester) async {
      await pumpHome(
        tester,
        profileOk: true,
        progressOk: true,
        lessonOk: true,
        recommendationOk: false,
      );
      // Fallback para CurrentLesson real (não-fictício):
      expect(find.text('Conversa sobre viagens'), findsOneWidget);
      expect(find.text('Unidade 1 · Lição 2'), findsOneWidget);
    },
  );

  testWidgets(
    'Exercise 690s: Home mostra 11m 30s e nunca "690 min"',
    (tester) async {
      await pumpHome(
        tester,
        profileOk: true,
        progressOk: true,
        lessonOk: true,
        recommendationOk: true,
        exerciseSecondsToday: 690,
      );

      expect(find.text('11m 30s'), findsOneWidget);
      // O inteiro cru (em minutos) NÃO pode ser exibido como métrica principal.
      expect(find.textContaining('690'), findsNothing);
      expect(find.textContaining('690 min'), findsNothing);
    },
  );

  testWidgets(
    'Exercise zero segundos: Home mostra 0s sem texto inválido',
    (tester) async {
      await pumpHome(
        tester,
        profileOk: true,
        progressOk: true,
        lessonOk: true,
        recommendationOk: true,
        exerciseSecondsToday: 0,
      );

      expect(find.text('0s'), findsOneWidget);
      expect(find.textContaining('690'), findsNothing);
    },
  );

  testWidgets(
    'Recommendation activityId null: mostra estado preparando sem CTA',
    (tester) async {
      await pumpHome(
        tester,
        profileOk: true,
        progressOk: true,
        lessonOk: false,
        recommendationOk: true,
        recommendationEmpty: true,
      );
      expect(
        find.text('Estamos preparando sua próxima atividade'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Ainda não temos uma atividade disponível para o seu perfil. Novos conteúdos serão adicionados em breve.',
        ),
        findsOneWidget,
      );
      // NÃO oferece CTA para uma activity inexistente.
      expect(find.text('Começar agora'), findsNothing);
    },
  );

  testWidgets('Recommendation activityId null NÃO navega a T2 (fica en Home)', (
    tester,
  ) async {
    final (router, _) = await pumpHome(
      tester,
      profileOk: true,
      progressOk: true,
      lessonOk: false,
      recommendationOk: true,
      recommendationEmpty: true,
    );
    expect(router.routerDelegate.currentConfiguration.uri.path, '/home');
  });

  testWidgets('Erro no Recommendation com lesson presente não destrói Home', (
    tester,
  ) async {
    await pumpHome(
      tester,
      profileOk: true,
      progressOk: true,
      lessonOk: true,
      recommendationOk: false,
    );
    // Home continua utilizável: nome, meta, competências visíveis.
    expect(find.text('$_greeting, João! 👋'), findsOneWidget);
    expect(find.text('Meta: 20 min'), findsOneWidget);
    expect(find.text('Conversa sobre viagens'), findsOneWidget);
  });

  testWidgets('Erro de Profile não derruba a Home inteira', (tester) async {
    await pumpHome(
      tester,
      profileOk: false,
      progressOk: true,
      lessonOk: true,
      recommendationOk: true,
    );
    expect(find.text('$_greeting! 👋'), findsOneWidget);
    expect(find.text('Conversação guiada'), findsOneWidget);
  });

  testWidgets('Erro de Progress mostra retry e mantém o restante', (
    tester,
  ) async {
    await pumpHome(
      tester,
      profileOk: true,
      progressOk: false,
      lessonOk: false,
      recommendationOk: true,
    );
    expect(
      find.text('Não foi possível carregar seu progresso.'),
      findsOneWidget,
    );
    expect(find.text('Tentar novamente'), findsWidgets);
    expect(find.text('Conversação guiada'), findsOneWidget);
  });

  testWidgets('Erro de CurrentLesson com Recommendation ok mantém hero', (
    tester,
  ) async {
    await pumpHome(
      tester,
      profileOk: true,
      progressOk: true,
      lessonOk: false,
      lessonError: true,
      recommendationOk: true,
    );
    expect(find.text('Conversação guiada'), findsOneWidget);
  });

  testWidgets(
    'CTA direciona para tela de jornada (ux-020-030-jornada-2-tela-2)',
    (tester) async {
      final (router, _) = await pumpHome(
        tester,
        profileOk: true,
        progressOk: true,
        lessonOk: true,
        recommendationOk: true,
      );
      await tester.tap(find.text('Começar agora'));
      await tester.pumpAndSettle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/ux-020-030-jornada-2-tela-2',
      );
    },
  );

  testWidgets('Acesso rápido NÃO existe mais; barra Conversation abre a conversa preservando origem', (
    tester,
  ) async {
    final (router, _) = await pumpHome(
      tester,
      profileOk: true,
      progressOk: true,
      lessonOk: true,
      recommendationOk: true,
    );
    // Seção "Acesso rápido" removida do Home.
    expect(find.textContaining('Acesso rápido'), findsNothing);

    // Barra inferior funcional: Conversation navega (push) → a Home continua na
    // pilha (origem preservada) e o path empurrado é o da conversa.
    await tester.tap(find.text('Conversation'));
    await tester.pumpAndSettle();
    final matches = router.routerDelegate.currentConfiguration.matches;
    expect(
      matches.map((m) => m.matchedLocation).any((l) => l.contains('/ux-020-030-jornada-2-tela-2')),
      isTrue,
    );
    // Origem (Home) ainda está empilhada abaixo.
    expect(matches.length, greaterThan(1));
  });

  testWidgets('Barra Learning abre o catálogo de atividades (push preserva origem)', (
    tester,
  ) async {
    final (router, _) = await pumpHome(
      tester,
      profileOk: true,
      progressOk: true,
      lessonOk: true,
      recommendationOk: true,
    );
    await tester.tap(find.text('Learning').last);
    await tester.pumpAndSettle();
    final matches = router.routerDelegate.currentConfiguration.matches;
    expect(
      matches.map((m) => m.matchedLocation).any((l) => l.contains('/activities')),
      isTrue,
    );
    expect(matches.length, greaterThan(1));
  });

  testWidgets('Barra Progress abre a tela de progresso (push preserva origem)', (tester) async {
    final (router, _) = await pumpHome(
      tester,
      profileOk: true,
      progressOk: true,
      lessonOk: true,
      recommendationOk: true,
    );
    await tester.tap(find.text('Progress').last);
    await tester.pumpAndSettle();
    final matches = router.routerDelegate.currentConfiguration.matches;
    expect(
      matches.map((m) => m.matchedLocation).any((l) => l.contains('/progress')),
      isTrue,
    );
    expect(matches.length, greaterThan(1));
  });

  testWidgets('Barra inferior NÃO exibe Profile', (tester) async {
    await pumpHome(
      tester,
      profileOk: true,
      progressOk: true,
      lessonOk: true,
      recommendationOk: true,
    );
    // Profile removido da barra inferior global.
    expect(find.text('Profile'), findsNothing);
  });

  testWidgets('Barra inferior da Home não exibe o item HOME (já estamos na Home)', (
    tester,
  ) async {
    await pumpHome(
      tester,
      profileOk: true,
      progressOk: true,
      lessonOk: true,
      recommendationOk: true,
    );
    // Na Home, o atalho "Home" é redundante — removido da barra inferior.
    expect(find.text('Home'), findsNothing);
  });

  testWidgets('Menu (3 tracinhos) oferece "Rever Resumo" e navega ao confirmar', (
    tester,
  ) async {
    final (router, _) = await pumpHome(
      tester,
      profileOk: true,
      progressOk: true,
      lessonOk: true,
      recommendationOk: true,
    );

    // Abre o menu → a opção "Rever Resumo" aparece.
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Rever Resumo'), findsOneWidget);

    // Confirma clicando na opção → navega para a tela de resumo do onboarding.
    await tester.tap(find.text('Rever Resumo'));
    await tester.pumpAndSettle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/onboarding',
    );
    expect(
      router.routerDelegate.currentConfiguration.uri.queryParameters['step'],
      'summary',
    );
  });
}
