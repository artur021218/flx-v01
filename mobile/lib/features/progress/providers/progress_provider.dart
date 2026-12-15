import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/progress/models/progress_model.dart';
import 'package:mobile/features/progress/repositories/progress_repository.dart';
import '../../../core/providers/core_providers.dart';

enum ProgressStatus { loading, loaded, error }

class ProgressState {
  final ProgressStatus status;
  final ProgressModel? data;
  final String? error;

  const ProgressState({
    this.status = ProgressStatus.loading,
    this.data,
    this.error,
  });

  // ---- Compat: getters legados usados pelas telas existentes ----
  int get xp => data?.xp ?? 0;
  String get level => data?.level ?? 'A1';
  int get streak => data?.streak ?? 0;
  int get studyMinutes => data?.studyMinutes ?? 0;
  int get dailyGoal => data?.dailyGoal ?? 0;
  int get todayMinutes => data?.todayMinutes ?? 0;
  int get weeklyGoal => data?.weeklyGoal ?? 90;
  int get weeklyCompleted => data?.weeklyCompleted ?? 0;
  int get speechSecondsToday => data?.speechSecondsToday ?? 0;
  int get exerciseSecondsToday => data?.exerciseSecondsToday ?? 0;
  int get sessionActiveSecondsToday => data?.sessionActiveSecondsToday ?? 0;
  List<Map<String, dynamic>> get competencies =>
      data?.competencies ?? const [];
  List<Map<String, dynamic>> get lastActivities =>
      data?.lastActivities ?? const [];
}

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepository(ref.read(apiClientProvider));
});

final progressProvider = StateNotifierProvider<ProgressNotifier, ProgressState>(
  (ref) {
    return ProgressNotifier(ref.read(progressRepositoryProvider));
  },
);

class ProgressNotifier extends StateNotifier<ProgressState> {
  ProgressNotifier(this._repository) : super(const ProgressState());
  final ProgressRepository _repository;

  bool _inFlight = false;

  Future<void> load() async {
    if (_inFlight) return;
    _inFlight = true;
    state = const ProgressState(status: ProgressStatus.loading);

    try {
      final model = await _repository.getProgress();
      if (mounted) {
        state = ProgressState(status: ProgressStatus.loaded, data: model);
      }
    } catch (e) {
      if (mounted) {
        state = ProgressState(status: ProgressStatus.error, error: e.toString());
      }
    } finally {
      _inFlight = false;
    }
  }
}