import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/profile/models/profile.dart';
import 'package:mobile/features/profile/providers/profile_provider.dart';
import 'package:mobile/features/profile/repositories/profile_repository.dart';

class _TokenStorage implements TokenStorage {
  @override
  Future<void> clearTokens() async {}

  @override
  Future<String?> getAccessToken() async => null;

  @override
  Future<String?> getRefreshToken() async => null;

  @override
  Future<bool> hasTokens() async => false;

  @override
  Future<void> saveAccessToken(String token) async {}

  @override
  Future<void> saveRefreshToken(String token) async {}

  @override
  Future<String?> readToken() async => getAccessToken();

  @override
  Future<void> deleteToken() async => clearTokens();
}

class _SeededProfileNotifier extends ProfileNotifier {
  _SeededProfileNotifier(super.repository);

  void seed(ProfileModel profile) {
    state = ProfileState(status: ProfileStatus.loaded, data: profile);
  }
}

class _FakeApiClient extends ApiClient {
  _FakeApiClient({this.fail = false}) : super(_TokenStorage());

  final bool fail;
  String? lastGetPath;
  String? lastPutPath;
  Object? lastPutData;

  final Map<String, dynamic> payload = {
    'userId': 'user-1',
    'firstName': 'Ada',
    'lastName': 'Lovelace',
    'language': 'pt-PT',
    'nativeLanguage': 'pt-PT',
    'targetLanguage': 'en-US',
    'timeZone': 'Europe/Lisbon',
    'interests': <String>[],
    'onboardingCompleted': true,
    'createdAt': '2026-08-15T12:29:59.216Z',
    'updatedAt': '2026-08-15T12:30:01.840Z',
  };

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    lastGetPath = path;
    if (fail) throw _failure(path);
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: payload as T,
    );
  }

  @override
  Future<Response<T>> put<T>(String path, {Object? data}) async {
    lastPutPath = path;
    lastPutData = data;
    if (fail) throw _failure(path);
    final responsePayload = <String, dynamic>{...payload};
    if (data is Map<String, dynamic>) responsePayload.addAll(data);
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: responsePayload as T,
    );
  }

  DioException _failure(String path) => DioException(
    requestOptions: RequestOptions(path: path),
    response: Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 503,
    ),
    message: 'profile unavailable',
  );
}

void main() {
  test(
    'GET /profile/me parses real payload and provider becomes loaded',
    () async {
      final api = _FakeApiClient();
      final notifier = ProfileNotifier(ProfileRepository(api));

      await notifier.load();

      expect(api.lastGetPath, '/profile/me');
      expect(notifier.state.status, ProfileStatus.loaded);
      expect(notifier.state.data?.firstName, 'Ada');
      expect(notifier.state.data?.nativeLanguage, 'pt-PT');
      expect(notifier.state.data?.targetLanguage, 'en-US');
      expect(notifier.state.data?.timeZone, 'Europe/Lisbon');
    },
  );

  test(
    'PUT /profile/me sends only authorized update fields and updates provider',
    () async {
      final api = _FakeApiClient();
      final notifier = ProfileNotifier(ProfileRepository(api));

      final saved = await notifier.update(
        const ProfileUpdate(
          firstName: 'Grace',
          lastName: 'Hopper',
          timeZone: 'America/Sao_Paulo',
        ),
      );

      expect(saved, isTrue);
      expect(api.lastPutPath, '/profile/me');
      expect(api.lastPutData, {
        'firstName': 'Grace',
        'lastName': 'Hopper',
        'timeZone': 'America/Sao_Paulo',
      });
      expect(notifier.state.status, ProfileStatus.loaded);
      expect(notifier.state.data?.firstName, 'Grace');
    },
  );

  test('HTTP failure becomes error without fabricated profile data', () async {
    final api = _FakeApiClient(fail: true);
    final notifier = ProfileNotifier(ProfileRepository(api));

    await notifier.load();

    expect(notifier.state.status, ProfileStatus.error);
    expect(notifier.state.error, isNotNull);
    expect(notifier.state.data, isNull);
  });

  test(
    'PUT failure preserves previous profile data and exposes error',
    () async {
      final readApi = _FakeApiClient();
      final notifier = ProfileNotifier(ProfileRepository(readApi));
      await notifier.load();
      final previous = notifier.state.data;

      final failingNotifier = _SeededProfileNotifier(
        ProfileRepository(_FakeApiClient(fail: true)),
      )..seed(previous!);

      final saved = await failingNotifier.update(
        const ProfileUpdate(firstName: 'Grace'),
      );

      expect(saved, isFalse);
      expect(failingNotifier.state.status, ProfileStatus.error);
      expect(failingNotifier.state.data, same(previous));
      expect(failingNotifier.state.error, isNotNull);
    },
  );

  test('ProfileModel serializes documented GET /profile/me fields', () {
    final profile = ProfileModel.fromJson(_FakeApiClient().payload);

    expect(profile.toJson(), containsPair('nativeLanguage', 'pt-PT'));
    expect(profile.toJson(), containsPair('targetLanguage', 'en-US'));
    expect(profile.toJson(), containsPair('timeZone', 'Europe/Lisbon'));
  });
}
