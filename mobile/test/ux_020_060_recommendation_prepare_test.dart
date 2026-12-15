import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/recommendation/screens/next_recommendation_screen.dart';

/// Contrato UX-020-60-H3: 160 Recommendation -> POST /activity-session (nova
/// sessao) -> 110 Prepare & Start.
class _TokenStorage implements TokenStorage {
  @override Future<void> clearTokens() async {}
  @override Future<void> deleteToken() async {}
  @override Future<String?> getAccessToken() async => null;
  @override Future<String?> getRefreshToken() async => null;
  @override Future<bool> hasTokens() async => false;
  @override Future<String?> readToken() async => null;
  @override Future<void> saveAccessToken(String token) async {}
  @override Future<void> saveRefreshToken(String token) async {}
}

class _FakeApiClient extends ApiClient {
  _FakeApiClient() : super(_TokenStorage());
  final List<String> getCalls = [];
  final List<String> postCalls = [];
  int postCount = 0;
  int get activitySessionPosts => postCalls.where((p) => p == '/activity-session').length;
  int get sessionCreationPosts => activitySessionPosts;

  @override
  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? queryParameters}) async {
    getCalls.add(path);
    if (path == '/recommendation/current') {
      return Response<T>(requestOptions: RequestOptions(path: path), data: <String, dynamic>{'activityId': 'activity-rec-1', 'title': 'Historias', 'reason': 'Baseado no seu progresso', 'estimatedMinutes': 10} as T);
    }
    return Response<T>(requestOptions: RequestOptions(path: path), data: <String, dynamic>{'ok': true} as T);
  }

  @override
  Future<Response<T>> post<T>(String path, {Object? data, Map<String, dynamic>? queryParameters}) async {
    postCalls.add(path);
    if (path == '/activity-session') {
      postCount++;
      return Response<T>(requestOptions: RequestOptions(path: path), data: <String, dynamic>{'sessionId': 'session-new-$postCount', 'activityId': 'activity-rec-1', 'status': 'READY'} as T);
    }
    return Response<T>(requestOptions: RequestOptions(path: path), data: <String, dynamic>{'ok': true} as T);
  }
}

Future<GoRouter> _pumpRouter(WidgetTester tester, {required _FakeApiClient apiClient}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/recommendation',
    routes: [
      GoRoute(path: '/recommendation', builder: (_, _) => const NextRecommendationScreen()),
      GoRoute(path: '/start/:sessionId', builder: (_, state) => Scaffold(body: Text('110 START ${state.pathParameters['sessionId']}'))),
    ],
  );
  await tester.pumpWidget(ProviderScope(overrides: [apiClientProvider.overrideWithValue(apiClient)], child: MaterialApp.router(routerConfig: router)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return router;
}

Future<void> _scrollToStart(WidgetTester tester) async {  await tester.scrollUntilVisible(find.text('Iniciar próxima atividade'), 200, scrollable: find.byType(Scrollable).first);  await tester.pump();}void main() {  TestWidgetsFlutterBinding.ensureInitialized();  group('H3 Recommendation 160 -> POST /activity-session -> 110 Prepare & Start', () {    testWidgets('A: CTA cria nova sessão e navega exatamente 1x para 110', (tester) async {      final api = _FakeApiClient();      final router = await _pumpRouter(tester, apiClient: api);      await tester.pumpAndSettle();      await _scrollToStart(tester);      await tester.tap(find.text('Iniciar próxima atividade'));      await tester.pumpAndSettle();      expect(api.sessionCreationPosts, 1);      expect(router.routeInformationProvider.value.uri.path, '/start/session-new-1');      expect(find.text('110 START session-new-1'), findsOneWidget);    });    testWidgets('B: double-tap nao duplica POST nem reutiliza sessao', (tester) async {      final api = _FakeApiClient();      final router = await _pumpRouter(tester, apiClient: api);      await tester.pumpAndSettle();      await _scrollToStart(tester);      await tester.tap(find.text('Iniciar próxima atividade'));      await tester.pump();      await tester.tap(find.text('Iniciar próxima atividade'), warnIfMissed: false);      await tester.pumpAndSettle();      expect(api.activitySessionPosts, 1);      expect(router.routeInformationProvider.value.uri.path, '/start/session-new-1');      expect(find.text('110 START session-new-1'), findsOneWidget);    });  });}