import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../learning/providers/learning_progress_provider.dart';
import '../models/runtime_session.dart';
import '../repositories/runtime_repository.dart';
import '../services/runtime_session_service.dart';

final runtimeRepositoryProvider = Provider<RuntimeRepository>((ref) {
  return RuntimeRepository(ref.read(apiClientProvider));
});

final runtimeSessionServiceProvider = Provider<RuntimeSessionService>((ref) {
  return RuntimeSessionService(
    ref.read(runtimeRepositoryProvider),
    ref.read(learningProgressRepositoryProvider),
  );
});

class RuntimeSessionNotifier extends StateNotifier<RuntimeSession?> {
  RuntimeSessionNotifier(this._service) : super(null);

  final RuntimeSessionService _service;

  Future<void> create(String lessonId) async {
    await _service.startLesson(lessonId);

    state = RuntimeSession(lessonId: lessonId, started: true);
  }

  Future<void> nextDialogue() async {
    if (state == null) return;

    state = _service.nextDialogue(state!);
  }

  Future<void> nextExercise() async {
    if (state == null) return;

    state = _service.nextExercise(state!);
  }

  void nextStep(int dialogueCount) {
    if (state == null) return;

    // Ainda estamos na etapa de diálogos
    if (state!.currentStep == 0 &&
        state!.currentDialogueIndex < dialogueCount - 1) {
      state = state!.copyWith(
        currentDialogueIndex: state!.currentDialogueIndex + 1,
      );
      return;
    }

    state = state!.copyWith(currentStep: state!.currentStep + 1);
  }

  void previousStep(int dialogueCount) {
    if (state == null) return;

    // Estamos em Vocabulary e já passamos pelos diálogos
    if (state!.currentStep == 1 && state!.currentDialogueIndex > 0) {
      state = state!.copyWith(
        currentStep: 0,
        currentDialogueIndex: dialogueCount - 1,
      );
      return;
    }

    // Ainda navegando entre diálogos
    if (state!.currentStep == 0 && state!.currentDialogueIndex > 0) {
      state = state!.copyWith(
        currentDialogueIndex: state!.currentDialogueIndex - 1,
      );
      return;
    }

    // Navegação normal
    state = state!.copyWith(
      currentStep: state!.currentStep > 0 ? state!.currentStep - 1 : 0,
    );
  }

  Future<void> complete() async {
    if (state == null) return;

    await _service.completeLesson(state!.lessonId);

    state = state!.copyWith(completed: true);
  }
}

final runtimeSessionProvider =
    StateNotifierProvider<RuntimeSessionNotifier, RuntimeSession?>((ref) {
      return RuntimeSessionNotifier(ref.read(runtimeSessionServiceProvider));
    });
