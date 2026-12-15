import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/learning_progress.dart';
import '../repositories/learning_progress_repository.dart';
import 'learning_progress_provider.dart';

final learningProgressControllerProvider =
    AutoDisposeAsyncNotifierProviderFamily<
      LearningProgressController,
      LearningProgress,
      String
    >(LearningProgressController.new);

class LearningProgressController
    extends AutoDisposeFamilyAsyncNotifier<LearningProgress, String> {
  late final LearningProgressRepository _repository;

  @override
  Future<LearningProgress> build(String lessonId) async {
    _repository = ref.read(learningProgressRepositoryProvider);

    return _repository.getProgress(lessonId);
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
}
