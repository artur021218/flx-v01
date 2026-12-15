/// Backend contract + journey prep — while the backend for-lesson is being built.
///
/// ## Objetivo 4 — contrato do endpoint
/// Documents the exact `POST /activity-session/for-lesson` contract:
///   request  { "lessonId": "lesson-1" }
///   response { sessionId, activityId, lessonId, activityTitle }
/// and asserts the Mobile consumes the backend sessionId (no client Activity pick).
///
/// ## Objetivo 5 — jornada futura
/// Lesson 1 with Activities 1→2→3, then next lesson without content: the Mobile
/// keeps calling the same for-lesson contract; the backend decides each next
/// Activity. Final call → CONTENT_PENDING (no session). Never picks an Activity.
///
/// The runtime/assessment/summary UI hand-offs are backend-driven and NOT
/// exercised here (would require production changes) — this suite only proves
/// the progression gateway is contract-correct.
///
/// Run: flutter test test/for_lesson_contract_and_journey_test.dart
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';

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

/// Simulates the backend authority over the lesson journey. Each success entry
/// is a full for-lesson payload; a `null` entry stands for LESSON_CONTENT_PENDING.
class _JourneyApi extends ApiClient {
  _JourneyApi({required this.responses}) : super(_TokenStorage());

  /// Per-call payloads for `/activity-session/for-lesson`; `null` → 409.
  final List<Map<String, dynamic>?> responses;

  int _index = 0;

  final List<Map<String, dynamic>> forLessonBodies = [];
  final List<String> gets = [];
  final List<String> posts = [];

  bool get activitiesCalled =>
      gets.contains('/activities') || posts.contains('/activities');

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    posts.add(path);
    if (path != '/activity-session/for-lesson') {
      throw UnsupportedError('Unexpected POST: $path');
    }

    final body = (data is Map)
        ? Map<String, dynamic>.from(data)
        : <String, dynamic>{};
    forLessonBodies.add(body);

    final payload = responses[_index];
    if (_index < responses.length - 1) _index++;

    if (payload == null) {
      throw DioException(
        requestOptions: RequestOptions(path: path),
        response: Response<dynamic>(
          requestOptions: RequestOptions(path: path),
          statusCode: 409,
          data: <String, dynamic>{
            'code': 'LESSON_CONTENT_PENDING',
            'lessonId': body['lessonId'],
          },
        ),
        type: DioExceptionType.badResponse,
      );
    }

    return Response<T>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: payload as T,
    );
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

/// Lightweight RuntimeNotifier that records the backend sessionIds forwarded to
/// loadSession; sidesteps the production runtime without changing production.
class _JourneyProbe extends RuntimeNotifier {
  _JourneyProbe(this.api) : super(api);

  final _JourneyApi api;
  final List<String> loadedSessions = [];

  @override
  Future<void> loadSession(String sessionId) async {
    loadedSessions.add(sessionId);
    state = state.copyWith(
      status: RuntimeStatus.loadingTopic,
      sessionId: sessionId,
    );
  }

  // Not used in these tests; silence no-op request paths.
  @override
  Future<void> startRecording() async {}
  @override
  Future<void> stopRecording() async {}
  @override
  Future<void> nextTopic() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Objetivo 4 — contrato for-lesson (preparação backend)', () {
    test('request = {lessonId}, response sessionId is the authority', () async {
      final api = _JourneyApi(responses: [
        {
          'sessionId': 'session-1',
          'activityId': 'activity-1',
          'lessonId': 'lesson-1',
          'activityTitle': 'Activity 1',
        },
      ]);
      final probe = _JourneyProbe(api);

      final result = await probe.startFromLesson('lesson-1');

      expect(result, StartLessonResult.started);
      // Exact request body.
      expect(api.forLessonBodies, [
        {'lessonId': 'lesson-1'},
      ]);
      // The response sessionId is the only thing used to load the runtime.
      expect(api.posts, ['/activity-session/for-lesson']);
      expect(api.activitiesCalled, isFalse);
      expect(probe.loadedSessions, ['session-1']);
      expect(probe.state.sessionId, 'session-1');
    });
  });

  group('Objetivo 5 — jornada futura (backend como autoridade)', () {
    test(
      'Lesson 1 Activities 1→2→3; next lesson → CONTENT_PENDING; '
      'Mobile never picks an Activity', () async {
      final api = _JourneyApi(responses: [
        {
          'sessionId': 'session-1',
          'activityId': 'activity-1',
          'lessonId': 'lesson-1',
          'activityTitle': 'A1',
        },
        {
          'sessionId': 'session-2',
          'activityId': 'activity-2',
          'lessonId': 'lesson-1',
          'activityTitle': 'A2',
        },
        {
          'sessionId': 'session-3',
          'activityId': 'activity-3',
          'lessonId': 'lesson-1',
          'activityTitle': 'A3',
        },
        null, // next lesson has no content → CONTENT_PENDING
      ]);
      final probe = _JourneyProbe(api);

      for (final s in ['session-1', 'session-2', 'session-3']) {
        final r = await probe.startFromLesson('lesson-1');
        expect(r, StartLessonResult.started, reason: 'should start $s');
        expect(probe.loadedSessions, contains(s));
      }

      // Every start forwards the lesson; never scans /activities.
      expect(api.forLessonBodies.length, 3);
      expect(
        api.forLessonBodies,
        everyElement(equals(const {'lessonId': 'lesson-1'})),
      );
      expect(api.activitiesCalled, isFalse);

      // Final step: content pending — real blocked state, no session.
      final finalResult = await probe.startFromLesson('lesson-1');
      expect(finalResult, StartLessonResult.contentPending);
      expect(probe.loadedSessions.length, 3);
      expect(api.forLessonBodies.length, 4);
      expect(
        api.forLessonBodies,
        everyElement(equals(const {'lessonId': 'lesson-1'})),
      );
    });
  });
}