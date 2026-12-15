import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/activity_selection/providers/activity_selection_provider.dart';
import 'package:mobile/features/home/presentation/ux_020_040_t4.dart' as t4;
import 'package:mobile/features/home/presentation/ux_jornada_2_mockup_widgets.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';
import 'package:mobile/features/speech/providers/speech_provider.dart';
import 'package:mobile/features/speech/repositories/speech_repository.dart';
import 'package:mobile/features/speech/services/player_service.dart';
import 'package:mobile/features/speech/services/recorder_service.dart';
import 'package:mobile/features/speech/services/speech_to_text_service.dart';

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
  'id': 'act-real-1',
  'title': 'Greetings Speaking Practice',
  'description': 'Fale sobre seus planos.',
};

class _FakeSelectionNotifier extends ActivitySelectionNotifier {
  _FakeSelectionNotifier(this._state) : super(ApiClient(_TokenStorage())) {
    state = _state;
  }

  final ActivitySelectionState _state;
  int startActivityCalls = 0;
  String? lastActivityId;

  /// Quando true, `startActivity` fica em `creatingSession` (pedido pendente),
  /// simulando a janela em que o CTA deve estar desabilitado.
  bool hold = false;

  @override
  Future<void> load() async {}

  @override
  Future<void> startActivity(String activityId) async {
    startActivityCalls++;
    lastActivityId = activityId;
    state = _state.copyWith(status: ActivitySelectionStatus.creatingSession);
    if (!hold) {
      state = _state.copyWith(
        status: ActivitySelectionStatus.sessionReady,
        sessionId: 'sess-real-1',
      );
    }
  }
}

class _FakeRuntimeNotifier extends RuntimeNotifier {
  _FakeRuntimeNotifier() : super(ApiClient(_TokenStorage()));

  int loadSessionCalls = 0;

  @override
  Future<void> loadSession(String sessionId) async {
    loadSessionCalls++;
    state = state.copyWith(
      status: RuntimeStatus.loadingRuntime,
      sessionId: sessionId,
    );
  }
}

class _FakeSpeechRepository extends SpeechRepository {
  _FakeSpeechRepository()
    : super(
        ApiClient(_TokenStorage()),
        RecorderService(),
        PlayerService(),
        SpeechToTextService(),
      );

  @override
  Future<bool> hasPermission() async => true;
}

Future<(GoRouter, _FakeSelectionNotifier, _FakeRuntimeNotifier)> pumpT4(
  WidgetTester tester, {
  required ActivitySelectionState state,
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final selection = _FakeSelectionNotifier(state);
  final runtime = _FakeRuntimeNotifier();

  final router = GoRouter(
    initialLocation: '/ux-020-040-jornada-2-tela-4',
    routes: [
      GoRoute(
        path: '/ux-020-040-jornada-2-tela-4',
        builder: (_, _) => const t4.Ux020040Jornada2Tela4(),
      ),
      GoRoute(
        path: '/runtime/:sessionId',
        builder: (context, state) => Scaffold(
          body: Text('Runtime ${state.pathParameters['sessionId']}'),
        ),
      ),
      GoRoute(
        path: '/ux-020-040-jornada-2-tela-3',
        builder: (_, _) => const Scaffold(body: Text('T3')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        activitySelectionProvider.overrideWith((ref) => selection),
        runtimeProvider.overrideWith((ref) => runtime),
        speechRepositoryProvider.overrideWith((ref) => _FakeSpeechRepository()),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  settle ? await tester.pumpAndSettle() : await tester.pump();

  return (router, selection, runtime);
}

void main() {
  testWidgets('CTA habilitado quando activityId real presente', (tester) async {
    await pumpT4(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        selectedActivity: _activity,
        catalog: [_activity],
      ),
    );

    final btn = tester.widget<UxPrimaryButton>(find.byType(UxPrimaryButton));
    expect(btn.onPressed, isNotNull);
    expect(find.text('Iniciar atividade'), findsOneWidget);
  });

  testWidgets('Sem activityId: CTA desabilitado e nenhuma chamada', (tester) async {
    final (_, selection, runtime) = await pumpT4(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        selectedActivity: null,
        catalog: [_activity],
      ),
    );

    final btn = tester.widget<UxPrimaryButton>(find.byType(UxPrimaryButton));
    expect(btn.onPressed, isNull);
    expect(selection.startActivityCalls, 0);
    expect(runtime.loadSessionCalls, 0);
  });

  testWidgets('T4 nao exibe teste manual de microfone', (tester) async {
    final (_, selection, runtime) = await pumpT4(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        selectedActivity: _activity,
        catalog: [_activity],
      ),
    );

    expect(find.textContaining('Teste agora'), findsNothing);
    expect(find.textContaining('Testar novamente'), findsNothing);
    expect(find.text('Pronto para a atividade'), findsOneWidget);
    expect(selection.startActivityCalls, 0);
    expect(runtime.loadSessionCalls, 0);
  });


  testWidgets('LEGACY removido: teste manual de microfone nao existe mais', (tester) async {
    final (_, selection, runtime) = await pumpT4(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        selectedActivity: _activity,
        catalog: [_activity],
      ),
    );

    await tester.tap(find.text('Teste agora  \u203A'));
    await tester.pump();

    expect(selection.startActivityCalls, 0);
    expect(runtime.loadSessionCalls, 0);
  });

  testWidgets('Iniciar atividade envia activityId EXATO (uma chamada)', (tester) async {
    final (_, selection, runtime) = await pumpT4(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        selectedActivity: _activity,
        catalog: [_activity],
      ),
    );

    await tester.tap(find.text('Iniciar atividade'));
    await tester.pumpAndSettle();

    expect(selection.startActivityCalls, 1);
    expect(selection.lastActivityId, 'act-real-1');
    expect(runtime.loadSessionCalls, 1);
  });

  testWidgets('Duplo toque nao gera segunda sessao', (tester) async {
    final (_, selection, runtime) = await pumpT4(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        selectedActivity: _activity,
        catalog: [_activity],
      ),
    );
    selection.hold = true; // pedido pendente: CTA deve ficar desabilitado

    await tester.tap(find.text('Iniciar atividade'));
    await tester.pump();
    // Durante creatingSession o CTA está desabilitado (não recria).
    final btn = tester.widget<UxPrimaryButton>(find.byType(UxPrimaryButton));
    expect(btn.onPressed, isNull);

    await tester.tap(find.text('Iniciar atividade'), warnIfMissed: false);
    await tester.pump();

    expect(selection.startActivityCalls, 1); // um toque, UMA chamada
    expect(runtime.loadSessionCalls, 0); // nada navegou durante pendência
  });

  testWidgets('Sucesso navega para /runtime apenas com sessionId real', (tester) async {
    final (router, _, runtime) = await pumpT4(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        selectedActivity: _activity,
        catalog: [_activity],
      ),
    );

    await tester.tap(find.text('Iniciar atividade'));
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/runtime/sess-real-1',
    );
    expect(runtime.loadSessionCalls, 1);
  });

  testWidgets('Falha de sessao permanece em T4 e permite retry', (tester) async {
    final (router, _, runtime) = await pumpT4(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.error,
        selectedActivity: _activity,
        catalog: [_activity],
        error: 'boom',
      ),
    );

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/ux-020-040-jornada-2-tela-4',
    );
    expect(runtime.loadSessionCalls, 0);
    expect(find.text('Preparar e iniciar'), findsOneWidget);
  });

  testWidgets('Back nao cria sessao', (tester) async {
    final (_, selection, runtime) = await pumpT4(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.loaded,
        selectedActivity: _activity,
        catalog: [_activity],
      ),
    );

    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();

    expect(selection.startActivityCalls, 0);
    expect(runtime.loadSessionCalls, 0);
  });

  testWidgets('Sessao existente preservada (nao recria)', (tester) async {
    final (_, selection, runtime) = await pumpT4(
      tester,
      state: ActivitySelectionState(
        status: ActivitySelectionStatus.sessionReady,
        selectedActivity: _activity,
        catalog: [_activity],
        sessionId: 'sess-keep',
      ),
    );

    await tester.tap(find.text('Iniciar atividade'));
    await tester.pumpAndSettle();

    expect(selection.startActivityCalls, 0);
    expect(runtime.loadSessionCalls, 1);
  });
}