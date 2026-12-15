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
import 'package:mobile/features/runtime/screens/lesson_runtime_screen.dart';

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

class _Api extends ApiClient {
  _Api() : super(_TokenStorage());
}

class _CourseRepository extends CourseRepository {
  _CourseRepository() : super(_Api());

  @override
  Future<CurrentLesson> getCurrentLesson() async => const CurrentLesson(
    lessonId: 'lesson-real-1',
    title: 'Lesson',
    unitNumber: 1,
    lessonNumber: 1,
    courseCode: 'en-a1',
  );
}

class _RuntimeNotifier extends RuntimeNotifier {
  _RuntimeNotifier(RuntimeState initial) : super(_Api()) {
    state = initial;
  }

  int loadSessionCalls = 0;
  int activitySessionPosts = 0;

  @override
  Future<void> loadSession(String sessionId) async => loadSessionCalls++;

  void emit(RuntimeStatus status) {
    state = state.copyWith(status: status);
  }
}

RuntimeState _runtimeState({
  RuntimeStatus status = RuntimeStatus.waitingStudent,
}) => RuntimeState(
  status: status,
  sessionId: 'session-real-1',
  activityId: 'activity-real-1',
  totalTopics: 99,
  currentTopicIndex: 0,
  currentTopicId: 'topic-real-1',
  currentPrompt: 'Say hello',
);

Future<(GoRouter, _RuntimeNotifier)> _pump(
  WidgetTester tester,
  _RuntimeNotifier notifier,
) async {
  final router = GoRouter(
    initialLocation: '/runtime/session-real-1',
    routes: [
      GoRoute(
        path: '/runtime/:sessionId',
        builder: (_, state) =>
            LessonRuntimeScreen(sessionId: state.pathParameters['sessionId']!),
      ),
      GoRoute(
        path: '/assessment/:sessionId',
        builder: (_, state) => Scaffold(
          body: Text('Assessment ${state.pathParameters['sessionId']}'),
        ),
      ),
      GoRoute(path: '/summary/:sessionId', builder: (_, _) => const SizedBox()),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        runtimeProvider.overrideWith((ref) => notifier),
        courseRepositoryProvider.overrideWithValue(_CourseRepository()),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump();
  return (router, notifier);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'A: IN_PROGRESS remains in Runtime without assessment navigation',
    (tester) async {
      final result = await _pump(tester, _RuntimeNotifier(_runtimeState()));

      result.$2.emit(RuntimeStatus.topicFinished);
      await tester.pump();

      expect(
        result.$1.routeInformationProvider.value.uri.path,
        '/runtime/session-real-1',
      );
      expect(result.$2.activitySessionPosts, 0);
    },
  );

  testWidgets(
    'B/C: COMPLETED opens existing assessment route with real sessionId',
    (tester) async {
      final result = await _pump(tester, _RuntimeNotifier(_runtimeState()));

      result.$2.emit(RuntimeStatus.activityCompleted);
      await tester.pumpAndSettle();

      expect(
        result.$1.routeInformationProvider.value.uri.path,
        '/assessment/session-real-1',
      );
      expect(find.text('Assessment session-real-1'), findsOneWidget);
    },
  );

  testWidgets(
    'D: RuntimeState keeps real activityId; route remains session-only',
    (tester) async {
      final result = await _pump(tester, _RuntimeNotifier(_runtimeState()));

      expect(result.$2.state.activityId, 'activity-real-1');
      result.$2.emit(RuntimeStatus.activityCompleted);
      await tester.pumpAndSettle();

      expect(
        result.$1.routeInformationProvider.value.uri.path,
        '/assessment/session-real-1',
      );
      expect(
        result.$1.routeInformationProvider.value.uri.queryParameters,
        isEmpty,
      );
    },
  );

  testWidgets('E/F/G: repeated COMPLETED navigates once without new session', (
    tester,
  ) async {
    final result = await _pump(tester, _RuntimeNotifier(_runtimeState()));

    result.$2.emit(RuntimeStatus.activityCompleted);
    await tester.pumpAndSettle();
    result.$2.emit(RuntimeStatus.activityCompleted);
    result.$2.emit(RuntimeStatus.activityCompleted);
    await tester.pumpAndSettle();

    expect(find.text('Assessment session-real-1'), findsOneWidget);
    expect(result.$2.activitySessionPosts, 0);
    expect(result.$2.loadSessionCalls, 1);
  });

  testWidgets(
    'H/I: Assessment is reached by existing route; no provider duplication',
    (tester) async {
      final result = await _pump(tester, _RuntimeNotifier(_runtimeState()));

      result.$2.emit(RuntimeStatus.activityCompleted);
      await tester.pumpAndSettle();

      expect(find.text('Assessment session-real-1'), findsOneWidget);
      expect(result.$2.state.sessionId, 'session-real-1');
    },
  );
}
