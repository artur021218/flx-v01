import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/core_providers.dart';
import '../models/achievement_model.dart';
import '../repositories/achievements_repository.dart';

enum AchievementsStatus { loading, loaded, error }

class AchievementsState {
  final AchievementsStatus status;
  final List<AchievementModel> data;
  final String? error;

  const AchievementsState({
    this.status = AchievementsStatus.loading,
    this.data = const [],
    this.error,
  });
}

final achievementsRepositoryProvider = Provider<AchievementsRepository>((ref) {
  return AchievementsRepository(ref.read(apiClientProvider));
});

final achievementsProvider =
    StateNotifierProvider<AchievementsNotifier, AchievementsState>((ref) {
      return AchievementsNotifier(ref.read(achievementsRepositoryProvider));
    });

class AchievementsNotifier extends StateNotifier<AchievementsState> {
  AchievementsNotifier(this._repository) : super(const AchievementsState());

  final AchievementsRepository _repository;
  bool _inFlight = false;

  Future<void> load() async {
    if (_inFlight) return;
    _inFlight = true;
    state = const AchievementsState(status: AchievementsStatus.loading);

    try {
      final achievements = await _repository.getAchievements();
      if (mounted) {
        state = AchievementsState(
          status: AchievementsStatus.loaded,
          data: achievements,
        );
      }
    } catch (e) {
      if (mounted) {
        state = AchievementsState(
          status: AchievementsStatus.error,
          error: e.toString(),
        );
      }
    } finally {
      _inFlight = false;
    }
  }
}
