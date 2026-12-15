import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/core_providers.dart';
import '../models/goal_model.dart';
import '../repositories/goals_repository.dart';

enum GoalsStatus { loading, loaded, error }

class GoalsState {
  final GoalsStatus status;
  final GoalModel? data;
  final String? error;

  const GoalsState({
    this.status = GoalsStatus.loading,
    this.data,
    this.error,
  });
}

final goalsRepositoryProvider = Provider<GoalsRepository>((ref) {
  return GoalsRepository(ref.read(apiClientProvider));
});

final goalsProvider = StateNotifierProvider<GoalsNotifier, GoalsState>((ref) {
  return GoalsNotifier(ref.read(goalsRepositoryProvider));
});

class GoalsNotifier extends StateNotifier<GoalsState> {
  GoalsNotifier(this._repository) : super(const GoalsState());
  final GoalsRepository _repository;

  bool _inFlight = false;

  Future<void> load() async {
    if (_inFlight) return;
    _inFlight = true;
    state = const GoalsState(status: GoalsStatus.loading);

    try {
      final goals = await _repository.getGoals();
      // Streak é complementar: falha pontual não derruba as metas reais.
      Map<String, dynamic> streak = const {};
      try {
        streak = await _repository.getStreak();
      } catch (_) {
        // streak fica neutro (0) — sem valores fabricados.
      }

      final model = goals.copyWithStreak(
        current: (streak['current'] as num?)?.toInt(),
        longest: (streak['longest'] as num?)?.toInt(),
        lastActivity: streak['lastActivity'] as String?,
      );

      if (mounted) {
        state = GoalsState(status: GoalsStatus.loaded, data: model);
      }
    } catch (e) {
      if (mounted) {
        state = GoalsState(status: GoalsStatus.error, error: e.toString());
      }
    } finally {
      _inFlight = false;
    }
  }
}