class RuntimeSession {
  final String lessonId;
  final int currentDialogueIndex;
  final int currentExerciseIndex;
  final int currentStep;
  final double progress;
  final bool started;
  final bool completed;

  const RuntimeSession({
    required this.lessonId,
    this.currentDialogueIndex = 0,
    this.currentExerciseIndex = 0,
    this.currentStep = 0,
    this.progress = 0,
    this.started = false,
    this.completed = false,
  });

  RuntimeSession copyWith({
    String? lessonId,
    int? currentDialogueIndex,
    int? currentExerciseIndex,
    int? currentStep,
    double? progress,
    bool? started,
    bool? completed,
  }) {
    return RuntimeSession(
      lessonId: lessonId ?? this.lessonId,
      currentDialogueIndex: currentDialogueIndex ?? this.currentDialogueIndex,
      currentExerciseIndex: currentExerciseIndex ?? this.currentExerciseIndex,
      currentStep: currentStep ?? this.currentStep,
      progress: progress ?? this.progress,
      started: started ?? this.started,
      completed: completed ?? this.completed,
    );
  }
}
