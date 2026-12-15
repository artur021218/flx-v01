// test/core/api/auth_interceptor_test.dart
//
// Testes do fluxo obrigatório:
//   401 → POST /auth/refresh → salvar tokens → retry ÚNICO da request original.
//
// Cobre também AuthRepository.refresh() (sem loop) e o redirecionamento para
// /login quando o refresh automático falha.

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/api/auth_interceptor.dart';
import 'package:mobile/core/network/error_interceptor.dart' show routerKey;
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';

// ── Storage fake ─────────────────────────────────────────────────────────────

class _MemoryTokenStorage implements TokenStorage {
  _MemoryTokenStorage({String? access, String? refresh})
    : _access = access,
      _refresh = refresh;

  String? _access;
  String? _refresh;

  @override
  Future<void> saveAccessToken(String token) async => _access = token;

  @override
  Future<void> saveRefreshToken(String token) async => _refresh = token;

  @override
  Future<String?> getAccessToken() async => _access;

  @override
  Future<String?> getRefreshToken() async => _refresh;

  @override
  Future<void> clearTokens() async {
    _access = null;
    _refresh = null;
  }

  @override
  Future<bool> hasTokens() async => _access != null && _refresh != null;

  @override
  Future<String?> readToken() async => _access;

  @override
  Future<void> deleteToken() async => clearTokens();
}

// ── Backend fake (HttpClientAdapter) ─────────────────────────────────────────

ResponseBody _json(Map<String, dynamic> body, int status) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        'content-type': ['application/json'],
      },
    );

abstract class _FakeBackend implements HttpClientAdapter {
  _FakeBackend({this.delay = Duration.zero});

  final Duration delay;
  int refreshCalls = 0;
  int protectedCalls = 0;
  final List<String> pathsCalled = [];
  Map<String, dynamic>? lastRefreshBody;

  Future<void> _wait() =>
      delay == Duration.zero ? Future.value() : Future<void>.delayed(delay);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await _wait();
    pathsCalled.add(options.path);

    if (options.path.contains('/auth/refresh')) {
      refreshCalls++;
      final data = options.data;
      if (data is Map) {
        lastRefreshBody = data.cast<String, dynamic>();
      }
      return handleRefresh(options);
    }

    protectedCalls++;
    return handleProtected(options);
  }

  Future<ResponseBody> handleRefresh(RequestOptions options);

  Future<ResponseBody> handleProtected(RequestOptions options);

  @override
  void close({bool force = false}) {}
}

class _RefreshBackend extends _FakeBackend {
  _RefreshBackend({
    super.delay,
    this.protectedStatusFor = const {},
    this.refreshStatus = 200,
  });

  /// Status HTTP da rota protegida, indexado pelo access token enviado.
  final Map<String, int> protectedStatusFor;

  /// Status retornado por POST /auth/refresh (200 = ok; 401 = expirado/revogado).
  final int refreshStatus;

  @override
  Future<ResponseBody> handleRefresh(RequestOptions options) async {
    if (refreshStatus != 200) {
      return _json({'message': 'refresh rejected'}, refreshStatus);
    }
    return _json({'accessToken': 'at2', 'refreshToken': 'rt2'}, 200);
  }

  @override
  Future<ResponseBody> handleProtected(RequestOptions options) async {
    final auth = options.headers['Authorization'] as String? ?? '';
    final token = auth.startsWith('Bearer ') ? auth.substring(7) : auth;
    return _json({
      'ok': true,
      'path': options.path,
    }, protectedStatusFor[token] ?? 200);
  }
}

Dio _buildDio(_FakeBackend backend, TokenStorage storage) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test.local'));
  dio.httpClientAdapter = backend;
  dio.interceptors.add(AuthInterceptor(storage, dio));
  return dio;
}

// ── Testes ───────────────────────────────────────────────────────────────────

void main() {
  group('AuthInterceptor – 401 com refresh automático', () {
    test('1. Access válido → request normal, nenhum refresh', () async {
      final backend = _RefreshBackend(protectedStatusFor: {'at1': 200});
      final storage = _MemoryTokenStorage(access: 'at1', refresh: 'rt1');
      final dio = _buildDio(backend, storage);

      final res = await dio.get('/me');

      expect(res.statusCode, 200);
      expect(res.data['ok'], isTrue);
      expect(backend.protectedCalls, 1);
      expect(backend.refreshCalls, 0);
    });

    test(
      '2. Access expirado → refresh → tokens salvos → retry único → sucesso',
      () async {
        final backend = _RefreshBackend(
          protectedStatusFor: {'at1': 401, 'at2': 200},
        );
        final storage = _MemoryTokenStorage(access: 'at1', refresh: 'rt1');
        final dio = _buildDio(backend, storage);

        final res = await dio.get('/activities/123');

        expect(res.statusCode, 200);
        expect(backend.protectedCalls, 2); // original + retry
        expect(backend.refreshCalls, 1); // apenas UM refresh
        expect(backend.lastRefreshBody, {'refreshToken': 'rt1'});
        // Nenhum POST /auth/login durante o refresh (sessionId é preservado no backend).
        expect(
          backend.pathsCalled.where((p) => p.contains('/auth/login')),
          isEmpty,
        );
        expect(await storage.getAccessToken(), 'at2');
        expect(await storage.getRefreshToken(), 'rt2');
      },
    );

    test(
      '3. Refresh Token expirado (401) → refresh falha → tokens limpos',
      () async {
        final backend = _RefreshBackend(
          refreshStatus: 401,
          protectedStatusFor: {'at1': 401},
        );
        final storage = _MemoryTokenStorage(access: 'at1', refresh: 'rt1');
        final dio = _buildDio(backend, storage);

        await expectLater(
          dio.get('/activities/123'),
          throwsA(isA<DioException>()),
        );

        expect(backend.refreshCalls, 1);
        expect(backend.protectedCalls, 1); // sem retry
        expect(await storage.hasTokens(), isFalse);
      },
    );

    test(
      '4. Refresh inválido/revogado (400) → refresh falha → tokens limpos',
      () async {
        final backend = _RefreshBackend(
          refreshStatus: 400,
          protectedStatusFor: {'at1': 401},
        );
        final storage = _MemoryTokenStorage(access: 'at1', refresh: 'rt1');
        final dio = _buildDio(backend, storage);

        await expectLater(
          dio.get('/activities/123'),
          throwsA(isA<DioException>()),
        );

        expect(backend.refreshCalls, 1);
        expect(backend.protectedCalls, 1); // sem retry
        expect(await storage.hasTokens(), isFalse);
      },
    );

    test(
      '5. Retry ainda devolve 401 → SEM segundo refresh; tokens limpos',
      () async {
        final backend = _RefreshBackend(
          protectedStatusFor: {'at1': 401, 'at2': 401},
        );
        final storage = _MemoryTokenStorage(access: 'at1', refresh: 'rt1');
        final dio = _buildDio(backend, storage);

        await expectLater(
          dio.get('/activities/123'),
          throwsA(isA<DioException>()),
        );

        expect(backend.refreshCalls, 1); // apenas UM refresh total
        expect(backend.protectedCalls, 2); // original + retry
        expect(await storage.hasTokens(), isFalse);
      },
    );

    test(
      '6. Duas requests 401 simultâneas → apenas UM refresh efetivo',
      () async {
        final backend = _RefreshBackend(
          delay: const Duration(milliseconds: 50),
          protectedStatusFor: {'at1': 401, 'at2': 200},
        );
        final storage = _MemoryTokenStorage(access: 'at1', refresh: 'rt1');
        final dio = _buildDio(backend, storage);

        final results = await Future.wait([
          dio.get('/activities/1'),
          dio.get('/activities/2'),
        ]);

        expect(results[0].statusCode, 200);
        expect(results[1].statusCode, 200);
        expect(backend.refreshCalls, 1); // refresh compartilhado/serializado
        expect(backend.protectedCalls, 4); // 2 originais + 2 retries
        expect(await storage.getAccessToken(), 'at2');
      },
    );

    test('7. /auth/refresh retorna 401 → NÃO entra em loop', () async {
      final backend = _RefreshBackend(
        refreshStatus: 401,
        protectedStatusFor: {'at1': 401},
      );
      final storage = _MemoryTokenStorage(access: 'at1', refresh: 'rt1');
      final api = ApiClient(storage)..dio.httpClientAdapter = backend;

      await expectLater(
        AuthRepository(apiClient: api, tokenStorage: storage).refresh(),
        throwsA(isA<DioException>()),
      );

      // O refresh NÃO é interceptado pelo mecanismo automático (uma única chamada).
      expect(backend.refreshCalls, 1);
    });

    test(
      'AuthRepository.refresh: sucesso rotaciona e salva novos tokens',
      () async {
        final backend = _RefreshBackend();
        final storage = _MemoryTokenStorage(access: 'at1', refresh: 'rt1');
        final api = ApiClient(storage)..dio.httpClientAdapter = backend;

        await AuthRepository(apiClient: api, tokenStorage: storage).refresh();

        expect(backend.refreshCalls, 1);
        expect(backend.lastRefreshBody, {'refreshToken': 'rt1'});
        expect(await storage.getAccessToken(), 'at2');
        expect(await storage.getRefreshToken(), 'rt2');
      },
    );
  });

  group('AuthInterceptor – redirecionamento para login', () {
    testWidgets('falha de refresh limpa tokens e redireciona para /login', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: GoRouter(
            navigatorKey: routerKey,
            initialLocation: '/home',
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const Scaffold(body: Text('HOME')),
              ),
              GoRoute(
                path: '/login',
                builder: (_, _) => const Scaffold(body: Text('LOGIN')),
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final backend = _RefreshBackend(
        refreshStatus: 401,
        protectedStatusFor: {'at1': 401},
      );
      final storage = _MemoryTokenStorage(access: 'at1', refresh: 'rt1');
      final dio = _buildDio(backend, storage);

      // Executa o request na zona async real (fora do FakeAsync do
      // testWidgets) para o futuro HTTP completar de forma determinística.
      await tester.runAsync(() async {
        await expectLater(
          dio.get('/activities/123'),
          throwsA(isA<DioException>()),
        );
      });

      // Processa o redirecionamento agendado pelo interceptor.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('LOGIN'), findsOneWidget);
      expect(find.text('HOME'), findsNothing);
      expect(await storage.hasTokens(), isFalse);
    });
  });
}
