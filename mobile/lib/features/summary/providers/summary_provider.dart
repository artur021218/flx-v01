import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/providers/core_providers.dart';
import '../../runtime/repositories/runtime_repository.dart';

enum SummaryStatus { loading, loaded, error }

class SummaryState {
  final SummaryStatus status;
  final int? durationSeconds;
  final int? xp;
  final int? topicsCompleted;
  final double? overallScore;
  final List<MapEntry<String, double>>? competencies;
  // B11-B — novas métricas de tempo, sempre em segundos.
  // `duration` legado é preservado e NÃO é reinterpretado.
  final int? exerciseSeconds;
  final int? speechSeconds;
  final int? sessionActiveSeconds;
  final String? error;
  // B16-F — continuidade adaptativa decidida pelo BACKEND. String interpretada
  // pelo Mobile, NUNCA recalculada aqui (Single Source of Truth no backend).
  final String? suggestedState; // 'START' | 'REINFORCE' | 'CONTINUE' | 'ADVANCE'
  final String? retryActivityId; // preenchido apenas em REINFORCE (mesma Activity)

  const SummaryState({
    this.status = SummaryStatus.loading,
    this.durationSeconds,
    this.xp,
    this.topicsCompleted,
    this.overallScore,
    this.competencies,
    this.exerciseSeconds,
    this.speechSeconds,
    this.sessionActiveSeconds,
    this.error,
    this.suggestedState,
    this.retryActivityId,
  });

  SummaryState copyWith({
    SummaryStatus? status,
    int? durationSeconds,
    int? xp,
    int? topicsCompleted,
    double? overallScore,
    List<MapEntry<String, double>>? competencies,
    int? exerciseSeconds,
    int? speechSeconds,
    int? sessionActiveSeconds,
    String? error,
    String? suggestedState,
    String? retryActivityId,
  }) {
    return SummaryState(
      status: status ?? this.status,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      xp: xp ?? this.xp,
      topicsCompleted: topicsCompleted ?? this.topicsCompleted,
      overallScore: overallScore ?? this.overallScore,
      competencies: competencies ?? this.competencies,
      exerciseSeconds: exerciseSeconds ?? this.exerciseSeconds,
      speechSeconds: speechSeconds ?? this.speechSeconds,
      sessionActiveSeconds: sessionActiveSeconds ?? this.sessionActiveSeconds,
      error: error ?? this.error,
      suggestedState: suggestedState ?? this.suggestedState,
      retryActivityId: retryActivityId ?? this.retryActivityId,
    );
  }
}

final summaryProvider = StateNotifierProvider<SummaryNotifier, SummaryState>((
  ref,
) {
  return SummaryNotifier(
    ref.read(apiClientProvider),
    RuntimeRepository(ref.read(apiClientProvider)),
  );
});

class SummaryNotifier extends StateNotifier<SummaryState> {
  SummaryNotifier(this._api, this._repo) : super(const SummaryState());

  final ApiClient _api;
  final RuntimeRepository _repo;

  /// Ponte para o contrato B6 (Summary → RuntimeRepository → for-lesson).
  /// Expõe o repository para que uma tela de Summary possa resolver a próxima
  /// Activity diretamente pelo backend. Hoje o fluxo de produção de progressão
  /// passa por [RuntimeNotifier.startFromLesson], que consome o mesmo contrato.
  Future<Map<String, dynamic>> startForLesson(String lessonId) {
    return _repo.startForLesson(lessonId);
  }

  Future<void> load(String sessionId) async {
    state = const SummaryState(status: SummaryStatus.loading);

    try {
      final res = await _api.post<Map<String, dynamic>>(
        '/activity-session/$sessionId/summary',
      );
      final data = res.data!;

      final comps = data['competencies'] as List?;
      final competencies = comps
          ?.map(
            (c) =>
                MapEntry(c['name'] as String, (c['score'] as num).toDouble()),
          )
          .toList();

      state = SummaryState(
        status: SummaryStatus.loaded,
        durationSeconds: data['duration'] as int?,
        xp: data['xp'] as int?,
        topicsCompleted: data['topicsCompleted'] as int?,
        overallScore: (data['overallScore'] as num?)?.toDouble(),
        competencies: competencies,
        exerciseSeconds: (data['exerciseSeconds'] as num?)?.toInt(),
        speechSeconds: (data['speechSeconds'] as num?)?.toInt(),
        sessionActiveSeconds: (data['sessionActiveSeconds'] as num?)?.toInt(),
        suggestedState: data['suggestedState'] as String?,
        retryActivityId: data['retryActivityId'] as String?,
      );
    } catch (e) {
      state = SummaryState(status: SummaryStatus.error, error: e.toString());
    }
  }
}

