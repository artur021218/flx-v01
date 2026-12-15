enum StartupStatus {
  initial,
  loading,
  refreshing,
  loadingProfile,
  loadingPreferences,
  needsOnboarding, // New status
  completed,
  error,
}

class StartupState {
  final StartupStatus status;
  final String message;
  final bool hasSession;
  final bool onboardingCompleted;
  final String? error;
  final int progress; // 0-100
  final String? resumeSessionId;

  const StartupState({
    this.status = StartupStatus.initial,
    this.message = '',
    this.hasSession = false,
    this.onboardingCompleted = false,
    this.error,
    this.progress = 0,
    this.resumeSessionId,
  });

  StartupState copyWith({
    StartupStatus? status,
    String? message,
    bool? hasSession,
    bool? onboardingCompleted,
    String? error,
    int? progress,
    String? resumeSessionId,
  }) {
    return StartupState(
      status: status ?? this.status,
      message: message ?? this.message,
      hasSession: hasSession ?? this.hasSession,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      error: error,
      progress: progress ?? this.progress,
      resumeSessionId: resumeSessionId ?? this.resumeSessionId,
    );
  }

  bool get isAuthenticated => hasSession;
  bool get isRedirecting => status == StartupStatus.completed;
}
