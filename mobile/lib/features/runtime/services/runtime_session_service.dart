import '../../learning/models/learning_progress.dart';
import '../../learning/repositories/learning_progress_repository.dart';
import '../models/runtime_lesson.dart';
import '../models/runtime_session.dart';
import '../repositories/runtime_repository.dart';

class RuntimeSessionService {
  RuntimeSessionService(this._runtimeRepository, this._learningRepository);

  final RuntimeRepository _runtimeRepository;
  final LearningProgressRepository _learningRepository;

  Future<RuntimeLesson> loadLesson(String lessonId) {
    return _runtimeRepository.getLesson(lessonId);
  }

  Future<LearningProgress> loadProgress(String lessonId) {
    return _learningRepository.getProgress(lessonId);
  }

  Future<LearningProgress> startLesson(String lessonId) {
    return _learningRepository.startLesson(lessonId);
  }

  Future<LearningProgress> updateProgress({
    required String lessonId,
    required double progress,
  }) {
    return _learningRepository.updateProgress(
      lessonId: lessonId,
      progress: progress.toInt(),
    );
  }

  Future<LearningProgress> completeLesson(String lessonId) {
    return _learningRepository.completeLesson(lessonId);
  }

  RuntimeSession nextDialogue(RuntimeSession session) {
    return session.copyWith(
      currentDialogueIndex: session.currentDialogueIndex + 1,
    );
  }

  RuntimeSession nextExercise(RuntimeSession session) {
    return session.copyWith(
      currentExerciseIndex: session.currentExerciseIndex + 1,
    );
  }
}
