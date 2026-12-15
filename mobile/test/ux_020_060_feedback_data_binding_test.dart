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
import 'package:mobile/features/summary/providers/summary_provider.dart';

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

  int get recommendationCalls => getCalls.where((c) => c == '/recommendation/current').length;
  int get activitySessionPosts => postCalls.where((p) => p == '/activity-session').length;

  @override
  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? queryParameters}) async {
    getCalls.add(path);
    if (path == '/recommendation/current') {
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: <String, dynamic>{
          'activityId': 'activity-rec-1',
          'title': 'Histórias de viagem',
          'reason': 'Baseado no seu progresso',
          'estimatedMinutes': 10,
        } as T,
      );
    }
    return Response<T>(requestOptions: RequestOptions(path: path), data: <String, dynamic>{'ok': true} as T);
  }

  @override
  Future<Response<T>> post<T>(String path, {Object? data, Map<String, dynamic>? queryParameters}) async {
    postCalls.add(path);
    return Response<T>(requestOptions: RequestOptions(path: path), data: <String, dynamic>{'ok': true} as T);
  }
}

class _FakeSummaryNotifier extends StateNotifier<SummaryState> implements SummaryNotifier {
  _FakeSummaryNotifier(super.state);
  @override
  Future<void> load(String sessionId) async {}
  @override
  Future<Map<String, dynamic>> startForLesson(String lessonId) async =>
      <String, dynamic>{};
}

SummaryState _sampleSummaryState() => const SummaryState(
  status: SummaryStatus.loaded,
  overallScore: 88.0,
  xp: 120,
  durationSeconds: 522,
  topicsCompleted: 5,
  competencies: [
    MapEntry('Vocabulário', 92.0),
    MapEntry('Gramática', 85.0),
    MapEntry('Fluência', 88.0),
    MapEntry('Pronúncia', 90.0),
  ],
);

Future<GoRouter> _pumpRouter(WidgetTester tester, {
  required _FakeApiClient apiClient,
  SummaryState? summaryState,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/feedback/sess-1',
    routes: [
      GoRoute(
        path: '/feedback/:sessionId',
        builder: (_, state) => Ux020030Jornada2Tela3(
          sessionId: state.pathParameters['sessionId'],
        ),
      ),
      GoRoute(
        path: '/recommendation',
        builder: (_, _) => const Scaffold(body: Text('RECOMMENDATION 160')),
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(apiClient),
        if (summaryState != null)
          summaryProvider.overrideWith((ref) => _FakeSummaryNotifier(summaryState)),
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

  group('H4 Feedback 150 Data Binding', () {
    testWidgets('Scenario 1: Feedback renders real score, XP, duration, and competencies', (tester) async {
      final api = _FakeApiClient();
      await _pumpRouter(
        tester,
        apiClient: api,
        summaryState: _sampleSummaryState(),
      );
      await tester.pumpAndSettle();

      // Real score 88%
      expect(find.text('88%'), findsWidgets);
      // Real XP +120 XP
      expect(find.text('+120 XP'), findsOneWidget);
      // Real duration formatted (522s -> 8m 42s)
      expect(find.text('8m 42s'), findsOneWidget);
      // Real competency score (Vocabulário 92%)
      expect(find.text('92%'), findsOneWidget);
      // Real greeting with 88% overallScore
      expect(find.textContaining('88% de aproveitamento'), findsOneWidget);
    });

    testWidgets('Scenario 2: Primary CTA triggers B70 exactly once, guarded, zero POST /activity-session', (tester) async {
      final api = _FakeApiClient();
      final router = await _pumpRouter(
        tester,
        apiClient: api,
        summaryState: _sampleSummaryState(),
      );
      await tester.pumpAndSettle();

      expect(find.text('Iniciar'), findsOneWidget);
      await tester.tap(find.text('Iniciar'));
      await tester.pump();
      await tester.tap(find.text('Iniciar'), warnIfMissed: false);
      await tester.pumpAndSettle();

      // B70 trigger only once
      expect(api.recommendationCalls, 1);
      // Navigated to 160 Recommendation
      expect(router.routeInformationProvider.value.uri.path, '/recommendation');
      expect(find.text('RECOMMENDATION 160'), findsOneWidget);
      // Zero session creation from feedback
      expect(api.activitySessionPosts, 0);
    });

    test('Protection: no local score calculation or Supabase in Feedback', () {
      final src = File('lib/features/home/presentation/ux_020_030_jornada_2_tela_3.dart').readAsStringSync();
      expect(src.contains('calculateXp'), isFalse);
      expect(src.contains('calculateScore'), isFalse);
      expect(src.toLowerCase().contains('supabase'), isFalse);
    });
  });
}
