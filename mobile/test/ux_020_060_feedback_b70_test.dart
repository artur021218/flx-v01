import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/home/presentation/ux_020_030_jornada_2_tela_3.dart';

import 'package:mobile/features/recommendation/screens/next_recommendation_screen.dart';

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
  _FakeApiClient({this.failRecommendation = false}) : super(_TokenStorage());
  final bool failRecommendation;
  final List<String> getCalls = [];
  final List<String> postCalls = [];
  int get recommendationCalls => getCalls.where((c) => c == '/recommendation/current').length;
  int get activitySessionPosts => postCalls.where((p) => p == '/activity-session').length;

  @override
  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? queryParameters}) async {
    getCalls.add(path);
    if (path == '/recommendation/current') {
      if (failRecommendation) {
        throw DioException(requestOptions: RequestOptions(path: path), response: Response(requestOptions: RequestOptions(path: path), statusCode: 500));
      }
      return Response<T>(requestOptions: RequestOptions(path: path), data: <String, dynamic>{'activityId': 'activity-real-1', 'title': 'Histórias', 'reason': 'Baseado no seu progresso', 'estimatedMinutes': 10} as T);
    }
    return Response<T>(requestOptions: RequestOptions(path: path), data: <String, dynamic>{'ok': true} as T);
  }

  @override
  Future<Response<T>> post<T>(String path, {Object? data, Map<String, dynamic>? queryParameters}) async {
    postCalls.add(path);
    return Response<T>(requestOptions: RequestOptions(path: path), data: <String, dynamic>{'ok': true} as T);
  }
}

Future<GoRouter> _pumpRouter(WidgetTester tester, {required _FakeApiClient apiClient}) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/feedback/sess-1',
    routes: [
      GoRoute(path: '/feedback/:sessionId', builder: (_, state) => Ux020030Jornada2Tela3(sessionId: state.pathParameters['sessionId'])),
      GoRoute(path: '/recommendation', builder: (_, _) => const Scaffold(body: Text('RECOMMENDATION 160'))),
    ],
  );
  await tester.pumpWidget(ProviderScope(overrides: [apiClientProvider.overrideWithValue(apiClient)], child: MaterialApp.router(routerConfig: router)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return router;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('H2 Feedback 150 -> B70 -> Recommendation 160', () {
    testWidgets('A/G/H: Feedback real sessionId; Iniciar triggers B70 once; reaches 160', (tester) async {
      final api = _FakeApiClient();
      final router = await _pumpRouter(tester, apiClient: api);
      await tester.pumpAndSettle();

      final feedback = tester.widget<Ux020030Jornada2Tela3>(find.byType(Ux020030Jornada2Tela3));
      expect(feedback.sessionId, 'sess-1');

      await tester.tap(find.text('Iniciar'));
      await tester.pumpAndSettle();

      expect(api.recommendationCalls, 1);
      expect(router.routeInformationProvider.value.uri.path, '/recommendation');
      expect(find.text('RECOMMENDATION 160'), findsOneWidget);
      expect(api.activitySessionPosts, 0);
      expect(router.routeInformationProvider.value.uri.path, isNot(contains('fake')));
    });

    testWidgets('D: double-tap does not duplicate B70 requests or navigation', (tester) async {
      final api = _FakeApiClient();
      final router = await _pumpRouter(tester, apiClient: api);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Iniciar'));
      await tester.pump();
      await tester.tap(find.text('Iniciar'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(api.recommendationCalls, 1);
      expect(router.routeInformationProvider.value.uri.path, '/recommendation');
      expect(find.text('RECOMMENDATION 160'), findsOneWidget);
    });

    testWidgets('E/F: B70 failure stays on Feedback; retry possible', (tester) async {
      final api = _FakeApiClient(failRecommendation: true);
      final router = await _pumpRouter(tester, apiClient: api);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Iniciar'));
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/feedback/sess-1');
      expect(find.byType(Ux020030Jornada2Tela3), findsOneWidget);
      expect(find.text('Iniciar'), findsOneWidget);
      expect(api.activitySessionPosts, 0);
    });

    testWidgets('H2: 160 Recommendation renders; no later flow navigation', (tester) async {
      final api = _FakeApiClient();
      final router = GoRouter(
        initialLocation: '/recommendation',
        routes: [GoRoute(path: '/recommendation', builder: (_, _) => const NextRecommendationScreen())],
      );
      await tester.pumpWidget(ProviderScope(overrides: [apiClientProvider.overrideWithValue(api)], child: MaterialApp.router(routerConfig: router)));
      await tester.pumpAndSettle();

      expect(find.text('Sua próxima atividade'), findsOneWidget);
      expect(api.recommendationCalls, 1);
      expect(router.routeInformationProvider.value.uri.path, '/recommendation');
    });

    test('L/M: no local score/XP/Supabase in Feedback screen', () {
      final src = File('lib/features/home/presentation/ux_020_030_jornada_2_tela_3.dart').readAsStringSync();
      expect(src.contains('calculateXp'), isFalse);
      expect(src.contains('calculateScore'), isFalse);
      expect(src.toLowerCase().contains('supabase'), isFalse);
    });
  });
}


