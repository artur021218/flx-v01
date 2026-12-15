import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/providers/core_providers.dart';

enum AssessmentStatus { loading, loaded, generating, error }

class AssessmentState {
  final AssessmentStatus status;
  final double? overallScore;
  final Map<String, double>? competencies;
  final String? summary;
  final List<String>? strengths;
  final List<String>? improvements;
  final String? recommendation;
  final String? error;

  const AssessmentState({
    this.status = AssessmentStatus.loading,
    this.overallScore,
    this.competencies,
    this.summary,
    this.strengths,
    this.improvements,
    this.recommendation,
    this.error,
  });

  AssessmentState copyWith({
    AssessmentStatus? status,
    double? overallScore,
    Map<String, double>? competencies,
    String? summary,
    List<String>? strengths,
    List<String>? improvements,
    String? recommendation,
    String? error,
    bool clearError = false,
  }) {
    return AssessmentState(
      status: status ?? this.status,
      overallScore: overallScore ?? this.overallScore,
      competencies: competencies ?? this.competencies,
      summary: summary ?? this.summary,
      strengths: strengths ?? this.strengths,
      improvements: improvements ?? this.improvements,
      recommendation: recommendation ?? this.recommendation,
      error: clearError ? null : error ?? this.error,
    );
  }
}

final assessmentProvider =
    StateNotifierProvider<AssessmentNotifier, AssessmentState>((ref) {
      return AssessmentNotifier(ref.read(apiClientProvider));
    });

class AssessmentNotifier extends StateNotifier<AssessmentState> {
  AssessmentNotifier(this._api) : super(const AssessmentState());

  final ApiClient _api;

  /// Session whose assessment data is already loaded in [state].
  /// Used to guarantee that the primary CTA dispatches B50 exactly once.
  String? _loadedSessionId;

  /// True while a B50 request (fetch-or-generate) is in flight.
  /// Protects against duplicate HTTP dispatch from rebuilds or double-taps.
  bool _b50InFlight = false;

  /// Fetches or generates the assessment for [sessionId] (B50 backend step).
  ///
  /// Dispatches at most one HTTP request at a time: while a request is in
  /// flight, concurrent calls (rebuilds, double-taps) are ignored.
  Future<void> load(String sessionId) async {
    if (_b50InFlight) return;

    _b50InFlight = true;
    state = const AssessmentState(status: AssessmentStatus.loading);

    try {
      // Attempt to fetch existing assessment; if none exists (404) generate it.
      // Dio throws DioException on 4xx — we must catch it, not inspect statusCode.
      Map<String, dynamic> data;
      try {
        final res = await _api.get<Map<String, dynamic>>('/assessment/$sessionId');
        data = res.data!;
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) {
          // No assessment yet — generate one now (B50 backend step)
          state = const AssessmentState(status: AssessmentStatus.generating);
          final genRes = await _api.post<Map<String, dynamic>>(
            '/assessment/$sessionId/generate',
          );
          data = genRes.data!;
        } else {
          rethrow;
        }
      }

      final comps = <String, double>{};
      if (data['fluencyScore'] != null) {
        comps['Fluência'] = (data['fluencyScore'] as num).toDouble();
      }
      if (data['pronunciationScore'] != null) {
        comps['Pronúncia'] = (data['pronunciationScore'] as num).toDouble();
      }
      if (data['grammarScore'] != null) {
        comps['Gramática'] = (data['grammarScore'] as num).toDouble();
      }
      if (data['vocabularyScore'] != null) {
        comps['Vocabulário'] = (data['vocabularyScore'] as num).toDouble();
      }

      final feedback = data['feedback'] as Map<String, dynamic>?;

      _loadedSessionId = sessionId;
      state = AssessmentState(
        status: AssessmentStatus.loaded,
        overallScore: (data['overallScore'] as num?)?.toDouble(),
        competencies: comps,
        summary: feedback?['summary'] as String?,
        strengths: (feedback?['strengths'] as List?)?.cast<String>(),
        improvements: (feedback?['improvements'] as List?)?.cast<String>(),
        recommendation: feedback?['recommendation'] as String?,
      );
    } catch (e) {
      state = AssessmentState(
        status: AssessmentStatus.error,
        error: e.toString(),
      );
    } finally {
      _b50InFlight = false;
    }
  }

  /// B50 execution for the primary CTA (Button "Ver resumo da atividade").
  ///
  /// Returns `true` when assessment data for [sessionId] is ready to hand off
  /// to Summary (140). If the data was already loaded by [load], this is a
  /// no-op (B50 dispatched exactly once). While a request is in flight it is
  /// also a no-op so double-taps cannot duplicate the HTTP dispatch.
  Future<bool> prepareForSummary(String sessionId) async {
    if (state.status == AssessmentStatus.loaded &&
        _loadedSessionId == sessionId) {
      return true;
    }
    if (_b50InFlight) return false;

    await load(sessionId);
    return state.status == AssessmentStatus.loaded &&
        _loadedSessionId == sessionId;
  }
}
