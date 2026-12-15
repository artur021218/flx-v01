import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/local_storage_service.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/startup/startup_provider.dart';
import 'package:mobile/features/startup/startup_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TokenStorage extends TokenStorage {
  @override
  Future<void> clearTokens() async {}
  @override
  Future<String?> getAccessToken() async => 'access';
  @override
  Future<String?> getRefreshToken() async => 'refresh';
  @override
  Future<bool> hasTokens() async => true;
  @override
  Future<void> saveAccessToken(String token) async {}
  @override
  Future<void> saveRefreshToken(String token) async {}
}

class _Api extends ApiClient {
  _Api(this.completed) : super(_TokenStorage());

  final bool completed;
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
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{'onboardingCompleted': completed} as T,
    );
  }
}

void main() {
  test('remote incomplete status overrides completed local cache', () async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    final preferences = await SharedPreferences.getInstance();
    final api = _Api(false);
    final notifier = StartupNotifier(
      api,
      _TokenStorage(),
      LocalStorageService(preferences),
    );

    await notifier.start();

    expect(api.calls, contains('/profile/onboarding'));
    expect(notifier.state.status, StartupStatus.needsOnboarding);
  });

  test(
    'remote completed status allows startup with empty local cache',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final api = _Api(true);
      final notifier = StartupNotifier(
        api,
        _TokenStorage(),
        LocalStorageService(preferences),
      );

      await notifier.start();

      expect(notifier.state.status, StartupStatus.completed);
      expect(notifier.state.onboardingCompleted, isTrue);
    },
  );
}
