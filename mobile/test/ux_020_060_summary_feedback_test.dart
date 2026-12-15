import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/summary/screens/learning_summary_screen.dart';

/// Contrato UX-020-60-H1: Summary (140) -> B60 (reuso do payload) -> Feedback (150).
///
/// Verifica: CTA "Ver feedback completo" navega exatamente uma vez para a rota
/// de Feedback preservando o sessionId canônico; double-tap/rebuild não gera
/// navegação duplicada nem POST /activity-session (criação de sessão).

class _TokenStorage implements TokenStorage {
  @override
  Future<void> clearTokens() async {}
  @override
  Future<void> deleteToken() async {}
  @override
  Future<String?> getAccessToken() async => null;
  @override
  Future<String?> getRefreshToken() async => null;
  @override
  Future<bool> hasTokens() async => false;
  @override
  Future<String?> readToken() async => null;
  @override
  Future<void> saveAccessToken(String token) async {}
  @override
  Future<void> saveRefreshToken(String token) async {}
}

class _FakeApiClient extends ApiClient {
  _FakeApiClient() : super(_TokenStorage());

  final List<String> postCalls = [];

  int get activitySessionCreationPosts =>
      postCalls.where((p) => p == '/activity-session').length;

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    postCalls.add(path);

    if (path == '/activity-session/sess-1/summary') {
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: <String, dynamic>{
          'sessionId': 'sess-1',
          'duration': 120,
          'xp': 52,
          'topicsCompleted': 3,
          'overallScore': 85,
          'competencies': [
            {'name': 'Fluência', 'score': 85},
          ],
        } as T,
      );
    }

    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{'ok': true} as T,
    );
  }
}

Future<GoRouter> _pumpRouter(
  WidgetTester tester, {
  required _FakeApiClient apiClient,
}) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/summary/sess-1',
    routes: [
      GoRoute(
        path: '/summary/:sessionId',
        builder: (context, state) => LearningSummaryScreen(
          sessionId: state.pathParameters['sessionId']!,
        ),
      ),
      GoRoute(
        path: '/feedback/:sessionId',
        builder: (context, state) => Scaffold(
          body: Text('Feedback ${state.pathParameters['sessionId']}'),
        ),
      ),
      GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('Home'))),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(apiClient),
        tokenStorageProvider.overrideWithValue(_TokenStorage()),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );

  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return router;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('H1 Summary -> B60 -> Feedback', () {
    testWidgets('Scenario 1: CTA navigates exactly once preserving real sessionId', (
      tester,
    ) async {
      final api = _FakeApiClient();
      final router = await _pumpRouter(tester, apiClient: api);

      await tester.pumpAndSettle();
      expect(find.text('Ver feedback completo'), findsOneWidget);

      await tester.tap(find.text('Ver feedback completo'));
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/feedback/sess-1');
      expect(find.text('Feedback sess-1'), findsOneWidget);
    });

    testWidgets('Scenario 2: double-tap never duplicates navigation or session POST', (
      tester,
    ) async {
      final api = _FakeApiClient();
      final router = await _pumpRouter(tester, apiClient: api);

      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver feedback completo'));
      await tester.pump();
      // Second tap while the first navigation already fired.
      await tester.tap(find.text('Ver feedback completo'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/feedback/sess-1');
      expect(find.text('Feedback sess-1'), findsOneWidget);
      expect(api.activitySessionCreationPosts, 0);
      // Summary fetch happened exactly once (no redundant B60 call on rebuild).
      expect(
        api.postCalls.where((p) => p == '/activity-session/sess-1/summary').length,
        1,
      );

      // Simulate a rebuild: provider state change must not re-navigate.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            apiClientProvider.overrideWithValue(api),
            tokenStorageProvider.overrideWithValue(_TokenStorage()),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/feedback/sess-1');
      expect(find.text('Feedback sess-1'), findsOneWidget);
    });
  });
}