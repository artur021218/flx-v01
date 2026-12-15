import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../models/settings_model.dart';
import '../repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(apiClientProvider)),
);

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) => SettingsNotifier(ref.watch(settingsRepositoryProvider)),
);

enum SettingsStatus { idle, loading, loaded, updating, error }

class SettingsState {
  const SettingsState({
    this.status = SettingsStatus.idle,
    this.data,
    this.error,
  });

  final SettingsStatus status;

  /// Null indica preferências AINDA NÃO persistidas (ausência de registro,
  /// nunca um valor inventado).
  final SettingsModel? data;
  final Object? error;

  bool get isLoading => status == SettingsStatus.loading;
  bool get isUpdating => status == SettingsStatus.updating;
  bool get hasError => status == SettingsStatus.error;

  SettingsState copyWith({
    SettingsStatus? status,
    SettingsModel? data,
    Object? error,
    bool clearError = false,
  }) {
    return SettingsState(
      status: status ?? this.status,
      data: data ?? this.data,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier(this._repository) : super(const SettingsState());

  final SettingsRepository _repository;
  bool _inFlight = false;

  Future<void> load() async {
    if (state.isLoading || state.isUpdating || _inFlight) return;
    _inFlight = true;
    state = state.copyWith(status: SettingsStatus.loading, clearError: true);
    try {
      final settings = await _repository.getPreferences();
      // `settings` pode ser null (sem registro) — estado `loaded` com
      // `data == null` é determinístico e legítimo.
      state = SettingsState(status: SettingsStatus.loaded, data: settings);
    } catch (error) {
      state = state.copyWith(status: SettingsStatus.error, error: error);
    } finally {
      _inFlight = false;
    }
  }

  Future<bool> update(SettingsUpdate update) async {
    if (state.isUpdating) return false;
    final previous = state.data;
    state = state.copyWith(status: SettingsStatus.updating, clearError: true);
    try {
      final settings = await _repository.updatePreferences(update);
      state = SettingsState(status: SettingsStatus.loaded, data: settings);
      return true;
    } catch (error) {
      // Falha no PUT: preserva dados anteriores e propaga erro.
      state = SettingsState(
        status: SettingsStatus.error,
        data: previous,
        error: error,
      );
      return false;
    }
  }
}