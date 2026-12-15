import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:math' show Random;

import 'package:dio/dio.dart' show DioException;
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugPrint, defaultTargetPlatform, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/route_guard.dart';
import '../../../core/api/api_client.dart';
import '../../../core/providers/core_providers.dart';
import '../../speech/repositories/speech_repository.dart';
import '../../speech/providers/speech_provider.dart';
import '../../speech/services/player_service.dart';
import '../../speech/services/web_recording_normalizer.dart';

enum RuntimeStatus {
  initializing,
  creatingSession, // POST /activity-session in progress
  loadingRuntime,
  loadingTopic,
  playingAudio,
  waitingStudent,
  recording,
  uploading,
  processing,
  topicFinished,
  changingTopic,
  activityCompleted,
  paused,
  offline,
  error,
}

enum AudioLifecycleState {
  audioLoading('AudioLoading'),
  audioStarted('AudioStarted'),
  audioPlaying('AudioPlaying'),
  audioCompleted('AudioCompleted'),
  audioError('AudioError');

  const AudioLifecycleState(this.label);

  final String label;
}

/// Generates a UUID v4 string using Dart's [Random.secure].
/// ponytail: stdlib-grade; upgrade to `uuid` package if RFC-4122 compliance
///           or Dart-web crypto seeding is ever strictly required.
String generateUuidV4() {
  final rng = Random.secure();
  final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
  // Set version (4) and variant (8..B) bits per RFC-4122 §4.4
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  String hex(int b) => b.toRadixString(16).padLeft(2, '0');
  final h = bytes.map(hex).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}'
      '-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}

/// Returns a stable platform label (e.g. `"web"`, `"android"`, `"ios"`,
/// `"macos"`, `"windows"`, `"linux"`, `"fuchsia"`).
String detectPlatformLabel() {
  if (kIsWeb) return 'web';
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return 'android';
    case TargetPlatform.iOS:
      return 'ios';
    case TargetPlatform.macOS:
      return 'macos';
    case TargetPlatform.windows:
      return 'windows';
    case TargetPlatform.linux:
      return 'linux';
    case TargetPlatform.fuchsia:
      return 'fuchsia';
  }
}

Map<String, dynamic> createAudioLifecycleLogEntry({
  required AudioLifecycleState state,
  required String topicId,
  required String audioUrl,
  required DateTime timestamp,
  int? durationMs,
  Object? error,
  StackTrace? stackTrace,
  // ── New observability fields ────────────────────────────────────────────
  String? sessionId,
  String? lessonId,
  int? attemptNumber,
  String? platform,
  String? browser,
  String? player,
  String? correlationId,
  int? playbackLatencyMs,
  int? audioSizeBytes,
  int? httpStatus,
}) {
  return {
    'event': 'AudioLifecycleStateChanged',
    'state': state.label,
    'topic_id': topicId,
    'audio_url': audioUrl,
    'timestamp': timestamp.toUtc().toIso8601String(),
    'duration_ms': durationMs,
    'error': error == null
        ? null
        : [
            error.toString(),
            if (stackTrace != null) stackTrace.toString(),
          ].join('\n'),
    // ── Observability enrichment fields (omitted when null) ───────────────
    'session_id': sessionId,
    'lesson_id': lessonId,
    'attempt_number': attemptNumber,
    'platform': platform,
    'browser': browser,
    'player': player,
    'correlation_id': correlationId,
    'playback_latency_ms': playbackLatencyMs,
    'audio_size_bytes': audioSizeBytes,
    'http_status': httpStatus,
  }..removeWhere((key, value) => value == null && key != 'error');
}

class RuntimeState {
  final RuntimeStatus status;
  final String? sessionId;
  final String? activityId;
  final List<Map<String, dynamic>> topics;
  final int currentTopicIndex;
  final int totalTopics;
  final String? currentTopicId;
  final String? currentPrompt;
  final String? transcript;
  final String? error;
  final bool isPaused;

  const RuntimeState({
    this.status = RuntimeStatus.initializing,
    this.sessionId,
    this.activityId,
    this.topics = const [],
    this.currentTopicIndex = 0,
    this.totalTopics = 0,
    this.currentTopicId,
    this.currentPrompt,
    this.transcript,
    this.error,
    this.isPaused = false,
  });

  RuntimeState copyWith({
    RuntimeStatus? status,
    String? sessionId,
    String? activityId,
    List<Map<String, dynamic>>? topics,
    int? currentTopicIndex,
    int? totalTopics,
    String? currentTopicId,
    String? currentPrompt,
    String? transcript,
    String? error,
    bool? isPaused,
    bool clearError = false,
  }) {
    return RuntimeState(
      status: status ?? this.status,
      sessionId: sessionId ?? this.sessionId,
      activityId: activityId ?? this.activityId,
      topics: topics ?? this.topics,
      currentTopicIndex: currentTopicIndex ?? this.currentTopicIndex,
      totalTopics: totalTopics ?? this.totalTopics,
      currentTopicId: currentTopicId ?? this.currentTopicId,
      currentPrompt: currentPrompt ?? this.currentPrompt,
      transcript: transcript ?? this.transcript,
      error: clearError ? null : error ?? this.error,
      isPaused: isPaused ?? this.isPaused,
    );
  }

  Map<String, dynamic>? get currentTopic =>
      currentTopicIndex < topics.length ? topics[currentTopicIndex] : null;

  double get progress => totalTopics > 0 ? currentTopicIndex / totalTopics : 0;
}

final runtimeProvider = StateNotifierProvider<RuntimeNotifier, RuntimeState>((
  ref,
) {
  return RuntimeNotifier(
    ref.read(apiClientProvider),
    ref.read(speechRepositoryProvider),
    ref.read(playerServiceProvider),
  );
});

/// Raw facts describing a just-completed student recording, emitted by
/// [RuntimeNotifier.recordingCompleted] for the *presentation* layer to build
/// its own model (e.g. `TemporaryRecording`).
///
/// Deliberately never stored in [RuntimeState] — audio paths are presentation
/// concerns and stay out of the runtime state machine.
typedef RecordingCompleted = ({String path, Duration duration});

/// Outcome of calling [RuntimeNotifier.startFromLesson]. The backend is the
/// authority for the Lesson→Activity resolution; the Mobile only maps the
/// result to a navigation/UI state. No fallback is ever invented locally.
enum StartLessonResult { started, contentPending, courseCompleted, error }

/// Typed error used by the pedagogical startup flow. Distinctively marks the
/// 409 cases the backend owns (`LESSON_CONTENT_PENDING`, `COURSE_COMPLETED`)
/// so the UI can react without reconstructing pedagogical rules.
class LessonStartException implements Exception {
  const LessonStartException({required this.code, required this.message});

  final String code;
  final String message;

  @override
  String toString() => 'LessonStartException($code): $message';
}

/// Reads the backend `code` from a 409 conflict response body so the caller
/// can distinguish pedaqogic outcomes from generic network/server errors.
String? _lessonStartErrorCode(DioException e) {
  if (e.response?.statusCode != 409) return null;
  final data = e.response?.data;
  if (data is Map) {
    final code = data['code'];
    if (code is String && code.isNotEmpty) return code;
  }
  if (data is String && data.isNotEmpty) {
    try {
      final decoded = jsonDecode(data);
      if (decoded is Map) {
        final code = decoded['code'];
        if (code is String && code.isNotEmpty) return code;
      }
    } catch (_) {
      // Non-JSON 409 body — unresolved code.
    }
  }
  return null;
}

class RuntimeNotifier extends StateNotifier<RuntimeState> {
  /// [speechRepo] and [player] are optional so test fakes can call
  /// super(_FakeApiClient()) without instantiating real platform plugins.
  RuntimeNotifier(this._api, [this._speechRepo, this._player])
    : super(const RuntimeState());

  final ApiClient _api;
  final SpeechRepository? _speechRepo;
  final PlayerService? _player;

  /// Set once per [startFromLesson] for enrichment logging.
  String? _lessonId;

  /// Monotonically-increasing attempt counter; incremented on each audio play.
  int _attemptNumber = 0;

  /// Emits one event per successfully-stopped recording so the presentation
  /// layer can build its own `TemporaryRecording` without [RuntimeState] ever
  /// carrying audio paths (see [RecordingCompleted]).
  final _recordingCompletedController =
      StreamController<RecordingCompleted>.broadcast();

  /// Measures wall-clock recording duration used by [recordingCompleted].
  Stopwatch? _recordingWatch;

  /// Fires once per `stopRecording()` with the captured audio artifact and its
  /// measured duration.
  Stream<RecordingCompleted> get recordingCompleted =>
      _recordingCompletedController.stream;

  /// Live elapsed capture duration while recording — the same Stopwatch used
  /// by [recordingCompleted] and the attempt's `durationMs`. Returns
  /// `Duration.zero` before the capture is active, so the UI can start the
  /// counter at 00:00 without a second source of truth.
  Duration get recordingElapsed => _recordingWatch?.elapsed ?? Duration.zero;

  void _logAudioLifecycle({
    required AudioLifecycleState lifecycleState,
    required String topicId,
    required String audioUrl,
    required Stopwatch stopwatch,
    String? correlationId,
    int? playbackLatencyMs,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final entry = createAudioLifecycleLogEntry(
      state: lifecycleState,
      topicId: topicId,
      audioUrl: audioUrl,
      timestamp: DateTime.now(),
      durationMs: stopwatch.elapsedMilliseconds,
      error: error,
      stackTrace: stackTrace,
      // ── Enrichment fields ──────────────────────────────────────────────
      sessionId: state.sessionId,
      lessonId: _lessonId,
      attemptNumber: _attemptNumber > 0 ? _attemptNumber : null,
      platform: detectPlatformLabel(),
      // browser is only resolvable via JS interop on web; null on native.
      // ponytail: inject via platform channel or JS interop if needed.
      browser: null,
      player: 'just_audio',
      correlationId: correlationId,
      playbackLatencyMs: playbackLatencyMs,
      // audioSizeBytes and httpStatus require HTTP response metadata not yet
      // surfaced by PlayerService — see Observability Gaps in RC-002A report.
      audioSizeBytes: null,
      httpStatus: null,
    );
    developer.log(
      jsonEncode(entry),
      name: 'RuntimeAudioLifecycle',
      error: error,
      stackTrace: stackTrace,
    );
  }

  void _logRuntimeError(String operation, Object error, StackTrace stackTrace) {
    developer.log(
      operation,
      name: 'RuntimeNotifier',
      error: error,
      stackTrace: stackTrace,
    );
  }

  Future<void> _playTopicAudio(String topicId, String audioUrl) async {
    // One UUID per playback sequence — ties all lifecycle events together.
    final correlationId = generateUuidV4();
    _attemptNumber++;

    final stopwatch = Stopwatch()..start();
    // Records the elapsed ms at the moment playback actually starts (latency).
    int? playbackLatencyMs;
    var errorEmitted = false;

    void logError(Object error, StackTrace stackTrace) {
      if (errorEmitted) return;
      errorEmitted = true;
      _logAudioLifecycle(
        lifecycleState: AudioLifecycleState.audioError,
        topicId: topicId,
        audioUrl: audioUrl,
        stopwatch: stopwatch,
        correlationId: correlationId,
        playbackLatencyMs: playbackLatencyMs,
        error: error,
        stackTrace: stackTrace,
      );
    }

    _logAudioLifecycle(
      lifecycleState: AudioLifecycleState.audioLoading,
      topicId: topicId,
      audioUrl: audioUrl,
      stopwatch: stopwatch,
      correlationId: correlationId,
    );

    try {
      final player = _player;
      if (player == null) {
        throw StateError('PlayerService is unavailable.');
      }
      await player.playObservable(
        audioUrl,
        onSourceInitialized: (_) => _logAudioLifecycle(
          lifecycleState: AudioLifecycleState.audioStarted,
          topicId: topicId,
          audioUrl: audioUrl,
          stopwatch: stopwatch,
          correlationId: correlationId,
        ),
        onPlaying: () {
          // Latency = time from loading start to first playing frame.
          playbackLatencyMs = stopwatch.elapsedMilliseconds;
          _logAudioLifecycle(
            lifecycleState: AudioLifecycleState.audioPlaying,
            topicId: topicId,
            audioUrl: audioUrl,
            stopwatch: stopwatch,
            correlationId: correlationId,
            playbackLatencyMs: playbackLatencyMs,
          );
        },
        onCompleted: () => _logAudioLifecycle(
          lifecycleState: AudioLifecycleState.audioCompleted,
          topicId: topicId,
          audioUrl: audioUrl,
          stopwatch: stopwatch,
          correlationId: correlationId,
          playbackLatencyMs: playbackLatencyMs,
        ),
        onError: logError,
      );
    } catch (error, stackTrace) {
      logError(error, stackTrace);
    } finally {
      stopwatch.stop();
    }
  }

  /// Correct startup sequence for the pedagogical journey:
  ///   1. POST /activity-session/for-lesson → backend resolves Lesson→Activity
  ///      authoritatively and returns {sessionId, activityId, lessonId}
  ///   2. GET /runtime/{sessionId} (delegated to loadSession)
  ///
  /// The Mobile NEVER scans GET /activities to pick an Activity for a Lesson
  /// and NEVER falls back to `activities.first`: the backend owns the choice.
  /// Returns [StartLessonResult] so callers (Home, Summary) can react to the
  /// pedagogical outcomes without reconstructing local rules.
  Future<StartLessonResult> startFromLesson(String lessonId) async {
    _lessonId = lessonId;
    _attemptNumber = 0; // reset attempt counter for new lesson
    state = state.copyWith(status: RuntimeStatus.creatingSession, clearError: true);

    try {
      final sessionRes = await _api.post<Map<String, dynamic>>(
        '/activity-session/for-lesson',
        data: {'lessonId': lessonId},
      );
      final data = sessionRes.data ?? const <String, dynamic>{};
      final sessionId = data['sessionId'] as String?;
      if (sessionId == null || sessionId.isEmpty) {
        throw const LessonStartException(
          code: 'NO_SESSION_ID',
          message: 'for-lesson did not return a sessionId.',
        );
      }

      // Load runtime with the real sessionId. Navigation happens on the
      // sessionId set by loadSession (Home/Summary listen on runtimeProvider).
      await loadSession(sessionId);
      return StartLessonResult.started;
    } on LessonStartException catch (e) {
      state = state.copyWith(status: RuntimeStatus.error, error: e.message);
      return switch (e.code) {
        'COURSE_COMPLETED' => StartLessonResult.courseCompleted,
        'LESSON_CONTENT_PENDING' => StartLessonResult.contentPending,
        _ => StartLessonResult.error,
      };
    } on DioException catch (e) {
      final code = _lessonStartErrorCode(e);
      if (code == 'COURSE_COMPLETED') {
        state = state.copyWith(status: RuntimeStatus.error, error: code);
        return StartLessonResult.courseCompleted;
      }
      if (code == 'LESSON_CONTENT_PENDING') {
        state = state.copyWith(status: RuntimeStatus.error, error: code);
        return StartLessonResult.contentPending;
      }
      _logRuntimeError(
        'Failed to start runtime from lesson $lessonId.',
        e,
        e.stackTrace,
      );
      state = state.copyWith(status: RuntimeStatus.error, error: e.toString());
      return StartLessonResult.error;
    } catch (error, stackTrace) {
      _logRuntimeError(
        'Failed to start runtime from lesson $lessonId.',
        error,
        stackTrace,
      );
      state = state.copyWith(
        status: RuntimeStatus.error,
        error: error.toString(),
      );
      return StartLessonResult.error;
    }
  }

  /// REINFORCE V1 — (re)inicia uma session para a MESMA Activity via
  /// `POST /activity-session` (mecanismo existente de criação por activityId).
  ///
  /// Usado SOMENTE quando o aluno toca explicitamente no CTA "Praticar
  /// novamente" do Summary REINFORCE. O Backend é a única autoridade: o Mobile
  /// NÃO recalcula thresholds — `activityId` vem pronto do `retryActivityId`
  /// do Summary. Nenhuma session é criada em load/rebuild/reentrada.
  ///
  /// A ActivityCompletion da tentativa anterior permanece intacta no backend.
  /// A navegação para o Runtime da nova session ocorre via o listener de
  /// `runtimeProvider` (sessionId setado ao final de [loadSession]).
  Future<bool> startActivity(String activityId) async {
    state = state.copyWith(status: RuntimeStatus.creatingSession, clearError: true);

    try {
      final sessionRes = await _api.post<Map<String, dynamic>>(
        '/activity-session',
        data: {'activityId': activityId},
      );
      final data = sessionRes.data ?? const <String, dynamic>{};
      final sessionId = data['sessionId'] as String?;
      if (sessionId == null || sessionId.isEmpty) {
        throw const LessonStartException(
          code: 'NO_SESSION_ID',
          message: 'activity-session create did not return a sessionId.',
        );
      }
      await loadSession(sessionId);
      return true;
    } catch (error, stackTrace) {
      _logRuntimeError(
        'Failed to start reinforce session for activity $activityId.',
        error,
        stackTrace,
      );
      state = state.copyWith(status: RuntimeStatus.error, error: error.toString());
      return false;
    }
  }

  Future<void> loadSession(String sessionId) async {
    state = state.copyWith(
      status: RuntimeStatus.loadingRuntime,
      sessionId: sessionId,
    );

    try {
      // Use the session runtime endpoint — returns ActivityTopic[] with audioUrl.
      final res = await _api.get<Map<String, dynamic>>('/runtime/$sessionId');
      final data = res.data!;
      final backendStatus = data['status'] as String?;
      final runtimeStatus = backendStatus == 'COMPLETED'
          ? RuntimeStatus.activityCompleted
          : RuntimeStatus.loadingTopic;

      final topics =
          ((data['topics'] ?? data['dialogues'] ?? <dynamic>[]) as List)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();

      final backendTopic = data['currentTopic'] as int?;
      final currentTopicIndex = backendTopic == null
          ? 0
          : (backendTopic - 1).clamp(0, topics.length).toInt();

      final backendPrompt =
          topics.length > currentTopicIndex
              ? topics[currentTopicIndex]['prompt'] as String?
              : null;
      // Runtime Conversacional Adaptativo V1: o backend devolve o `nextPrompt`
      // (follow-up contextual da fala anterior). Preferimos use-o quando existir;
      // caso contrário, o prompt original do ActivityTopic (turno 1 / autoridade).
      final adaptivePrompt = data['nextPrompt'] as String?;
      final currentPrompt = (adaptivePrompt != null && adaptivePrompt.isNotEmpty)
          ? adaptivePrompt
          : backendPrompt;

      state = state.copyWith(
        status: runtimeStatus,
        sessionId: data['sessionId'] as String? ?? state.sessionId,
        activityId: data['activityId'] as String? ?? state.activityId,
        topics: topics,
        totalTopics: data['totalTopics'] as int? ?? topics.length,
        currentTopicIndex: currentTopicIndex,
        currentTopicId: topics.length > currentTopicIndex
            ? topics[currentTopicIndex]['id'] as String
            : null,
        currentPrompt: currentPrompt,
      );

      if (runtimeStatus == RuntimeStatus.activityCompleted) {
        // Sessão já finalizada no backend: não deve ser tratada como retomável.
        // Invalida o resumeSessionId stale do RouteGuard para `/home` não ser
        // redirecionado de volta a este runtime concluído.
        routeGuard.clearResumeSession();
        return;
      }

      // ── Play topic audio; AudioPlayer.play() completes when audio ends ─
      final audioUrl = topics.length > currentTopicIndex
          ? topics[currentTopicIndex]['audioUrl'] as String?
          : null;
      state = state.copyWith(status: RuntimeStatus.playingAudio);
      final topicId = state.currentTopicId;
      if (audioUrl != null && topicId != null) {
        await _playTopicAudio(topicId, audioUrl);
      }
      state = state.copyWith(status: RuntimeStatus.waitingStudent);
    } catch (error, stackTrace) {
      _logRuntimeError(
        'Failed to load runtime session $sessionId.',
        error,
        stackTrace,
      );
      state = state.copyWith(
        status: RuntimeStatus.error,
        error: error.toString(),
      );
    }
  }

  Future<void> startRecording() async {
    state = state.copyWith(status: RuntimeStatus.recording);
    debugPrint('RuntimeNotifier.startRecording: T0 tap-record');
    final repo = _speechRepo;
    if (repo == null) return;
    // Web has no filesystem: use a URL-safe placeholder path.
    // On native the temp dir is obtained via path_provider; we use a known
    // in-app-cache path as a lightweight alternative without adding a dependency.
    // ponytail: replace with path_provider's getTemporaryDirectory() if stricter
    //           path control is needed on Android/iOS.
    final tempPath = kIsWeb ? 'flylang_speech.wav' : '/tmp/flylang_speech.wav';
    try {
      // On web this awaits getUserMedia (permission prompt) + AudioWorklet
      // setup, i.e. this is where T1→T4 happen inside record_web.
      debugPrint('RuntimeNotifier.startRecording: T1 requesting mic capture');
      await repo.startRecording(tempPath);
      // Start measuring ONLY once capture is verified active, so first-run
      // permission/stream startup latency is not baked into the recording
      // duration (previously a 7s capture could display as ~15s).
      _recordingWatch = Stopwatch()..start();
      debugPrint(
        'RuntimeNotifier.startRecording: T4 capture-ready stopwatch started',
      );
    } catch (error, stackTrace) {
      // No capture => no duration.
      _recordingWatch = null;
      _logRuntimeError(
        'Failed to start microphone recording.',
        error,
        stackTrace,
      );
      // Preserve the existing runtime behavior when a microphone is unavailable.
    }
  }

  /// Stops the recorder, transcribes the audio via POST /speech/transcribe,
  /// then submits the attempt to POST /runtime/attempt.
  Future<void> stopRecording() async {
    state = state.copyWith(status: RuntimeStatus.uploading);

    try {
      if (state.sessionId == null || state.currentTopicId == null) return;

      // ── 1. Stop recorder and get audio path ──────────────────────────────
      String transcript = '';
      double? confidence;
      final repo = _speechRepo;
      if (repo != null) {
        debugPrint('RuntimeNotifier.stopRecording: T7 tap-stop');
        final audioPath = await repo.stopRecording(); // T8: recorder stopped
        if (audioPath != null) {
          // Web-only: boost quiet microphone captures to a comfortable level.
          // The normalized Object URL is used for BOTH playback and upload.
          final artifactPath = kIsWeb
              ? await const WebRecordingNormalizer().normalize(audioPath)
              : audioPath;
          // ── 1b. Surface the captured artifact to the presentation layer ──
          // Raw facts only — RuntimeState stays free of audio paths; the
          // screen builds its own TemporaryRecording from this event.
          // T9: stop the watch → duration = real capture window (T8 − T6).
          _recordingWatch?.stop();
          final measuredDuration = _recordingWatch?.elapsed ?? Duration.zero;
          debugPrint(
            'RuntimeNotifier.stopRecording: T8 recorder stopped, '
            'measuredDuration=${measuredDuration.inMilliseconds}ms',
          );
          _recordingCompletedController.add((
            path: artifactPath,
            duration: measuredDuration,
          ));

          // ── 2. Upload WAV → backend returns transcript ──────────────────
          state = state.copyWith(status: RuntimeStatus.processing);
          final result = await repo.transcribe(artifactPath);
          transcript = result.text;
          confidence = result.confidence;
        }
      }

      state = state.copyWith(transcript: transcript);

      // ── 3. Submit attempt to backend ─────────────────────────────────────
      // Send the actually-measured capture duration (not a placeholder).
      final response = await _api.post<Map<String, dynamic>>(
        '/runtime/${state.sessionId}/attempt',
        data: {
          'sessionId': state.sessionId,
          'topicId': state.currentTopicId,
          'transcript': transcript,
          'confidence': confidence,
          'durationMs': _recordingWatch?.elapsed.inMilliseconds ?? 0,
        },
      );
      applyAttemptResponse(response.data!);
    } catch (error, stackTrace) {
      _logRuntimeError(
        'Failed to submit the current runtime attempt.',
        error,
        stackTrace,
      );
      state = state.copyWith(
        status: RuntimeStatus.error,
        error: error.toString(),
      );
    }
  }

  /// Applies backend attempt response. Completion is accepted only from the
  /// explicit backend status; no local topic or attempt calculation occurs.
  void applyAttemptResponse(Map<String, dynamic> data) {
    final backendStatus = data['status'] as String?;
    final completed = backendStatus == 'COMPLETED';
    if (completed) {
      // Backend confirmou a conclusão desta execução. Invalida o
      // resumeSessionId stale para que `/home` não reentre no runtime já
      // finalizado (loop Home → runtime COMPLETED → assessment).
      routeGuard.clearResumeSession();
    }
    state = state.copyWith(
      status: completed
          ? RuntimeStatus.activityCompleted
          : RuntimeStatus.topicFinished,
      sessionId: data['sessionId'] as String? ?? state.sessionId,
      activityId: data['activityId'] as String? ?? state.activityId,
    );
  }

  /// Returns to the initial ready-to-record UI (mic button). The recorder is
  /// NOT started here — the student explicitly taps GRAVAR to begin a new
  /// capture, and taps again to finish (clear, explicit two-step flow).
  void resetRecordingFlow() {
    state = state.copyWith(
      status: RuntimeStatus.waitingStudent,
      transcript: null,
    );
  }

  Future<void> deleteRecording() async {
    resetRecordingFlow();
  }

  Future<void> nextTopic() async {
    final sessionId = state.sessionId;
    if (sessionId == null) return;

    // Backend owns topic progression and completion. Reloading runtime obtains
    // authoritative currentTopic/status without local counter decisions.
    await loadSession(sessionId);
  }

  void togglePause() {
    state = state.copyWith(
      isPaused: !state.isPaused,
      status: state.isPaused
          ? RuntimeStatus.paused
          : RuntimeStatus.waitingStudent,
    );
  }

  void retry() {
    state = state.copyWith(
      status: RuntimeStatus.waitingStudent,
      clearError: true,
    );
  }

  @override
  void dispose() {
    _recordingCompletedController.close();
    super.dispose();
  }
}
