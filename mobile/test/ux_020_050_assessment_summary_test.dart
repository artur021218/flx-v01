import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/assessment/providers/assessment_provider.dart';
import 'package:mobile/features/assessment/screens/assessment_screen.dart';
import 'package:mobile/features/summary/screens/learning_summary_screen.dart';

/// Contrato UX-020-050-H4: Assessment (130) -> B50 -> Summary (140).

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
class _CountingApiClient extends ApiClient {
  _CountingApiClient({
    Map<String, dynamic>? assessmentPayload,
    this.assessmentNotFound = false,
    this.failGenerate = false,
  })  : assessmentPayload = assessmentPayload ?? assessmentFixture(),
        super(_TokenStorage());

  final Map<String, dynamic> assessmentPayload;
  final bool assessmentNotFound;
  final bool failGenerate;

  final List<String> getCalls = [];
  final List<String> postCalls = [];

  int get generateCalls =>
      postCalls.where((p) => p == '/assessment/sess-1/generate').length;
  int get activitySessionPosts =>
      postCalls.where((p) => p == '/activity-session').length;

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    getCalls.add(path);

    if (assessmentNotFound && path == '/assessment/sess-1') {
      throw DioException(
        requestOptions: RequestOptions(path: path),
        response: Response(
          requestOptions: RequestOptions(path: path),
          statusCode: 404,
        ),
      );
    }

    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: assessmentPayload as T,
    );
  }

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    postCalls.add(path);

    if (failGenerate && path == '/assessment/sess-1/generate') {
      throw DioException(
        requestOptions: RequestOptions(path: path),
        response: Response(
          requestOptions: RequestOptions(path: path),
          statusCode: 500,
        ),
      );
    }

    if (path == '/activity-session/sess-1/summary') {
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: summaryFixture() as T,
      );
    }

    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: assessmentPayload as T,
    );
  }
}

Map<String, dynamic> assessmentFixture() => {
      'overallScore': 85,
      'fluencyScore': 85,
      'pronunciationScore': 80,
      'grammarScore': 88,
      'vocabularyScore': 90,
      'feedback': {
        'summary': 'Bom trabalho',
        'strengths': ['Fluência'],
        'improvements': ['Entonação'],
        'recommendation': 'Pratique frases longas',
      },
    };

Map<String, dynamic> summaryFixture() => {
      'sessionId': 'sess-1',
      'duration': 120,
      'xp': 52,
      'topicsCompleted': 3,
      'overallScore': 85,
      'competencies': [
        {'name': 'Fluência', 'score': 85},
      ],
    };
Future<GoRouter> _pumpRouter(
  WidgetTester tester, {
  required _CountingApiClient apiClient,
}) async {
  final router = GoRouter(
    initialLocation: '/assessment/sess-1',
    routes: [
      GoRoute(
        path: '/assessment/:sessionId',
        builder: (context, state) =>
            AssessmentScreen(sessionId: state.pathParameters['sessionId']!),
      ),
      GoRoute(
        path: '/summary/:sessionId',
        builder: (context, state) => LearningSummaryScreen(
          sessionId: state.pathParameters['sessionId']!,
        ),
      ),
      GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('Home'))),
    ],
  );

  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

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

  group('H4 Assessment -> B50 -> Summary', () {
    testWidgets('A: existing assessment loads; CTA navigates once with sessionId', (
      tester,
    ) async {
      final api = _CountingApiClient();
      final router = await _pumpRouter(tester, apiClient: api);

      expect(api.getCalls, contains('/assessment/sess-1'));
      await tester.pumpAndSettle();
      expect(find.text('Ver resumo da atividade'), findsOneWidget);

      await tester.tap(find.text('Ver resumo da atividade'));
      await tester.pumpAndSettle();

      expect(api.generateCalls, 0);
      expect(router.routeInformationProvider.value.uri.path, '/summary/sess-1');

    });

    testWidgets('B50 generate fires exactly once on missing assessment; double-tap blocked', (
      tester,
    ) async {
      final api = _CountingApiClient(assessmentNotFound: true);
      final router = await _pumpRouter(tester, apiClient: api);

      await tester.pumpAndSettle();
      expect(api.generateCalls, 1); // GET 404 -> POST /generate just once

      await tester.tap(find.text('Ver resumo da atividade'));
      await tester.pump();
      await tester.tap(find.text('Ver resumo da atividade'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(api.generateCalls, 1);
      expect(api.activitySessionPosts, 0);
      expect(router.routeInformationProvider.value.uri.path, '/summary/sess-1');
      expect(router.routeInformationProvider.value.uri.path, isNot(contains('fake')));
    });
    testWidgets('B50 failure stays on Assessment; retry keeps same screen', (
      tester,
    ) async {
      final api = _CountingApiClient(assessmentNotFound: true, failGenerate: true);
      final router = await _pumpRouter(tester, apiClient: api);

      await tester.pumpAndSettle();
      expect(find.text('Tentar novamente'), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, '/assessment/sess-1');
      expect(router.routeInformationProvider.value.uri.path, isNot(contains('summary')));
      expect(api.activitySessionPosts, 0);

      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();
      expect(api.generateCalls, 2);
      expect(router.routeInformationProvider.value.uri.path, '/assessment/sess-1');
    });

    testWidgets('duplicate CTA taps push Summary exactly once', (tester) async {
      final api = _CountingApiClient();
      final router = await _pumpRouter(tester, apiClient: api);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ver resumo da atividade'));
      await tester.pump();
      await tester.tap(find.text('Ver resumo da atividade'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/summary/sess-1');
      expect(api.generateCalls, 0);
      expect(api.activitySessionPosts, 0);
    });

    test('notifier: prepareForSummary idempotent after load; no duplicate GET', () async {
      final api = _CountingApiClient();
      final notifier = AssessmentNotifier(api);

      await notifier.load('sess-1');
      expect(notifier.state.status, AssessmentStatus.loaded);

      final ok1 = await notifier.prepareForSummary('sess-1');
      final ok2 = await notifier.prepareForSummary('sess-1');

      expect(ok1, isTrue);
      expect(ok2, isTrue);
      expect(api.getCalls.where((g) => g == '/assessment/sess-1').length, 1);
      expect(api.generateCalls, 0);
    });

    test('notifier: in-flight guard suppresses duplicate dispatch', () async {
      final api = _CountingApiClient();
      final notifier = AssessmentNotifier(api);

      final f1 = notifier.load('sess-1');
      final f2 = notifier.load('sess-1');
      await Future.wait([f1, f2]);

      expect(api.getCalls.where((g) => g == '/assessment/sess-1').length, 1);
      expect(notifier.state.status, AssessmentStatus.loaded);
    });
  });
}




