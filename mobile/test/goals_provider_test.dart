import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/goals/providers/goals_provider.dart';

/// B3-20 — Goals real data binding.
///
/// Valida que o provider:
///  1. parseia o payload real de GET /goals/current e GET /streak e emite
///     estado loaded com valores reais;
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
  int goalsCalls = 0;
  int streakCalls = 0;

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    if (path == '/goals/current') {
      goalsCalls++;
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
          'dailyMinutes': 20,
          'weeklyGoal': 90,
          'weeklyCompleted': 45,
          'monthlyGoal': 360,
          'monthlyCompleted': 120,
        } as T,
      );
    }
    if (path == '/streak') {
      streakCalls++;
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
          'current': 7,
          'longest': 12,
          'lastActivity': '2026-08-14T10:00:00.000Z',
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

  test('GET /goals/current + /streak -> parsing real -> loaded com valores reais', () async {
    final api = _FakeApiClient();
    final container = makeContainer(api);

    await container.read(goalsProvider.notifier).load();
    final state = container.read(goalsProvider);

    expect(state.status, GoalsStatus.loaded);
    expect(state.data, isNotNull);
    expect(state.data!.dailyMinutes, 20);
    expect(state.data!.weeklyGoal, 90);
    expect(state.data!.weeklyCompleted, 45);
    expect(state.data!.monthlyGoal, 360);
    expect(state.data!.monthlyCompleted, 120);
    expect(state.data!.currentStreak, 7);
    expect(state.data!.longestStreak, 12);
    expect(state.data!.lastActivity, '2026-08-14T10:00:00.000Z');
    expect(api.goalsCalls, 1);
    expect(api.streakCalls, 1);
  });

  test('GET /goals/current falha -> estado de erro sem dados fabricados', () async {
    final api = _FakeApiClient(fail: true);
    final container = makeContainer(api);

    await container.read(goalsProvider.notifier).load();
    final state = container.read(goalsProvider);

    expect(state.status, GoalsStatus.error);
    expect(state.error, isNotNull);
    // Sem fallback fake: data nula, streak neutro (default construtivo).
    expect(state.data, isNull);
  });
}