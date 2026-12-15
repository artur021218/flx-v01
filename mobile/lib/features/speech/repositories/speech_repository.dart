import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../models/speech_result.dart';
import '../services/player_service.dart';
import '../services/recorder_service.dart';
import '../services/speech_to_text_service.dart';

class SpeechRepository {
  SpeechRepository(
    this._apiClient,
    this._recorder,
    this._player,
    this._speechToText,
  );

  final ApiClient _apiClient;
  final RecorderService _recorder;
  final PlayerService _player;
  final SpeechToTextService _speechToText;

  Future<bool> hasPermission() {
    return _recorder.hasPermission();
  }

  Stream<double> amplitudeStream(Duration interval) {
    return _recorder
        .amplitudeStream(interval)
        .map(
          (amplitude) =>
              ((amplitude.current + 60) / 60).clamp(0.0, 1.0).toDouble(),
        );
  }

  Future<void> startRecording(String path) {
    return _recorder.start(path);
  }

  Future<String?> stopRecording() {
    return _recorder.stop();
  }

  Future<void> playRecording(String source) {
    return _player.play(source);
  }

  Future<void> stopPlayback() {
    return _player.stop();
  }

  // ===========================
  // Flutter Web (Speech API)
  // ===========================

  Future<void> startWebRecognition() async {
    final initialized = await _speechToText.initialize();

    if (!initialized) {
      throw Exception('Speech recognition is not available.');
    }

    await _speechToText.start();
  }

  Future<SpeechResult> stopWebRecognition() async {
    final text = await _speechToText.stop();

    // B2-70 — Flutter Web Speech API (debug/test screen): o plugin
    // `speech_to_text` expõe `SpeechRecognitionResult.confidence` REAL (0..1,
    // -1 quando indisponível) via `alternates`. Porém este caminho NÃO é usado
    // pelo runtime do gold path (que envia WAV ao Whisper — proxy 1.0 no
    // backend). Manter 1.0 aqui é coerente com o contrato SpeechResult e com o
    // PROXY_FIXED documentado; não representa note fonética real. Upgrade do
    // sinal de pronúncia é DEFERRED (engine fonética, pós-MVP).
    return SpeechResult(text: text, confidence: 1.0, duration: 0);
  }

  // ===========================
  // Android / iOS (Whisper)
  // ===========================

  Future<SpeechResult> transcribe(String audioPath) async {
    MultipartFile audio;

    if (kIsWeb) {
      debugPrint('WEB upload');

      final response = await Dio().get<List<int>>(
        audioPath,
        options: Options(responseType: ResponseType.bytes),
      );

      final bytes = Uint8List.fromList(response.data!);

      audio = MultipartFile.fromBytes(bytes, filename: 'speech.wav');
    } else {
      debugPrint('NATIVE upload');

      audio = await MultipartFile.fromFile(audioPath, filename: 'speech.wav');
    }

    final formData = FormData.fromMap({'audio': audio});

    final response = await _apiClient.post(
      '/speech/transcribe',
      data: formData,
    );

    return SpeechResult.fromJson(response.data as Map<String, dynamic>);
  }
}
