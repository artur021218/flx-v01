// test/core/storage/web_token_storage_test.dart
//
// Garante que WebTokenStorage (usada no Flutter Web/Chrome) substitui
// accessToken e refreshToken durante a rotação do refresh — sem criar
// armazenamento paralelo e sem perder o token que não mudou.

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/core/storage/web_token_storage.dart';

void main() {
  test(
    'WebTokenStorage: accessToken novo substitui o antigo (rotação)',
    () async {
      FlutterSecureStorage.setMockInitialValues({
        'access_token': 'at1',
        'refresh_token': 'rt1',
      });

      final storage = WebTokenStorage();
      await storage.saveAccessToken('at2');

      expect(await storage.getAccessToken(), 'at2');
      expect(await storage.getRefreshToken(), 'rt1'); // refresh old preservado
      expect(await storage.hasTokens(), isTrue);
    },
  );

  test(
    'WebTokenStorage: refreshToken novo substitui o antigo (rotação)',
    () async {
      FlutterSecureStorage.setMockInitialValues({
        'access_token': 'at1',
        'refresh_token': 'rt1',
      });

      final storage = WebTokenStorage();
      await storage.saveRefreshToken('rt2');

      expect(await storage.getRefreshToken(), 'rt2');
      expect(await storage.getAccessToken(), 'at1'); // access old preservado
      expect(await storage.hasTokens(), isTrue);
    },
  );

  test('WebTokenStorage: rotação completa mantém ambos os tokens', () async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'at1',
      'refresh_token': 'rt1',
    });

    final storage = WebTokenStorage();
    await storage.saveAccessToken('at2');
    await storage.saveRefreshToken('rt2');

    expect(await storage.getAccessToken(), 'at2');
    expect(await storage.getRefreshToken(), 'rt2');
    expect(await storage.hasTokens(), isTrue);
  });

  test('WebTokenStorage: clearTokens limpa ambos', () async {
    FlutterSecureStorage.setMockInitialValues({
      'access_token': 'at1',
      'refresh_token': 'rt1',
    });

    final storage = WebTokenStorage();
    await storage.clearTokens();

    expect(await storage.getAccessToken(), isNull);
    expect(await storage.getRefreshToken(), isNull);
    expect(await storage.hasTokens(), isFalse);
  });
}
