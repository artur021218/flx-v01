/// DTO dos payloads reais de metas:
///   GET /goals/current -> { dailyMinutes, weeklyGoal, weeklyCompleted,
///                           monthlyGoal, monthlyCompleted }
///   GET /streak        -> { current, longest, lastActivity }
/// (contrato documentado em docs/progress-goals-contract.md, auditado B2-90)
///
/// Campos ausentes/opcionais usam valores neutros — nunca metas fabricadas.
class GoalModel {
  // Metas (GET /goals/current)
  final int dailyMinutes;
  final int weeklyGoal;
  final int weeklyCompleted;
  final int monthlyGoal;
  final int monthlyCompleted;

  // Streak (GET /streak)
  final int currentStreak;
  final int longestStreak;
  final String? lastActivity;

  const GoalModel({
    this.dailyMinutes = 0,
    this.weeklyGoal = 0,
    this.weeklyCompleted = 0,
    this.monthlyGoal = 0,
    this.monthlyCompleted = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastActivity,
  });

  factory GoalModel.fromGoals(Map<String, dynamic> json) {
    return GoalModel(
      dailyMinutes: (json['dailyMinutes'] as num?)?.toInt() ?? 0,
      weeklyGoal: (json['weeklyGoal'] as num?)?.toInt() ?? 0,
      weeklyCompleted: (json['weeklyCompleted'] as num?)?.toInt() ?? 0,
      monthlyGoal: (json['monthlyGoal'] as num?)?.toInt() ?? 0,
      monthlyCompleted: (json['monthlyCompleted'] as num?)?.toInt() ?? 0,
    );
  }

  GoalModel copyWithStreak({
    int? current,
    int? longest,
    String? lastActivity,
  }) {
    return GoalModel(
      dailyMinutes: dailyMinutes,
      weeklyGoal: weeklyGoal,
      weeklyCompleted: weeklyCompleted,
      monthlyGoal: monthlyGoal,
      monthlyCompleted: monthlyCompleted,
      currentStreak: current ?? currentStreak,
      longestStreak: longest ?? longestStreak,
      lastActivity: lastActivity ?? this.lastActivity,
    );
  }
}