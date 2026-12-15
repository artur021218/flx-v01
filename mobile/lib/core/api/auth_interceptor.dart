import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';

import '../network/error_interceptor.dart' show routerKey;
import '../storage/token_storage.dart';

/// Interceptor que implementa o refresh automático de Access Token.
///
/// Quando uma requisição autenticada retorna **401 Unauthorized**:
///   1. Não apaga os tokens imediatamente;
///   2. Verifica se existe um `refreshToken` persistido no storage;
///   3. Executa `POST /auth/refresh` (com lock global — várias requisições
///      401 simultâneas aguardam a MESMA chamada de renovação);
///   4. Em caso de sucesso, persiste os novos tokens e repete EXATAMENTE
///      UMA VEZ a requisição original com o novo Access Token;
///   5. Em caso de falha (token expirado/revogado), limpa os tokens e
///      redireciona para a tela de login.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this.storage, this._dio) {
    // Dio dedicado exclusivamente ao refresh: sem interceptors, garantindo
    // que o próprio POST /auth/refresh nunca caia novamente em onError
    // (prevenção de loop infinito de 401).
    _refreshDio = Dio(_dio.options);
  }

  static const String _refreshPath = '/auth/refresh';
  static const String _retriedFlagKey = 'auth_retried';

  final TokenStorage storage;
  final Dio _dio;
  late final Dio _refreshDio;

  /// Lock global de refresh: enquanto um refresh estiver em andamento,
  /// novas requisições 401 aguardam o mesmo [Future] (queueing de
  /// requisições paralelas — apenas uma chamada a /auth/refresh por vez).
  Future<String?>? _refreshInFlight;

  /// Evita múltiplos redirecionamentos para /login quando várias
  /// requisições em fila falham juntas.
  bool _loginRedirectScheduled = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await storage.readToken();

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final isUnauthorized = err.response?.statusCode == 401;
    final isRefreshRequest = err.requestOptions.path.contains(_refreshPath);
    final alreadyRetried = err.requestOptions.extra[_retriedFlagKey] == true;

    // 1. Age APENAS em 401 de recursos autenticados. O próprio endpoint
    //    /auth/refresh e retries já realizados jamais passam por aqui.
    if (!isUnauthorized || isRefreshRequest || alreadyRetried) {
      handler.next(err);
      return;
    }

    try {
      // 2. Renova o Access Token (uma única chamada em paralelo).
      final newAccessToken = await _refreshAccessToken();

      if (newAccessToken == null) {
        await _handleUnrecoverableAuth();
        handler.next(err);
        return;
      }

      // 3. Repete a requisição original EXATAMENTE UMA VEZ.
      final options = err.requestOptions;
      options.extra[_retriedFlagKey] = true;
      options.headers['Authorization'] = 'Bearer $newAccessToken';

      try {
        final retriedResponse = await _dio.fetch<dynamic>(options);
        handler.resolve(retriedResponse);
      } catch (retryError) {
        // Novo 401 (token ainda inválido) ou erro de rede no retry:
        // não há novas tentativas; limpa tokens e vai para o login.
        await _handleUnrecoverableAuth();
        handler.next(retryError is DioException ? retryError : err);
      }
    } catch (_) {
      // 4. Falha explícita ao renovar (token expirado/revogado/servidor).
      await _handleUnrecoverableAuth();
      handler.next(err);
    }
  }

  Future<String?> _refreshAccessToken() async {
    final inFlight = _refreshInFlight;

    if (inFlight != null) {
      return inFlight;
    }

    final request = _performRefresh();
    _refreshInFlight = request;

    try {
      return await request;
    } finally {
      _refreshInFlight = null;
    }
  }

  Future<String?> _performRefresh() async {
    final refreshToken = await storage.getRefreshToken();

    // Sem refresh token persistido ⇒ a sessão não é recuperável.
    if (refreshToken == null || refreshToken.isEmpty) {
      return null;
    }

    // Alinha o transporte com o Dio principal (necessário para a web, onde o
    // adapter é o BrowserHttpClientAdapter, e para testes com adapter fake).
    _refreshDio.httpClientAdapter = _dio.httpClientAdapter;

    final response = await _refreshDio.post<Map<String, dynamic>>(
      _refreshPath,
      data: {'refreshToken': refreshToken},
    );

    final data = response.data;

    if (data == null) {
      return null;
    }

    final newAccessToken = data['accessToken'] as String?;
    final newRefreshToken = data['refreshToken'] as String?;

    if (newAccessToken == null || newAccessToken.isEmpty) {
      return null;
    }

    // 3. Persiste os novos tokens ANTES de repetir a requisição original.
    await storage.saveAccessToken(newAccessToken);

    if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
      await storage.saveRefreshToken(newRefreshToken);
    }

    return newAccessToken;
  }

  Future<void> _handleUnrecoverableAuth() async {
    await storage.clearTokens();
    _redirectToLogin();
  }

  void _redirectToLogin() {
    if (_loginRedirectScheduled) {
      return;
    }
    _loginRedirectScheduled = true;

    final context = routerKey.currentContext;

    if (context == null) {
      return;
    }

    GoRouter.of(context).go('/login');
  }
}
