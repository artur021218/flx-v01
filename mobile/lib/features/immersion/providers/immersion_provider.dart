import 'dart:typed_data';

import 'package:dio/dio.dart' show Options, ResponseType;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/providers/core_providers.dart';
import '../../speech/providers/speech_provider.dart';
import '../../speech/services/player_service.dart';

enum ImmersionPhase { loading, ready, conversation, submitting, error }

/// Estado do primeiro fluxo funcional da Immersion V1.
///
/// Fases:
///   loading      → carregando a experiência a partir do Assessment #1;
///   ready        → experiência pronta (narração/voz/prompt/dica) — ou, quando
///                  a conversa já foi enviada, pronta para ver o resultado;
///   conversation → conversa natural criada (nova ActivitySession da MESMA
///                  atividade, no mesmo território temático);
///   submitting   → enviando a 2ª produção (attempt + finish).
class ImmersionState {
  final ImmersionPhase phase;
  final String? sourceSessionId;
  final String? activityId;
  final String? topicId;
  final String? theme;
  final String? level;
  final String? narration;
  final String? narrationAudioUrl;
  final List<String> prompts;
  final String? tip;
  final String? conversationSessionId;
  final String? transcript;
  // ── Immersion V1.1 — voz real (TTS) ────────────────────────────────────
  final Uint8List? audioBytes;
  final bool audioLoading;
  final bool audioAvailable;
  // ── Immersion V1.2 — conversa contextual adaptativa ────────────────────
  /// Histórico de turnos: cada um { prompt, student }.
  final List<Map<String, String>> conversationTurns;
  /// Próxima pergunta do FlyLang a mostrar.
  final String? currentPrompt;
  final int turnCount;
  final bool conversationFinished;
  final int conversationDurationMs;
  final String? error;

  const ImmersionState({
    this.phase = ImmersionPhase.loading,
    this.sourceSessionId,
    this.activityId,
    this.topicId,
    this.theme,
    this.level,
    this.narration,
    this.narrationAudioUrl,
    this.prompts = const [],
    this.tip,
    this.conversationSessionId,
    this.transcript,
    this.audioBytes,
    this.audioLoading = false,
    this.audioAvailable = false,
    this.conversationTurns = const [],
    this.currentPrompt,
    this.turnCount = 0,
    this.conversationFinished = false,
    this.conversationDurationMs = 0,
    this.error,
  });

  ImmersionState copyWith({
    ImmersionPhase? phase,
    String? sourceSessionId,
    String? activityId,
    String? topicId,
    String? theme,
    String? level,
    String? narration,
    String? narrationAudioUrl,
    List<String>? prompts,
    String? tip,
    String? conversationSessionId,
    String? transcript,
    Uint8List? audioBytes,
    bool? audioLoading,
    bool? audioAvailable,
    List<Map<String, String>>? conversationTurns,
    String? currentPrompt,
    int? turnCount,
    bool? conversationFinished,
    int? conversationDurationMs,
    String? error,
    bool clearError = false,
  }) {
    return ImmersionState(
      phase: phase ?? this.phase,
      sourceSessionId: sourceSessionId ?? this.sourceSessionId,
      activityId: activityId ?? this.activityId,
      topicId: topicId ?? this.topicId,
      theme: theme ?? this.theme,
      level: level ?? this.level,
      narration: narration ?? this.narration,
      narrationAudioUrl: narrationAudioUrl ?? this.narrationAudioUrl,
      prompts: prompts ?? this.prompts,
      tip: tip ?? this.tip,
      conversationSessionId:
          conversationSessionId ?? this.conversationSessionId,
      transcript: transcript ?? this.transcript,
      audioBytes: audioBytes ?? this.audioBytes,
      audioLoading: audioLoading ?? this.audioLoading,
      audioAvailable: audioAvailable ?? this.audioAvailable,
      conversationTurns: conversationTurns ?? this.conversationTurns,
      currentPrompt: currentPrompt ?? this.currentPrompt,
      turnCount: turnCount ?? this.turnCount,
      conversationFinished: conversationFinished ?? this.conversationFinished,
      conversationDurationMs:
          conversationDurationMs ?? this.conversationDurationMs,
      error: clearError ? null : error ?? this.error,
    );
  }
}

final immersionProvider = StateNotifierProvider<ImmersionNotifier, ImmersionState>(
  (ref) {
    return ImmersionNotifier(
      ref.read(apiClientProvider),
      ref.read(playerServiceProvider),
    );
  },
);
class ImmersionNotifier extends StateNotifier<ImmersionState> {
  ImmersionNotifier(this._api, this._player) : super(const ImmersionState());

  final ApiClient _api;
  final PlayerService _player;

  /// Carrega a experiência (POST /immersion/:sourceSessionId) a partir da
  /// sessão da Tentativa 1. O backend é a autoridade do conteúdo.
  Future<void> load(String sourceSessionId) async {
    state = ImmersionState(
      phase: ImmersionPhase.loading,
      sourceSessionId: sourceSessionId,
    );

    try {
      final res = await _api
          .post<Map<String, dynamic>>('/immersion/$sourceSessionId');
      final data = res.data!;

      final prompts = (data['prompts'] as List?)?.cast<String>() ?? const <String>[];
      state = ImmersionState(
        phase: ImmersionPhase.ready,
        sourceSessionId: sourceSessionId,
        activityId: data['activityId'] as String?,
        topicId: data['topicId'] as String?,
        theme: data['theme'] as String?,
        level: data['level'] as String?,
        narration: data['narration'] as String?,
        narrationAudioUrl: data['narrationAudioUrl'] as String?,
        prompts: prompts,
        tip: data['tip'] as String?,
        // V1.2: primeira pergunta = ponte (retoma a produção do aluno).
        currentPrompt: prompts.isNotEmpty
            ? prompts.first
            : 'Conte-me sobre você.',
      );
      // Immersion V1.1 — voz real. Baixa o áudio (TTS) via ApiClient
      // autenticado; erro/não-disponível mantém o fallback textual (a tela
      // permanece navegável até a conversa).
      await _loadAudio(sourceSessionId);
    } catch (e) {
      state = ImmersionState(
        phase: ImmersionPhase.error,
        sourceSessionId: sourceSessionId,
        error: e.toString(),
      );
    }
  }

  /// Baixa o MP3 da narração (GET /immersion/:id/audio, JWT via ApiClient).
  Future<void> _loadAudio(String sourceSessionId) async {
    state = state.copyWith(audioLoading: true);
    try {
      final res = await _api.dio.get<List<int>>(
        '/immersion/$sourceSessionId/audio',
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = Uint8List.fromList(res.data ?? const <int>[]);
      if (bytes.isEmpty) {
        state = state.copyWith(audioLoading: false, audioAvailable: false);
        return;
      }
      state = state.copyWith(
        audioLoading: false,
        audioAvailable: true,
        audioBytes: bytes,
      );
    } catch (e) {
      // Fallback textual preservado: sem áudio, sem travar a tela.
      state = state.copyWith(audioLoading: false, audioAvailable: false);
    }
  }

  /// Reproduz a narração (voz é o elemento principal quando há áudio).
  Future<void> playNarration() async {
    final bytes = state.audioBytes;
    if (bytes == null || bytes.isEmpty) return;
    await _player.playBytes(bytes);
  }

  /// Cria a "conversa natural": nova ActivitySession da MESMA atividade
  /// (mesmo território temático), usando o endpoint existente.
  Future<void> startConversation() async {
    final activityId = state.activityId;
    if (activityId == null) {
      state = state.copyWith(
        phase: ImmersionPhase.error,
        error: 'Atividade não disponível para a conversa.',
      );
      return;
    }

    state = state.copyWith(phase: ImmersionPhase.conversation);
    try {
      final res = await _api.post<Map<String, dynamic>>(
        '/activity-session',
        data: {'activityId': activityId},
      );
      final data = res.data ?? const <String, dynamic>{};
      final sessionId = data['sessionId'] as String?;
      if (sessionId == null || sessionId.isEmpty) {
        throw StateError('activity-session did not return a sessionId.');
      }
      state = state.copyWith(conversationSessionId: sessionId);
    } catch (e) {
      state = state.copyWith(
        phase: ImmersionPhase.error,
        error: e.toString(),
      );
    }
  }

  /// Envia a 2ª produção (conversa) com o Assessment existente:
  /// POST /runtime/:id/attempt + POST /runtime/:id/finish.
  Future<bool> submitAttemptAndFinish({
    required String transcript,
    required int durationMs,
    double? confidence,
  }) async {
    final sid = state.conversationSessionId;
    final topicId = state.topicId;
    if (sid == null || topicId == null) return false;

    state = state.copyWith(
      phase: ImmersionPhase.submitting,
      transcript: transcript,
    );

    try {
      await _api.post<Map<String, dynamic>>(
        '/runtime/$sid/attempt',
        data: {
          'sessionId': sid,
          'topicId': topicId,
          'transcript': transcript,
          'confidence': confidence ?? 1.0,
          'durationMs': durationMs,
        },
      );
      // Conclui a sessão da conversa (idempotente): limpa o resume e permite o
      // Assessment #2 do Summary seguir o fluxo existente.
      await _api.post<Map<String, dynamic>>('/runtime/$sid/finish');
      state = state.copyWith(phase: ImmersionPhase.ready);
      return true;
    } catch (e) {
      state = state.copyWith(
        phase: ImmersionPhase.error,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Nº máximo de turnos de conversa (ponte + 2 encadeamentos).
  static const int _maxConversationTurns = 3;

  /// Palavras de ruído/curtas que não carregam contexto conversacional útil
  /// (resultados comuns de STT parcial/ruído, ex.: "you", "a", "the", "ah").
  static const List<String> _noiseTurns = [
    'you', 'a', 'the', 'ah', 'uh', 'um', 'hmm', 'ok', 'okay', 'no', 'yes',
  ];

  /// V1.2 — envia a resposta do aluno e obtém a PRÓXIMA pergunta via
  /// POST /immersion/:id/turn (encadeamento contextual no backend).
  /// Consolida o turno no histórico e avança o balão da conversa.
  ///
  /// Se o texto for curto/ruído (STT parcial), NÃO criamos turno inútil nem
  /// bolha vazia: apenas reexibimos o prompt atual (sem avançar) para o aluno
  /// tentar de novo com fala real.
  Future<void> submitTurn(String text, {int durationMs = 0}) async {
    final sid = state.conversationSessionId;
    if (sid == null || state.conversationFinished) return;

    final normalized = text.trim();
    final isNoise = normalized.isEmpty ||
        normalized.split(RegExp(r'\s+')).length < 2 ||
        _noiseTurns.contains(normalized.toLowerCase());

    if (isNoise) {
      // Fala irreconhecível/curta: não avança, não grava bolha vazia — o
      // prompt atual permanece e o aluno grava de novo.
      state = state.copyWith(
        phase: ImmersionPhase.conversation,
        currentPrompt: state.currentPrompt,
        clearError: true,
      );
      return;
    }

    final prompt = state.currentPrompt ?? '';
    state = state.copyWith(phase: ImmersionPhase.submitting);

    var nextPrompt = _fallbackNextPrompt();
    var failed = false;
    try {
      final res = await _api.post<Map<String, dynamic>>(
        '/immersion/$sid/turn',
        data: {'text': normalized, 'turn': state.turnCount},
      );
      final data = res.data ?? const <String, dynamic>{};
      final serverPrompt = (data['prompt'] as String?)?.trim();
      if (serverPrompt != null && serverPrompt.isNotEmpty) {
        nextPrompt = serverPrompt;
      } else {
        failed = true;
      }
    } catch (e) {
      failed = true;
    }

    final turns = [
      ...state.conversationTurns,
      {'prompt': prompt, 'student': normalized},
    ];
    final turnCount = state.turnCount + 1;
    final finished = turnCount >= _maxConversationTurns;

    state = state.copyWith(
      phase: ImmersionPhase.conversation,
      conversationTurns: turns,
      currentPrompt: failed ? (_fallbackNextPrompt() ?? nextPrompt) : nextPrompt,
      turnCount: turnCount,
      conversationFinished: finished,
      conversationDurationMs: state.conversationDurationMs + durationMs,
      transcript: normalized,
      clearError: true,
    );
  }

  /// Próximo prompt de fallback pré-definido (usado se o turno falhar).
  String? _fallbackNextPrompt() {
    final index = state.turnCount + 1;
    if (index >= 1 && index < state.prompts.length) {
      return state.prompts[index];
    }
    return null;
  }

  /// Consolida toda a conversa numa única produção e envia ao Assessment
  /// existente (POST /runtime/:id/attempt + finish), preservando o fluxo.
  Future<bool> finishConversation() async {
    final allText =
        state.conversationTurns.map((t) => t['student']).join(' ').trim();
    if (allText.isEmpty) return false;
    return submitAttemptAndFinish(
      transcript: allText,
      durationMs: state.conversationDurationMs,
      confidence: 1.0,
    );
  }
}