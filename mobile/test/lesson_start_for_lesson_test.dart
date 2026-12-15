/// Pedagogical startup contract — `POST /activity-session/for-lesson`.
///
/// Validates that the Mobile resolves Lesson→Activity through the backend
/// endpoint and NEVER falls back to `GET /activities` + `activities.first`.
///
/// Run: flutter test test/lesson_start_for_lesson_test.dart
library;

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

// ── ApiClient fake ──────────────────────────────────────────────────────────

class _ForLessonApi extends ApiClient {
  _ForLessonApi() : super(_TokenStorage());

  final List<String> posts = [];
  final List<String> gets = [];

  /// When set, `POST /activity-session/for-lesson` responds HTTP 409 with this
  /// body `code` instead of a successful session.
  String? conflictCode;

  /// When true, the 200 success response omits `sessionId` (malformed backend).
  bool emptySessionId = false;

  String? lastForLessonLessonId;

  bool get forLessonCalled =>
      posts.contains('/activity-session/for-lesson');
  bool get activitiesCalled =>
      posts.contains('/activities') || gets.contains('/activities');

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    posts.add(path);

    if (path == '/activity-session/for-lesson') {
      lastForLessonLessonId = (data is Map) ? data['lessonId'] as String? : null;
      final code = conflictCode;
      if (code != null) {
        throw DioException(
          requestOptions: RequestOptions(path: path),
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: path),
            statusCode: 409,
            data: <String, dynamic>{'code': code, 'lessonId': lastForLessonLessonId},
          ),
          type: DioExceptionType.badResponse,
        );
      }
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        statusCode: 200,
        data: <String, dynamic>{
          'sessionId': emptySessionId ? null : 'sess-from-lesson',
          'activityId': 'act-from-lesson',
          'lessonId': lastForLessonLessonId,
          'activityTitle': 'Activity from lesson',
        } as T,
      );
    }

    throw UnsupportedError('Unexpected POST: $path');
  }

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    gets.add(path);
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: <String, dynamic>{'ok': true} as T,
    );
  }
}

// ── RuntimeNotifier probe ───────────────────────────────────────────────────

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

// ── Summary/helpers ─────────────────────────────────────────────────────────

class _FakeCourseRepository extends CourseRepository {
  _FakeCourseRepository({required this.lesson}) : super(_ForLessonApi());
  final CurrentLesson lesson;
  @override
  Future<CurrentLesson> getCurrentLesson() async => lesson;
}

/// ApiClient whose POST always throws a connection-type error (network case).
class _FailingPostApi extends ApiClient {
  _FailingPostApi() : super(_TokenStorage());
  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) {
    throw DioException(
      requestOptions: RequestOptions(path: path),
      type: DioExceptionType.connectionError,
    );
  }
}

class _FakeSummaryNotifier extends SummaryNotifier {
  _FakeSummaryNotifier() : super(_ForLessonApi(), RuntimeRepository(_ForLessonApi()));
  @override
  Future<void> load(String sessionId) async {
    state = const SummaryState(status: SummaryStatus.loaded, xp: 40);
  }
}

const _lesson = CurrentLesson(
  lessonId: 'lesson-xyz',
  title: 'Greetings',
  unitNumber: 1,
  lessonNumber: 2,
  courseCode: 'en-a1',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('startFromLesson → POST /activity-session/for-lesson', () {
    test('uses the for-lesson endpoint and never GET /activities', () async {
      final api = _ForLessonApi();
      final notifier = _ProbeRuntime(api);

      final result = await notifier.startFromLesson('lesson-xyz');

      expect(result, StartLessonResult.started);
      expect(api.forLessonCalled, isTrue);
      expect(api.lastForLessonLessonId, 'lesson-xyz');
      // The Mobile must NOT scan GET /activities to resolve Lesson→Activity.
      expect(api.activitiesCalled, isFalse);
      // The backend sessionId is used, never a local firstWhere fallback.
      expect(notifier.loadedSessions, ['sess-from-lesson']);
      expect(notifier.state.sessionId, 'sess-from-lesson');
      expect(notifier.state.status, isNot(RuntimeStatus.error));
    });

    test('sends lessonId (not activityId) in the request body', () async {
      final api = _ForLessonApi();
      final notifier = _ProbeRuntime(api);
      await notifier.startFromLesson('lesson-abc');
      expect(api.lastForLessonLessonId, 'lesson-abc');
    });

    test('LESSON_CONTENT_PENDING → no session started, no fallback Activity', () async {
      final api = _ForLessonApi()..conflictCode = 'LESSON_CONTENT_PENDING';
      final notifier = _ProbeRuntime(api);

      final result = await notifier.startFromLesson('lesson-xyz');

      expect(result, StartLessonResult.contentPending);
      expect(notifier.state.sessionId, isNull);
      expect(notifier.loadedSessions, isEmpty);
      // No GET /activities fallback.
      expect(api.activitiesCalled, isFalse);
    });

    test('COURSE_COMPLETED → no session started', () async {
      final api = _ForLessonApi()..conflictCode = 'COURSE_COMPLETED';
      final notifier = _ProbeRuntime(api);

      final result = await notifier.startFromLesson('lesson-xyz');

      expect(result, StartLessonResult.courseCompleted);
      expect(notifier.state.sessionId, isNull);
      expect(notifier.loadedSessions, isEmpty);
      expect(api.activitiesCalled, isFalse);
    });

    test('generic network error → StartLessonResult.error', () async {
      final failing = _FailingPostApi();
      final failingNotifier = _ProbeRuntime(failing);

      final result = await failingNotifier.startFromLesson('lesson-xyz');

      expect(result, StartLessonResult.error);
      expect(failingNotifier.state.sessionId, isNull);
      expect(failingNotifier.state.status, RuntimeStatus.error);
    });

    test('200 without sessionId → controlled error, no session started', () async {
      final api = _ForLessonApi()..emptySessionId = true;
      final notifier = _ProbeRuntime(api);

      final result = await notifier.startFromLesson('lesson-xyz');

      expect(result, StartLessonResult.error);
      expect(notifier.state.sessionId, isNull);
      expect(notifier.loadedSessions, isEmpty);
      expect(notifier.state.status, RuntimeStatus.error);
      // Lesson→Activity resolution still goes through for-lesson only.
      expect(api.activitiesCalled, isFalse);
    });
  });

  group('Summary → Próxima atividade', () {
    Future<GoRouter> pumpSummary(WidgetTester tester, _ProbeRuntime runtime) async {
      final summaryNotifier = _FakeSummaryNotifier();
      final router = GoRouter(
        initialLocation: '/summary/sess-1',
        routes: [
          GoRoute(
            path: '/summary/:sessionId',
            builder: (_, state) => LearningSummaryScreen(
              sessionId: state.pathParameters['sessionId']!,
            ),
          ),
          GoRoute(
            path: '/runtime/:sessionId',
            builder: (_, _) =>
                const Scaffold(body: Center(child: Text('Runtime'))),
          ),
          GoRoute(
            path: '/home',
            builder: (_, _) => const Scaffold(body: Center(child: Text('Home'))),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            summaryProvider.overrideWith((ref) => summaryNotifier),
            runtimeProvider.overrideWith((ref) => runtime),
            courseRepositoryProvider.overrideWithValue(
              _FakeCourseRepository(lesson: _lesson),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      return router;
    }

    testWidgets('COURSE_COMPLETED shows completion and never starts a session', (
      tester,
    ) async {
      final api = _ForLessonApi()..conflictCode = 'COURSE_COMPLETED';
      final runtimeNotifier = _ProbeRuntime(api);
      final router = await pumpSummary(tester, runtimeNotifier);

      // B11-B adicionou "Tempo de exercício"/"Tempo de fala" ao Summary; o botão
      // pode ficar fora da viewport padrão (600px). Rola até ele antes de tocar.
      await tester.scrollUntilVisible(find.text('Próxima atividade'), 200);
      await tester.tap(find.text('Próxima atividade'));
      await tester.pumpAndSettle();

      // Completion message is shown, the summary stays put (no new runtime).
      expect(find.text('Próxima atividade'), findsNothing);
      expect(find.textContaining('Curso concluído'), findsOneWidget);
      // CONCLUSÃO → experiência de conquista reutilizada (UX-020-180).
      await tester.scrollUntilVisible(find.text('Ver minha conquista'), 200);
      await tester.tap(find.text('Ver minha conquista'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/journey-achieved');
      expect(runtimeNotifier.loadedSessions, isEmpty);
    });

    testWidgets('LESSON_CONTENT_PENDING shows "não disponível" and no session', (
      tester,
    ) async {
      final api = _ForLessonApi()..conflictCode = 'LESSON_CONTENT_PENDING';
      final runtimeNotifier = _ProbeRuntime(api);
      final router = await pumpSummary(tester, runtimeNotifier);

      // B11-B adicionou "Tempo de exercício"/"Tempo de fala" ao Summary; o botão
      // pode ficar fora da viewport padrão (600px). Rola até ele antes de tocar.
      await tester.scrollUntilVisible(find.text('Próxima atividade'), 200);
      await tester.tap(find.text('Próxima atividade'));
      await tester.pumpAndSettle();

      expect(find.textContaining('ainda não está disponível'), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, '/summary/sess-1');
      expect(runtimeNotifier.loadedSessions, isEmpty);
    });
  });
}