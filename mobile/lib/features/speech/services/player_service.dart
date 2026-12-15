import 'dart:async';

// ignore_for_file: experimental_member_use
// API do just_audio para fontes em memória é marcada como experimental; o uso
// no PlayerService (apenas para reproduzir bytes da Immersion) é intencional.

import 'package:just_audio/just_audio.dart';

import 'package:flutter/foundation.dart' show Uint8List;

typedef AudioSourceInitializedCallback = void Function(Duration? duration);
typedef AudioPlaybackErrorCallback =
    void Function(Object error, StackTrace stackTrace);

class PlayerService {
  final AudioPlayer _player = AudioPlayer();

  Future<void> play(String source) async {
    await _player.setUrl(source);
    await _player.play();
  }

  /// Reproduz áudio a partir de bytes (ex.: narração da Immersion baixada via
  /// ApiClient autenticado). Reutiliza a MESMA instância de player; o just_audio
  /// converte a fonte em memória para data URI (web) ou proxy local (nativo).
  Future<void> playBytes(Uint8List bytes) async {
    await _player.setAudioSource(_MemoryStreamAudioSource(bytes));
    await _player.play();
  }

  Future<void> playObservable(
    String source, {
    required AudioSourceInitializedCallback onSourceInitialized,
    required void Function() onPlaying,
    required void Function() onCompleted,
    required AudioPlaybackErrorCallback onError,
  }) async {
    var playingEmitted = false;
    var completedEmitted = false;
    final subscription = _player.playerStateStream.listen((playerState) {
      if (playerState.playing && !playingEmitted) {
        playingEmitted = true;
        onPlaying();
      }
      if (playerState.processingState == ProcessingState.completed &&
          !completedEmitted) {
        completedEmitted = true;
        onCompleted();
      }
    }, onError: onError);

    try {
      final duration = await _player.setUrl(source);
      onSourceInitialized(duration);
      await _player.play();
    } finally {
      await subscription.cancel();
    }
  }

  Future<void> stop() async {
    await _player.stop();
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
/// Fonte de áudio em memória (bytes) para o just_audio. Implementa
/// [StreamAudioSource] — o player converte para data URI (web) ou proxy
/// local (nativo), sem criar arquivo temporário nem storage.
class _MemoryStreamAudioSource extends StreamAudioSource {
  _MemoryStreamAudioSource(this.bytes);

  final Uint8List bytes;

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    final from = start ?? 0;
    final to = end ?? bytes.length;
    final chunk = bytes.sublist(
      from.clamp(0, bytes.length),
      to.clamp(0, bytes.length),
    );
    return StreamAudioResponse(
      rangeRequestsSupported: true,
      sourceLength: bytes.length,
      contentLength: chunk.length,
      offset: from,
      contentType: 'audio/mpeg',
      stream: Stream.value(chunk),
    );
  }
}
