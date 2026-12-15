import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/achievements/providers/achievements_provider.dart';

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
  int calls = 0;

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    expect(path, '/achievements');
    calls++;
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
      data:
          [
                {
                  'id': 'first_activity',
                  'code': 'first_activity',
                  'title': 'Primeira Atividade',
                  'description': 'Complete sua primeira atividade',
                  'icon': 'star',
                  'unlocked': true,
                  'unlockedAt': '2026-08-14T10:00:00.000Z',
                  'progress': 100,
                },
                {
                  'id': 'streak_3',
                  'title': '3 Dias Seguidos',
                  'description': 'Mantenha uma sequência de 3 dias',
                  'icon': 'whatshot',
                  'isUnlocked': false,
                  'progress': 40,
                },
              ]
              as T,
    );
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

  test(
    'GET /achievements -> parsing real -> loaded com badges reais',
    () async {
      final api = _FakeApiClient();
      final container = makeContainer(api);

      await container.read(achievementsProvider.notifier).load();
      final state = container.read(achievementsProvider);

      expect(state.status, AchievementsStatus.loaded);
      expect(state.error, isNull);
      expect(state.data, hasLength(2));
      expect(state.data.first.id, 'first_activity');
      expect(state.data.first.code, 'first_activity');
      expect(state.data.first.title, 'Primeira Atividade');
      expect(state.data.first.isUnlocked, isTrue);
      expect(
        state.data.first.unlockedAt,
        DateTime.parse('2026-08-14T10:00:00.000Z'),
      );
      expect(state.data.first.progress, 100);
      expect(state.data.last.isUnlocked, isFalse);
      expect(state.data.last.progress, 40);
      expect(api.calls, 1);
    },
  );

  test('GET /achievements falha -> erro sem fallback fake', () async {
    final api = _FakeApiClient(fail: true);
    final container = makeContainer(api);

    await container.read(achievementsProvider.notifier).load();
    final state = container.read(achievementsProvider);

    expect(state.status, AchievementsStatus.error);
    expect(state.error, isNotNull);
    expect(state.data, isEmpty);
    expect(api.calls, 1);
  });
}
