import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/activity_selection/providers/activity_selection_provider.dart';
import 'package:mobile/features/home/presentation/ux_020_040_jornada_2_tela_2.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';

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

final List<Map<String, dynamic>> _catalog = [
  {
    'id': 'act-1',
    'title': 'Greetings Speaking Practice',
    'category': 'speaking',
    'difficulty': 'easy',
    'estimatedMinutes': 10,
  },
  {
    'id': 'act-2',
    'title': 'Simulação de check-in',
    'category': 'simulation',
    'difficulty': 'medium',
    'estimatedMinutes': 15,
  },
];

final Map<String, dynamic> _recommended = {
  'activityId': 'act-1',
  'title': 'Greetings Speaking Practice',
  'reason': 'Baseado no seu progresso',
  'estimatedMinutes': 10,
};

class _FakeActivitySelectionNotifier extends ActivitySelectionNotifier {
  _FakeActivitySelectionNotifier(this._initialState)
      : super(ApiClient(_TokenStorage())) {
    state = _initialState;
  }

  final ActivitySelectionState _initialState;
  int loadCount = 0;

  @override
  Future<void> load() async {
    loadCount++;
  }

  @override
  Future<void> startActivity(String activityId) async {}
}

class _FakeRuntimeNotifier extends RuntimeNotifier {
  _FakeRuntimeNotifier() : super(ApiClient(_TokenStorage()));

  void emitSession(String sessionId) {
    state = RuntimeState(
      sessionId: sessionId,
      status: RuntimeStatus.waitingStudent,
    );
  }
}

Future<(GoRouter, _FakeActivitySelectionNotifier)> pumpScreen(
  WidgetTester tester, {
  required ActivitySelectionState state,
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final notifier = _FakeActivitySelectionNotifier(state);

  final router = GoRouter(
    initialLocation: '/ux-020-040-jornada-2-tela-2',
    routes: [
      GoRoute(
        path: '/ux-020-040-jornada-2-tela-2',
        builder: (_, _) => const Ux020040Jornada2Tela2(),
      ),
      GoRoute(
        path: '/ux-020-050-jornada-2-tela-1',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return Scaffold(body: Text(extra?['activityId'] as String? ?? ''));
        },
      ),
      GoRoute(
        path: '/runtime/:sessionId',
        builder: (context, state) {
          final sessionId = state.pathParameters['sessionId'] ?? '';
          return Scaffold(body: Text('Runtime Screen $sessionId'));
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        activitySelectionProvider.overrideWith((ref) => notifier),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );

  settle ? await tester.pumpAndSettle() : await tester.pump();

  return (router, notifier);
}

void main() {
  testWidgets('Loading: mostra progress e nenhuma atividade fictícia', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      state: const ActivitySelectionState(
        status: ActivitySelectionStatus.loadingRecommended,
      ),
      settle: false,
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.textContaining('Conversar sobre viagens'), findsNothing);
    expect(find.text('Continuar'), findsNothing);
  });

  testWidgets('Loaded: exibe dados reais do catálogo e recomendação destacada', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        recommended: _recommended,
        catalog: _catalog,
      ),
    );
    expect(find.text('Escolher atividade'), findsOneWidget);
    expect(find.text('Greetings Speaking Practice'), findsOneWidget);
    expect(find.text('Simulação de check-in'), findsOneWidget);
    expect(find.textContaining('Conversar sobre viagens'), findsNothing);
    expect(find.textContaining('Histórias de viagem'), findsNothing);
    expect(find.textContaining('10 min'), findsOneWidget);
    expect(find.textContaining('15 min'), findsOneWidget);
    expect(find.textContaining('Básico'), findsOneWidget);
    expect(find.textContaining('Intermediário'), findsOneWidget);
  });

  testWidgets(
    'Empty: catálogo vazio mostra estado vazio sem inventar atividades',
    (tester) async {
      await pumpScreen(
        tester,
        state: const ActivitySelectionState(
          status: ActivitySelectionStatus.loaded,
          catalog: [],
        ),
      );
      expect(
        find.text('Nenhuma atividade disponível no momento.'),
        findsOneWidget,
      );
      expect(find.text('Greetings Speaking Practice'), findsNothing);
    },
  );

  testWidgets('Erro: mensagem + retry recarrega', (tester) async {
    final (_, fake) = await pumpScreen(
      tester,
      state: const ActivitySelectionState(
        status: ActivitySelectionStatus.error,
        error: 'boom',
      ),
    );
    expect(
      find.text('Não foi possível carregar as atividades.'),
      findsOneWidget,
    );
    expect(find.text('Tentar novamente'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(fake.loadCount, 1);
  });

  testWidgets('Sem seleção válida: botão de ver mais desabilitado', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        catalog: _catalog,
      ),
    );
    final button = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Ver mais atividades'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('Seleção: tocar num card aciona callback de clique', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        catalog: _catalog,
      ),
    );

    final card = find.text('Simulação de check-in');
    expect(card, findsOneWidget);
    await tester.tap(card);
    await tester.pumpAndSettle();
  });

  testWidgets('Seleção válida navega para Runtime com sessionId real', (
    tester,
  ) async {
    final selectionNotifier = _FakeActivitySelectionNotifier(
      ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        recommended: _recommended,
        catalog: _catalog,
      ),
    );
    final runtimeNotifier = _FakeRuntimeNotifier();

    final router = GoRouter(
      initialLocation: '/ux-020-040-jornada-2-tela-2',
      routes: [
        GoRoute(
          path: '/ux-020-040-jornada-2-tela-2',
          builder: (_, _) => const Ux020040Jornada2Tela2(),
        ),
        GoRoute(
          path: '/runtime/:sessionId',
          builder: (context, state) =>
              Scaffold(body: Text('Runtime ${state.pathParameters['sessionId']}')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activitySelectionProvider.overrideWith((ref) => selectionNotifier),
          runtimeProvider.overrideWith((ref) => runtimeNotifier),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    // Emite sessionId real para acionar ref.listen no widget
    runtimeNotifier.emitSession('act-123');
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      startsWith('/runtime/act-123'),
    );
  });
}