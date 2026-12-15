import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/storage/local_storage_service.dart';

import '../../app/route_guard.dart';
import '../../core/api/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../../core/providers/core_providers.dart';
import 'startup_state.dart';

final startupProvider = StateNotifierProvider<StartupNotifier, StartupState>((
  ref,
) {
  return StartupNotifier(
    ref.read(apiClientProvider),
    ref.read(tokenStorageProvider),
    ref.read(localStorageServiceProvider),
  );
});

class StartupNotifier extends StateNotifier<StartupState> {
  StartupNotifier(this._api, this._storage, this._localStorageService)
    : super(const StartupState());

  final ApiClient _api;
  final TokenStorage _storage;
  final LocalStorageService _localStorageService;

  Future<void> start() async {
    state = state.copyWith(
      status: StartupStatus.loading,
      message: 'Inicializando...',
      progress: 10,
    );

    try {
      // 1. Has session?
      final hasSession = await _storage.hasTokens();
      if (!hasSession) {
        state = state.copyWith(
          status: StartupStatus.completed,
          hasSession: false,
          message: 'Login necessário',
          progress: 100,
        );
        routeGuard.initialize(
          authenticated: false,
          onboardingCompleted: false,
          resumeSessionId: null,
        );
        return;
      }

      // 2. Refresh JWT
      state = state.copyWith(
        status: StartupStatus.refreshing,
        message: 'Atualizando sessão...',
        progress: 30,
      );
      try {
        final refreshToken = await _storage.getRefreshToken();
        if (refreshToken == null || refreshToken.isEmpty) {
          throw Exception('Refresh token not found.');
        }

        final refreshResponse = await _api.post<Map<String, dynamic>>(
          '/auth/refresh',
          data: {'refreshToken': refreshToken},
        );
        final refreshData = refreshResponse.data!;
        await _storage.saveAccessToken(refreshData['accessToken'] as String);
        await _storage.saveRefreshToken(refreshData['refreshToken'] as String);
      } catch (_) {
        await _storage.clearTokens();
        state = state.copyWith(
          status: StartupStatus.completed,
          hasSession: false,
          message: 'Sessão expirada',
          progress: 100,
        );
        routeGuard.initialize(
          authenticated: false,
          onboardingCompleted: false,
          resumeSessionId: null,
        );
        return;
      }

      final onboardingResponse = await _api.get<Map<String, dynamic>>(
        '/profile/onboarding',
      );
      final onboardingCompleted =
          onboardingResponse.data?['onboardingCompleted'] == true;

      if (!onboardingCompleted) {
        state = state.copyWith(
          status: StartupStatus.needsOnboarding,
          hasSession: true,
          onboardingCompleted: false,
          message: 'Onboarding necessário',
          progress: 100,
        );
        routeGuard.initialize(
          authenticated: true,
          onboardingCompleted: false,
          resumeSessionId: null,
        );
        return;
      }

      await _localStorageService.setOnboardingCompleted();

      // Resume discovery (read-only): detecta execução ativa (RuntimeState
      // status ACTIVE) para reidratar o runtime. Falha aqui NUNCA bloqueia o
      // fluxo padrão — segue para o /home normal.
      String? resumeSessionId;
      try {
        final resumeRes = await _api.get<Map<String, dynamic>>(
          '/activity-session/resume',
        );
        final resumeData = resumeRes.data;
        if (resumeData != null && resumeData['hasActiveSession'] == true) {
          resumeSessionId = resumeData['activitySessionId'] as String?;
        }
      } catch (_) {
        resumeSessionId = null; // mantém fluxo padrão (não quebra o startup)
      }

      // B4-40: Preferences agora pertencem ao SettingsProvider (GET/PUT
      // /profile/preferences). O load é acionado pelo feature Settings —
      // nenhuma requisição duplicada/descartada acontece aqui.
      state = state.copyWith(
        status: StartupStatus.completed,
        hasSession: true,
        onboardingCompleted: onboardingCompleted,
        resumeSessionId: resumeSessionId,
        message: 'Pronto!',
        progress: 100,
      );
      routeGuard.initialize(
        authenticated: true,
        onboardingCompleted: true,
        resumeSessionId: resumeSessionId,
      );
    } catch (e) {
      state = state.copyWith(
        status: StartupStatus.error,
        error: e.toString(),
        message: 'Erro ao iniciar',
      );
    }
  }
}
