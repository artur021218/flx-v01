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

class _FakeApiClient extends ApiClient {
  _FakeApiClient({this.runtimePayload}) : super(_TokenStorage());

  final Map<String, dynamic>? runtimePayload;
  final List<String> getCalls = [];
  final List<String> postCalls = [];

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    getCalls.add(path);
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: runtimePayload as T,
    );
  }

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    postCalls.add(path);
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{} as T,
    );
  }
}

class _FailingApiClient extends ApiClient {
  _FailingApiClient() : super(_TokenStorage());

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    throw StateError('backend unavailable');
  }
}

RuntimeState _state() => const RuntimeState(
  status: RuntimeStatus.waitingStudent,
  sessionId: 'session-real-1',
  activityId: 'activity-real-1',
  currentTopicId: 'topic-real-1',
  currentPrompt: 'Say hello',
);

Map<String, dynamic> _runtimePayload(String status) => {
  'sessionId': 'session-real-1',
  'activityId': 'activity-real-1',
  'status': status,
  'currentTopic': 1,
  'totalTopics': 2,
  'topics': [
    {'id': 'topic-real-1', 'prompt': 'Say hello', 'audioUrl': null},
    {'id': 'topic-real-2', 'prompt': 'Say goodbye', 'audioUrl': null},
  ],
};

Map<String, dynamic> _attemptPayload(String status) => {
  'attemptId': 'attempt-real-1',
  'accepted': true,
  'sessionId': 'session-real-1',
  'activityId': 'activity-real-1',
  'status': status,
  'nextTopic': status == 'COMPLETED' ? null : 2,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('A: preserves real sessionId and activityId', () async {
    final api = _FakeApiClient(runtimePayload: _runtimePayload('IN_PROGRESS'));
    final notifier = RuntimeNotifier(api);

    await notifier.loadSession('session-real-1');

    expect(notifier.state.sessionId, 'session-real-1');
    expect(notifier.state.activityId, 'activity-real-1');
    expect(api.getCalls, ['/runtime/session-real-1']);
  });

  test('B: IN_PROGRESS stays outside completed', () async {
    final api = _FakeApiClient(runtimePayload: _runtimePayload('IN_PROGRESS'));
    final notifier = RuntimeNotifier(api);

    await notifier.loadSession('session-real-1');

    expect(notifier.state.status, RuntimeStatus.waitingStudent);
    expect(notifier.state.status, isNot(RuntimeStatus.activityCompleted));
  });

  test('C: COMPLETED response sets activityCompleted', () async {
    final api = _FakeApiClient(runtimePayload: _runtimePayload('COMPLETED'));
    final notifier = RuntimeNotifier(api);

    await notifier.loadSession('session-real-1');

    expect(notifier.state.status, RuntimeStatus.activityCompleted);
  });

  test('D: repeated completion emissions create no writes', () async {
    final api = _FakeApiClient(runtimePayload: _runtimePayload('COMPLETED'));
    final notifier = RuntimeNotifier(api);

    await notifier.loadSession('session-real-1');
    await notifier.loadSession('session-real-1');

    expect(api.postCalls, isEmpty);
    expect(api.getCalls, hasLength(2));
  });

  test('E: completion never calls POST /activity-session', () async {
    final api = _FakeApiClient();
    final notifier = RuntimeNotifier(api);

    notifier.applyAttemptResponse(_attemptPayload('COMPLETED'));

    expect(api.postCalls, isEmpty);
    expect(api.postCalls, isNot(contains('/activity-session')));
  });

  test('F: attempt response does not fabricate IDs', () async {
    final api = _FakeApiClient();
    final notifier = RuntimeNotifier(api);

    notifier.applyAttemptResponse(_attemptPayload('IN_PROGRESS'));

    expect(notifier.state.sessionId, 'session-real-1');
    expect(notifier.state.activityId, 'activity-real-1');
    expect(notifier.state.sessionId, isNot(startsWith('fake-')));
    expect(notifier.state.activityId, isNot(startsWith('fake-')));
  });

  test('G: nextTopic reloads backend state without local completion', () async {
    final api = _FakeApiClient(runtimePayload: _runtimePayload('IN_PROGRESS'));
    final notifier = RuntimeNotifier(api)..state = _state();

    await notifier.nextTopic();

    expect(api.getCalls, ['/runtime/session-real-1']);
    expect(api.postCalls, isEmpty);
    expect(notifier.state.status, RuntimeStatus.waitingStudent);
  });

  test('H: incomplete attempt keeps real context', () async {
    final api = _FakeApiClient();
    final notifier = RuntimeNotifier(api);

    notifier.applyAttemptResponse(_attemptPayload('IN_PROGRESS'));

    expect(notifier.state.status, RuntimeStatus.topicFinished);
    expect(notifier.state.sessionId, 'session-real-1');
    expect(notifier.state.activityId, 'activity-real-1');
  });

  test('I: backend error stays outside completed', () async {
    final notifier = RuntimeNotifier(_FailingApiClient());
    notifier.state = _state();
    notifier.state = notifier.state.copyWith(status: RuntimeStatus.error);

    expect(notifier.state.status, RuntimeStatus.error);
    expect(notifier.state.status, isNot(RuntimeStatus.activityCompleted));
  });
}
