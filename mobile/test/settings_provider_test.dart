import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/settings/models/settings_model.dart';
import 'package:mobile/features/settings/providers/settings_provider.dart';
import 'package:mobile/features/settings/repositories/settings_repository.dart';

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

class _SeededSettingsNotifier extends SettingsNotifier {
  _SeededSettingsNotifier(super.repository);

  void seed(SettingsModel data) {
    state = SettingsState(status: SettingsStatus.loaded, data: data);
  }
}

Map<String, dynamic> _realPayload() => {
  'userId': 'user-1',
  'notificationsEnabled': false,
  'theme': 'dark',
  'voiceSpeed': 1.25,
  'microphoneEnabled': false,
  'speakerEnabled': true,
  'updatedAt': '2026-08-15T14:11:55.315Z',
};

class _FakeApiClient extends ApiClient {
  _FakeApiClient({
    this.failGet = false,
    this.failPut = false,
    this.emptyGet = false,
  }) : super(_TokenStorage());

  final bool failGet;
  final bool failPut;
  final bool emptyGet;
  String? lastGetPath;
  String? lastPutPath;
  Object? lastPutData;

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    lastGetPath = path;
    if (failGet) throw _failure(path, 500);
    if (emptyGet) {
      return Response<T>(
        requestOptions: RequestOptions(path: path),
        data: '' as T,
      );
    }
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: _realPayload() as T,
    );
  }

  @override
  Future<Response<T>> put<T>(String path, {Object? data}) async {
    lastPutPath = path;
    lastPutData = data;
    if (failPut) throw _failure(path, 503);
    final merged = <String, dynamic>{..._realPayload()};
    if (data is Map<String, dynamic>) merged.addAll(data);
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: merged as T,
    );
  }

  DioException _failure(String path, int status) => DioException(
    requestOptions: RequestOptions(path: path),
    response: Response(
      requestOptions: RequestOptions(path: path),
      statusCode: status,
    ),
    message: 'settings unavailable',
  );
}
void main() {
  test('READ objeto real -> loaded com dados do GET /profile/preferences',
      () async {
    final api = _FakeApiClient();
    final notifier = SettingsNotifier(SettingsRepository(api));

    await notifier.load();

    expect(api.lastGetPath, '/profile/preferences');
    expect(notifier.state.status, SettingsStatus.loaded);
    final data = notifier.state.data;
    expect(data, isNotNull);
    expect(data!.userId, 'user-1');
    expect(data.notificationsEnabled, isFalse);
    expect(data.theme, 'dark');
    expect(data.voiceSpeed, 1.25);
    expect(data.microphoneEnabled, isFalse);
    expect(data.speakerEnabled, isTrue);
    expect(data.updatedAt, isNotNull);
  });

  test('READ corpo vazio (200 + 0 bytes) -> loaded com data null, sem defaults',
      () async {
    final api = _FakeApiClient(emptyGet: true);
    final notifier = SettingsNotifier(SettingsRepository(api));

    await notifier.load();

    expect(notifier.state.status, SettingsStatus.loaded);
    // AUSÊNCIA de registro: nunca fabricar defaults artificiais.
    expect(notifier.state.data, isNull);
  });

  test('READ erro HTTP -> error sem dados fake', () async {
    final api = _FakeApiClient(failGet: true);
    final notifier = SettingsNotifier(SettingsRepository(api));

    await notifier.load();

    expect(notifier.state.status, SettingsStatus.error);
    expect(notifier.state.error, isNotNull);
    expect(notifier.state.data, isNull);
  });

  test('UPDATE válido -> payload restrito enviado e estado atualizado',
      () async {
    final api = _FakeApiClient();
    final notifier = SettingsNotifier(SettingsRepository(api));

    final saved = await notifier.update(
      const SettingsUpdate(
        notificationsEnabled: false,
        theme: 'dark',
        voiceSpeed: 1.25,
        microphoneEnabled: false,
        speakerEnabled: true,
      ),
    );

    expect(saved, isTrue);
    expect(api.lastPutPath, '/profile/preferences');
    expect(api.lastPutData, {
      'notificationsEnabled': false,
      'theme': 'dark',
      'voiceSpeed': 1.25,
      'microphoneEnabled': false,
      'speakerEnabled': true,
    });
    expect(notifier.state.status, SettingsStatus.loaded);
    final data = notifier.state.data!;
    expect(data.notificationsEnabled, isFalse);
    expect(data.theme, 'dark');
    expect(data.voiceSpeed, 1.25);
  });

  test('UPDATE falha -> erro propagado e estado anterior preservado', () async {
    final failing = _SeededSettingsNotifier(
      SettingsRepository(_FakeApiClient(failPut: true)),
    )..seed(SettingsModel.fromJson(_realPayload()));
    final previous = failing.state.data;

    final saved = await failing.update(const SettingsUpdate(theme: 'dark'));

    expect(saved, isFalse);
    expect(failing.state.status, SettingsStatus.error);
    expect(failing.state.error, isNotNull);
    expect(failing.state.data, same(previous));
  });

  test('Validação de domínio: theme e voiceSpeed mapeados; PUT restrito', () {
    final model = SettingsModel.fromJson(_realPayload());
    expect(model.theme, 'dark');
    expect(model.voiceSpeed, 1.25);

    const update = SettingsUpdate(theme: 'light');
    expect(update.toJson(), {'theme': 'light'});
    // Campos read-only gerenciados pelo servidor nunca entram no payload PUT.
    expect(update.toJson().containsKey('userId'), isFalse);
    expect(update.toJson().containsKey('updatedAt'), isFalse);
  });
}