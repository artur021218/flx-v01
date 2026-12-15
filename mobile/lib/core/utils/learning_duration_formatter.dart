/// Formatação central de duração de aprendizagem.
///
/// Toda métrica de tempo de aprendizagem é tratada internamente como
/// `int seconds` (nunca "minutes" sem unidade explícita). Este é o único
/// lugar que converte segundos para texto de exibição curto, evitando
/// `~/60`, `~/1000` ou `duration.inMinutes` espalhados pelas telas.
///
/// Exemplos:
///   0    -> '0s'
///   42   -> '42s'
///   65   -> '1m 05s'
///   690  -> '11m 30s'
///   3600 -> '1h 00m'
String formatLearningDuration(int seconds) {
  if (seconds <= 0) return '0s';

  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final secs = seconds % 60;

  if (hours > 0) {
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }
  if (minutes > 0) {
    return '${minutes}m ${secs.toString().padLeft(2, '0')}s';
  }
  return '${secs}s';
}