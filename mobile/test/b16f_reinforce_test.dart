/// B16-F — REINFORCE V1 end-to-end no Mobile.
///
/// Prova que o Mobile:
///   - apenas INTERPRETA `suggestedState`/`retryActivityId` vindos do backend
///     (NÃO calcula thresholds <70 / 70–89 / >=90);
///   - não cria sessão em load()/rebuild()/reentrada da Summary;
///   - só cria a nova session no toque EXPLÍCITO do CTA "Praticar novamente",
///     via POST /activity-session com a MESMA activityId;
///   - protege contra double-tap (apenas 1 POST /activity-session);
///   - preserva o Gold Path CONTINUE → "Próxima atividade" → for-lesson.
///
/// Run: flutter test test/b16f_reinforce_test.dart
library;

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/learning/models/current_lesson.dart';
import 'package:mobile/features/learning/providers/course_provider.dart';
import 'package:mobile/features/learning/repositories/course_repository.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';
import 'package:mobile/features/runtime/repositories/runtime_repository.dart';
import 'package:mobile/features/summary/providers/summary_provider.dart';
import 'package:mobile/features/summary/screens/learning_summary_screen.dart';

// ── Storage ──────────────────────────────────────────────────────────────────
class _TokenStorage extends TokenStorage {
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

// ── ApiClient fake ──────────────────────────────────────────────────────────
class _B16Api extends ApiClient {
  _B16Api() : super(_TokenStorage());

  final List<String> posts = [];
  int activitySessionCreateCalls = 0;
  int forLessonCalls = 0;
  String? lastActivityCreateId;
  Map<String, dynamic>? summaryPayload;

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    posts.add(path);

    if (path == '/activity-session') {
      activitySessionCreateCalls++;
      lastActivityCreateId = (data is Map) ? data['activityId'] as String? : null;
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        statusCode: 200,
        data: <String, dynamic>{
          'sessionId': 'retry-sess-1',
          'activityId': lastActivityCreateId,
          'status': 'READY',
        } as T,
      );
    }
    if (path == '/activity-session/for-lesson') {
      forLessonCalls++;
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        statusCode: 200,
        data: <String, dynamic>{
          'sessionId': 'sess-from-lesson',
          'activityId': 'act-next',
          'lessonId': (data is Map) ? data['lessonId'] : null,
        } as T,
      );
    }
    if (path == '/activity-session/sess-1/summary') {
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        statusCode: 200,
        data: (summaryPayload ?? <String, dynamic>{}) as T,
      );
    }
    throw UnsupportedError('Unexpected POST: $path');
  }

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: <String, dynamic>{'ok': true} as T,
    );
  }
}

// ── RuntimeNotifier probe (não toca audio/rede no load) ─────────────────────
class _ProbeRuntime extends RuntimeNotifier {
  _ProbeRuntime(this.api) : super(api);
  final ApiClient api;
  final List<String> loadedSessions = [];

  @override
  Future<void> loadSession(String sessionId) async {
    loadedSessions.add(sessionId);
    state = state.copyWith(status: RuntimeStatus.loadingTopic, sessionId: sessionId);
  }

  @override
  Future<void> startRecording() async {}
  @override
  Future<void> stopRecording() async {}
  @override
  Future<void> nextTopic() async {}
}

// ── Summary notifier fake (controla o estado adaptativo servido) ────────────
class _FakeSummaryNotifier extends SummaryNotifier {
  _FakeSummaryNotifier({this.suggestedState, this.retryActivityId})
      : super(_B16Api(), RuntimeRepository(_B16Api()));

  final String? suggestedState;
  final String? retryActivityId;

  @override
  Future<void> load(String sessionId) async {
    state = SummaryState(
      status: SummaryStatus.loaded,
      xp: 40,
      overallScore: 55,
      suggestedState: suggestedState,
      retryActivityId: retryActivityId,
    );
  }
}

// ── Course repository fake (para o Gold Path CONTINUE) ──────────────────────
class _FakeCourseRepository extends CourseRepository {
  _FakeCourseRepository() : super(_B16Api());
  @override
  Future<CurrentLesson> getCurrentLesson() async => const CurrentLesson(
        lessonId: 'lesson-xyz',
        title: 'Greetings',
        unitNumber: 1,
        lessonNumber: 2,
        courseCode: 'en-a1',
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SummaryNotifier — B16-F (interpreta, não calcula)', () {
    test('load() mapeia suggestedState/retryActivityId e NÃO cria session', () async {
      final api = _B16Api()
        ..summaryPayload = <String, dynamic>{
          'sessionId': 'sess-1',
          'duration': 120,
          'xp': 40,
          'topicsCompleted': 3,
          'overallScore': 55,
          'competencies': <dynamic>[],
          'speechSeconds': 0,
          'exerciseSeconds': 0,
          'sessionActiveSeconds': 0,
          'suggestedState': 'REINFORCE',
          'retryActivityId': 'act-orig',
        };
      final notifier = SummaryNotifier(api, RuntimeRepository(api));

      await notifier.load('sess-1');

      expect(notifier.state.status, SummaryStatus.loaded);
      expect(notifier.state.suggestedState, 'REINFORCE');
      expect(notifier.state.retryActivityId, 'act-orig');
      // load() só chamou o endpoint do Summary — NUNCA criou /activity-session.
      expect(api.activitySessionCreateCalls, 0);
      expect(api.posts.where((p) => p == '/activity-session'), isEmpty);
    });

    test('load() de CONTINUE traz suggestedState=CONTINUE e retryActivityId null', () async {
      final api = _B16Api()
        ..summaryPayload = <String, dynamic>{
          'sessionId': 'sess-1',
          'duration': 120,
          'xp': 50,
          'topicsCompleted': 3,
          'overallScore': 82,
          'competencies': <dynamic>[],
          'speechSeconds': 0,
          'exerciseSeconds': 0,
          'sessionActiveSeconds': 0,
          'suggestedState': 'CONTINUE',
          'retryActivityId': null,
        };
      final notifier = SummaryNotifier(api, RuntimeRepository(api));

      await notifier.load('sess-1');

      expect(notifier.state.suggestedState, 'CONTINUE');
      expect(notifier.state.retryActivityId, isNull);
    });
  });

  group('RuntimeNotifier.startActivity — B16-F (cria UMA session p/ mesma Activity)', () {
    test('POST /activity-session com a mesma activityId e carrega a sessão', () async {
      final api = _B16Api();
      final runtime = _ProbeRuntime(api);

      final ok = await runtime.startActivity('act-orig');

      expect(ok, isTrue);
      expect(api.activitySessionCreateCalls, 1);
      expect(api.lastActivityCreateId, 'act-orig');
      expect(runtime.loadedSessions, ['retry-sess-1']);
      // Não usa o caminho for-lesson (Gold Path) no reforço.
      expect(api.forLessonCalls, 0);
    });
  });

  group('Summary screen — B16-F (REINFORCE x CONTINUE)', () {
    Future<GoRouter> pumpSummary(
      WidgetTester tester,
      _B16Api api,
      _ProbeRuntime runtime,
      _FakeSummaryNotifier summary,
    ) async {
      final router = GoRouter(
        initialLocation: '/summary/sess-1',
        routes: [
          GoRoute(
            path: '/summary/:sessionId',
            builder: (_, s) => LearningSummaryScreen(
              sessionId: s.pathParameters['sessionId']!,
            ),
          ),
          GoRoute(
            path: '/runtime/:sessionId',
            builder: (_, _) => const Scaffold(body: Center(child: Text('Runtime'))),
          ),
          GoRoute(
            path: '/home',
            builder: (_, _) => const Scaffold(body: Center(child: Text('Home'))),
          ),
          GoRoute(
            path: '/feedback/:sessionId',
            builder: (_, _) => const Scaffold(body: Center(child: Text('Feedback'))),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            summaryProvider.overrideWith((ref) => summary),
            runtimeProvider.overrideWith((ref) => runtime),
            courseRepositoryProvider.overrideWithValue(_FakeCourseRepository()),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      return router;
    }

    testWidgets('REINFORCE: CTA "Praticar novamente" cria UMA session (mesma Activity) e navega; double-tap não duplica', (
      tester,
    ) async {
      final api = _B16Api();
      final runtime = _ProbeRuntime(api);
      final summary = _FakeSummaryNotifier(
        suggestedState: 'REINFORCE',
        retryActivityId: 'act-orig',
      );
      final router = await pumpSummary(tester, api, runtime, summary);

      await tester.scrollUntilVisible(find.text('Praticar novamente'), 200);
      expect(find.text('Praticar novamente'), findsOneWidget);
      // Na REINFORCE o Gold Path (Próxima atividade) NÃO é o CTA primário.
      expect(find.text('Próxima atividade'), findsNothing);

      // double-tap: fire-once guard impede duas sessions.
      await tester.tap(find.text('Praticar novamente'));
      await tester.tap(find.text('Praticar novamente'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(api.activitySessionCreateCalls, 1); // exatamente UMA session
      expect(api.lastActivityCreateId, 'act-orig'); // mesma Activity
      expect(runtime.loadedSessions, ['retry-sess-1']); // nova session carregada
      expect(router.routeInformationProvider.value.uri.path, '/runtime/retry-sess-1');
    });

    testWidgets('CONTINUE: Gold Path preservado — "Próxima atividade" usa for-lesson, NÃO /activity-session', (
      tester,
    ) async {
      final api = _B16Api();
      final runtime = _ProbeRuntime(api);
      final summary = _FakeSummaryNotifier(
        suggestedState: 'CONTINUE',
        retryActivityId: null,
      );
      await pumpSummary(tester, api, runtime, summary);

      await tester.scrollUntilVisible(find.text('Próxima atividade'), 200);
      expect(find.text('Próxima atividade'), findsOneWidget);
      expect(find.text('Praticar novamente'), findsNothing);

      await tester.tap(find.text('Próxima atividade'));
      await tester.pumpAndSettle();

      // CONTINUE usa for-lesson (Gold Path) e NUNCA /activity-session (reforço).
      expect(api.activitySessionCreateCalls, 0);
      expect(api.forLessonCalls, 1);
      expect(runtime.loadedSessions, ['sess-from-lesson']);
    });

    testWidgets('ADVANCE: Gold Path preservado — "Próxima atividade" usa for-lesson, NÃO /activity-session', (
      tester,
    ) async {
      final api = _B16Api();
      final runtime = _ProbeRuntime(api);
      final summary = _FakeSummaryNotifier(
        suggestedState: 'ADVANCE',
        retryActivityId: null,
      );
      await pumpSummary(tester, api, runtime, summary);

      await tester.scrollUntilVisible(find.text('Próxima atividade'), 200);
      expect(find.text('Próxima atividade'), findsOneWidget);
      // ADVANCE não possui CTA/UI específico no V1 (A3 fechado) e NÃO reforça.
      expect(find.text('Praticar novamente'), findsNothing);

      await tester.tap(find.text('Próxima atividade'));
      await tester.pumpAndSettle();

      // ADVANCE usa for-lesson (Gold Path) e NUNCA /activity-session (reforço).
      expect(api.activitySessionCreateCalls, 0);
      expect(api.forLessonCalls, 1);
      expect(runtime.loadedSessions, ['sess-from-lesson']);
    });
  });

  group('B16-F — Single Source of Truth (Mobile não calcula thresholds)', () {
    test('Summary não contém thresholds adaptativos (70/90) nem nomes internos', () async {
      final files = [
        'lib/features/summary/providers/summary_provider.dart',
        'lib/features/summary/screens/learning_summary_screen.dart',
      ];
      for (final f in files) {
        final src = await File(f).readAsString();
        expect(src, isNot(contains('RECOMMENDATION_THRESHOLD')),
            reason: '$f não deve conhecer os nomes internos do backend');
        expect(src, isNot(contains('< 70')));
        expect(src, isNot(contains('90')));
      }
    });
  });
}
