/// DTO do payload real de `GET /progress` (contrato documentado em
/// docs/progress-goals-contract.md — auditado no B2-90 com HTTP real).
///
/// Campos opcionais usam valores neutros seguros (nunca dados fabricados).
/// O backend é dono do cálculo de xp/streak/level; o Flutter apenas consome.
class ProgressModel {
  final int xp;
  final String level;
  final int streak;
  final int dailyGoal;
  final int todayMinutes;
  final int studyMinutes;
  final int weeklyGoal;
  final int weeklyCompleted;
  // Métricas de tempo em segundos (B11-B). Campos legados permanecem; estes
  // são os novos contratos de `GET /progress`.
  final int speechSecondsToday;
  final int exerciseSecondsToday;
  final int sessionActiveSecondsToday;
  final List<Map<String, dynamic>> competencies;
  final List<Map<String, dynamic>> lastActivities;

  const ProgressModel({
    this.xp = 0,
    this.level = 'A1',
    this.streak = 0,
    this.dailyGoal = 0,
    this.todayMinutes = 0,
    this.studyMinutes = 0,
    this.weeklyGoal = 90,
    this.weeklyCompleted = 0,
    this.speechSecondsToday = 0,
    this.exerciseSecondsToday = 0,
    this.sessionActiveSecondsToday = 0,
    this.competencies = const [],
    this.lastActivities = const [],
  });

  factory ProgressModel.fromJson(Map<String, dynamic> json) {
    return ProgressModel(
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      level: json['level'] as String? ?? 'A1',
      streak: (json['streak'] as num?)?.toInt() ?? 0,
      dailyGoal: (json['dailyGoal'] as num?)?.toInt() ?? 0,
      todayMinutes: (json['todayMinutes'] as num?)?.toInt() ?? 0,
      studyMinutes: (json['studyMinutes'] as num?)?.toInt() ?? 0,
      weeklyGoal: (json['weeklyGoal'] as num?)?.toInt() ?? 90,
      weeklyCompleted: (json['weeklyCompleted'] as num?)?.toInt() ?? 0,
      speechSecondsToday: (json['speechSecondsToday'] as num?)?.toInt() ?? 0,
      exerciseSecondsToday:
          (json['exerciseSecondsToday'] as num?)?.toInt() ?? 0,
      sessionActiveSecondsToday:
          (json['sessionActiveSecondsToday'] as num?)?.toInt() ?? 0,
      competencies:
          (json['competencies'] as List?)?.cast<Map<String, dynamic>>() ??
              const [],
      lastActivities:
          (json['lastActivities'] as List?)?.cast<Map<String, dynamic>>() ??
              const [],
    );
  }
}