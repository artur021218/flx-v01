import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../models/learning_progress.dart';
import '../repositories/learning_progress_repository.dart';

final learningProgressRepositoryProvider = Provider<LearningProgressRepository>(
  (ref) {
    return LearningProgressRepository(ref.read(apiClientProvider));
  },
);

final learningProgressProvider =
    AsyncNotifierProvider.family<
      LearningProgressNotifier,
      LearningProgress,
      String
    >(LearningProgressNotifier.new);

class LearningProgressNotifier
    extends FamilyAsyncNotifier<LearningProgress, String> {
  late final LearningProgressRepository _repository;

  @override
  Future<LearningProgress> build(String lessonId) async {
    _repository = ref.read(learningProgressRepositoryProvider);

    return _repository.getProgress(lessonId);
  }

  Future<LearningProgress> getProgress() async {
    final progress = await _repository.getProgress(arg);

    state = AsyncData(progress);

    return progress;
  }

  Future<void> startLesson() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() => _repository.startLesson(arg));
  }

  Future<void> updateProgress({
    required int progress,
    int? currentDialogue,
    int? currentExercise,
  }) async {
    state = await AsyncValue.guard(
      () => _repository.updateProgress(
        lessonId: arg,
        progress: progress,
        currentDialogue: currentDialogue,
        currentExercise: currentExercise,
      ),
    );
  }

  Future<void> completeLesson() async {
    state = await AsyncValue.guard(() => _repository.completeLesson(arg));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() => _repository.getProgress(arg));
  }
}
