import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/progress/providers/progress_provider.dart';

/// B3-10 — Progress real data binding.
///
/// Valida que o provider:
///  1. parseia o payload real de GET /progress e emite estado com valores reais;
///  2. expõe estado de erro (SEM fallback com dados fabricados) quando a API falha.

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
  _FakeApiClient({this.fail = false}) : super(_TokenStorage());
  final bool fail;
  int progressCalls = 0;

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    if (path == '/progress') {
      progressCalls++;
      if (fail) {
        throw DioException(
          requestOptions: RequestOptions(path: path),
          response: Response(
            requestOptions: RequestOptions(path: path),
            statusCode: 500,
          ),
        );
      }
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: <String, dynamic>{
          'xp': 320,
          'level': 'A2',
          'streak': 5,
          'dailyGoal': 20,
          'todayMinutes': 15,
          'studyMinutes': 42,
          'weeklyGoal': 90,
          'weeklyCompleted': 40,
          'speechSecondsToday': 258,
          'exerciseSecondsToday': 690,
          'sessionActiveSecondsToday': 690,
          'competencies': [
            {'id': 'Vocabulary', 'score': 78},
            {'id': 'Pronunciation', 'score': 66},
          ],
          'lastActivities': [
            {
              'id': 'sess-1',
              'title': 'Greetings Speaking Practice',
              'score': 85,
              'date': '2026-08-14T10:00:00.000Z',
            },
          ],
        } as T,
      );
    }
    throw UnimplementedError('Unexpected GET $path');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ProviderContainer makeContainer(ApiClient api) {
    final container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(api),
        tokenStorageProvider.overrideWithValue(_TokenStorage()),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('GET /progress -> parsing real -> estado loaded com valores reais', () async {
    final api = _FakeApiClient();
    final container = makeContainer(api);

    await container.read(progressProvider.notifier).load();
    final state = container.read(progressProvider);

    expect(state.status, ProgressStatus.loaded);
    expect(state.data, isNotNull);
    expect(state.xp, 320);
    expect(state.level, 'A2');
    expect(state.streak, 5);
    expect(state.dailyGoal, 20);
    expect(state.todayMinutes, 15);
    expect(state.weeklyGoal, 90);
    expect(state.weeklyCompleted, 40);
    expect(state.speechSecondsToday, 258);
    expect(state.exerciseSecondsToday, 690);
    expect(state.sessionActiveSecondsToday, 690);
    expect(state.competencies.length, 2);
    expect(state.competencies.first['id'], 'Vocabulary');
    expect(state.lastActivities.length, 1);
    expect(api.progressCalls, 1);
  });

  test('GET /progress falha -> estado de erro sem dados fabricados', () async {
    final api = _FakeApiClient(fail: true);
    final container = makeContainer(api);

    await container.read(progressProvider.notifier).load();
    final state = container.read(progressProvider);

    expect(state.status, ProgressStatus.error);
    expect(state.error, isNotNull);
    // Nenhum fallback fake: sem dados inventados de progresso.
    expect(state.data, isNull);
    expect(state.xp, 0);
    expect(state.streak, 0);
    expect(state.level, 'A1');
  });
}