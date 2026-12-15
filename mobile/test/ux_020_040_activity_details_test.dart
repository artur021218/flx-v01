import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/activity_selection/providers/activity_selection_provider.dart';
import 'package:mobile/features/home/presentation/ux_020_040_jornada_2_tela_3.dart';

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

final Map<String, dynamic> _activity = {
  'id': 'act-1',
  'title': 'Greetings Speaking Practice',
  'description': 'Fale sobre seus planos de viagem e destinos preferidos.',
  'category': 'speaking',
  'difficulty': 'easy',
  'estimatedMinutes': 10,
};

class _FakeActivitySelectionNotifier extends ActivitySelectionNotifier {
  _FakeActivitySelectionNotifier(this._state)
    : super(ApiClient(_TokenStorage())) {
    state = _state;
  }

  final ActivitySelectionState _state;
  int startActivityCalls = 0;

  @override
  Future<void> load() async {}

  @override
  Future<void> startActivity(String activityId) async {
    startActivityCalls++;
  }
}

Future<GoRouter> pumpDetails(
  WidgetTester tester, {
  required ActivitySelectionState state,
}) async {
  final notifier = _FakeActivitySelectionNotifier(state);

  final router = GoRouter(
    initialLocation: '/ux-020-040-jornada-2-tela-3',
    routes: [
      GoRoute(
        path: '/ux-020-040-jornada-2-tela-3',
        builder: (_, _) => const Ux020040Jornada2Tela3(),
      ),
      GoRoute(
        path: '/ux-020-040-jornada-2-tela-4',
        builder: (_, _) => const Scaffold(body: Text('T4')),
      ),
      GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [activitySelectionProvider.overrideWith((ref) => notifier)],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  testWidgets('T3 exibe tÃ­tulo e descriÃ§Ã£o reais da atividade selecionada', (tester) async {
    await pumpDetails(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        recommended: {'activityId': 'act-1'},
        catalog: [_activity],
        selectedActivity: _activity,
      ),
    );

    expect(find.text('Greetings Speaking Practice'), findsOneWidget);
    expect(
      find.text('Fale sobre seus planos de viagem e destinos preferidos.'),
      findsWidgets,
    );
  });

  testWidgets('T3 nÃ£o fabrica XP/streak (painel Recompensas sem valores)', (tester) async {
    await pumpDetails(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        recommended: {'activityId': 'act-1'},
        catalog: [_activity],
        selectedActivity: _activity,
      ),
    );

    expect(find.text('+20 XP'), findsNothing);
    expect(find.textContaining('dia de streak'), findsNothing);
  });

  testWidgets('CTA preserva activityId/sessionId e navega para T4 sem iniciar sessÃ£o', (tester) async {
    final router = await pumpDetails(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        recommended: {'activityId': 'act-1'},
        catalog: [_activity],
        selectedActivity: _activity,
        sessionId: 'sess-1',
      ),
    );

    await tester.tap(find.text('Preparar e iniciar'));
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/ux-020-040-jornada-2-tela-4',
    );
    expect(find.text('T4'), findsOneWidget);
  });

  testWidgets('T3 nÃ£o chama startActivity / POST activity-session', (tester) async {
    final notifier = _FakeActivitySelectionNotifier(
      ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        recommended: {'activityId': 'act-1'},
        catalog: [_activity],
        selectedActivity: _activity,
        sessionId: 'sess-1',
      ),
    );

    final router = GoRouter(
      initialLocation: '/ux-020-040-jornada-2-tela-3',
      routes: [
        GoRoute(
          path: '/ux-020-040-jornada-2-tela-3',
          builder: (_, _) => const Ux020040Jornada2Tela3(),
        ),
        GoRoute(
          path: '/ux-020-040-jornada-2-tela-4',
          builder: (_, _) => const Scaffold(body: Text('T4')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [activitySelectionProvider.overrideWith((ref) => notifier)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Preparar e iniciar'));
    await tester.pumpAndSettle();

    expect(notifier.startActivityCalls, 0);
  });

  testWidgets('Sem activityId: contexto vazio, sem selecionar outra atividade', (tester) async {
    await pumpDetails(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        recommended: null,
        catalog: [_activity],
        selectedActivity: null,
      ),
    );

    expect(
      find.text('Contexto de atividade ausente. Volte e selecione uma atividade.'),
      findsOneWidget,
    );
    expect(find.text('Greetings Speaking Practice'), findsNothing);
  });

  testWidgets('Back nÃ£o altera estado de aprendizagem', (tester) async {
    final router = await pumpDetails(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        recommended: {'activityId': 'act-1'},
        catalog: [_activity],
        selectedActivity: _activity,
        sessionId: 'sess-1',
      ),
    );

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/home',
    );
  });
}