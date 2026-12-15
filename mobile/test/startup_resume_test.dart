import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/local_storage_service.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/startup/startup_provider.dart';
import 'package:mobile/features/startup/startup_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TokenStorage extends TokenStorage {
  _TokenStorage({this.hasTokensValue = true});

  final bool hasTokensValue;

  @override
  Future<void> clearTokens() async {}
  @override
  Future<String?> getAccessToken() async => 'access';
  @override
  Future<String?> getRefreshToken() async => 'refresh';
  @override
  Future<bool> hasTokens() async => hasTokensValue;
  @override
  Future<void> saveAccessToken(String token) async {}
  @override
  Future<void> saveRefreshToken(String token) async {}
}

class _Api extends ApiClient {
  _Api({this.resumeActive = false, this.resumeThrows = false})
    : super(_TokenStorage());

  final bool resumeActive;
  final bool resumeThrows;
  final List<String> calls = [];

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    calls.add(path);
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data:
          <String, dynamic>{
                'accessToken': 'new-access',
                'refreshToken': 'new-refresh',
              }
              as T,
    );
  }

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    calls.add(path);

    if (path == '/profile/onboarding') {
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: <String, dynamic>{'onboardingCompleted': true} as T,
      );
    }

    if (path == '/activity-session/resume') {
      if (resumeThrows) {
        throw DioException(
          requestOptions: RequestOptions(path: path),
          type: DioExceptionType.connectionError,
        );
      }
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data:
            (resumeActive
                    ? <String, dynamic>{
                        'hasActiveSession': true,
                        'activitySessionId': 'exec-1',
                        'activityId': 'act-1',
                        'currentTopic': 3,
                        'runtimeStatus': 'ACTIVE',
                      }
                    : <String, dynamic>{'hasActiveSession': false})
                as T,
      );
    }

    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{'onboardingCompleted': true} as T,
    );
  }
}

Future<StartupNotifier> _runStartup(_Api api) async {
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  final notifier = StartupNotifier(
    api,
    _TokenStorage(),
    LocalStorageService(preferences),
  );
  await notifier.start();
  return notifier;
}

void main() {
  test(
    'session ativa: startup descobre execução e seta resumeSessionId',
    () async {
      final api = _Api(resumeActive: true);
      final notifier = await _runStartup(api);

      expect(api.calls, contains('/activity-session/resume'));
      expect(notifier.state.status, StartupStatus.completed);
      expect(notifier.state.hasSession, isTrue);
      expect(notifier.state.resumeSessionId, 'exec-1');
    },
  );

  test(
    'sem sessão ativa: mantém fluxo padrão (resumeSessionId nulo)',
    () async {
      final api = _Api(resumeActive: false);
      final notifier = await _runStartup(api);

      expect(api.calls, contains('/activity-session/resume'));
      expect(notifier.state.status, StartupStatus.completed);
      expect(notifier.state.resumeSessionId, isNull);
    },
  );

  test(
    'erro de rede no resume: NÃO quebra o startup, segue fluxo padrão',
    () async {
      final api = _Api(resumeThrows: true);
      final notifier = await _runStartup(api);

      expect(api.calls, contains('/activity-session/resume'));
      expect(notifier.state.status, StartupStatus.completed);
      expect(notifier.state.hasSession, isTrue);
      expect(notifier.state.resumeSessionId, isNull);
    },
  );

  test(
    'sem tokens: fluxo de login (sem chamada a /activity-session/resume)',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final notifier = StartupNotifier(
        _Api(resumeActive: true),
        _TokenStorage(hasTokensValue: false),
        LocalStorageService(preferences),
      );
      await notifier.start();

      expect(notifier.state.status, StartupStatus.completed);
      expect(notifier.state.hasSession, isFalse);
    },
  );
}
