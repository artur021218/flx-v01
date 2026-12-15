import 'dart:async';

import 'package:flutter/foundation.dart'
    show debugPrint, kIsWeb, visibleForTesting;
import 'package:just_audio/just_audio.dart';

import 'web_blob_diagnostics.dart';

/// True when [path] is a browser Blob Object URL (e.g. `blob:http://…`).
///
/// The Web recorder exposes the captured WAV as an in-memory Object URL rather
/// than a filesystem path, so it must be resolved through the browser and
/// never handed to `setFilePath` (see [AudioPlayerService.loadFile]).
@visibleForTesting
bool isBlobObjectUrl(String path) => path.startsWith('blob:');

/// Thin wrapper around just_audio's [AudioPlayer] that centralizes audio
/// playback behind a single, swappable service (tests substitute a fake).
class AudioPlayerService {
  AudioPlayer? _player;

  /// UI-008A.4.2 web diagnostic instrumentation (no-op outside web).
  static const WebBlobDiagnostics _webDiagnostics = WebBlobDiagnostics();

  AudioPlayer get _audioPlayer => _player ??= AudioPlayer();

  /// Stream of playback state changes (playing / paused / completed).
  Stream<PlayerState> get playerStateStream => _audioPlayer.playerStateStream;

  /// Stream of current playback positions.
  Stream<Duration> get positionStream => _audioPlayer.positionStream;

  /// Loads a recorded artifact for playback, returning its duration.
  ///
  /// On Web the recorder produces a Blob Object URL (`blob:…`) backed by
  /// in-memory bytes — there is no file on disk, so `setFilePath` can never
  /// load it (the source fails, Play produces no audio, and the position stays
  /// at 0:00). `setUrl` hands the URL to the browser's `<audio>` element,
  /// which resolves Blob URLs natively and feeds position/duration updates
  /// back to [positionStream] / [playerStateStream].
  Future<Duration?> loadFile(String path) async {
    final useUrl = kIsWeb || isBlobObjectUrl(path);
    debugPrint('AudioPlayerService.loadFile(path=$path) → setUrl=$useUrl');
    try {
      final duration = useUrl
          ? await _audioPlayer.setUrl(path)
          : await _audioPlayer.setFilePath(path);
      if (useUrl) {
        // UI-008A.4.2 diagnostics (web only, never throws): capture the Blob's
        // facts + probe native browser playback to attribute silent output.
        unawaited(_runWebDiagnostics(path));
      }
      debugPrint(
        'AudioPlayerService.loadFile OK: path=$path, duration=$duration, '
        'playing=${_audioPlayer.playerState.playing}, '
        'processing=${_audioPlayer.playerState.processingState}',
      );
      return duration;
    } catch (error, stackTrace) {
      debugPrint(
        'AudioPlayerService.loadFile FAILED: path=$path, setUrl=$useUrl, '
        '$error\n$stackTrace',
      );
      rethrow;
    }
  }

  /// Plays a remote URL (waits until it has loaded).
  Future<void> play(String url) async {
    debugPrint('AudioPlayerService.play(url=$url)');
    try {
      await _audioPlayer.setUrl(url);
      await _audioPlayer.play();
      debugPrint('AudioPlayerService.play OK: playing=${_audioPlayer.playing}');
    } catch (error, stackTrace) {
      debugPrint(
        'AudioPlayerService.play FAILED(url=$url): $error\n$stackTrace',
      );
      rethrow;
    }
  }

  Future<void> pause() => _runLogged('pause', () => _audioPlayer.pause());

  Future<void> resume() => _runLogged('resume', () => _audioPlayer.play());

  Future<void> seek(Duration position) =>
      _runLogged('seek($position)', () => _audioPlayer.seek(position));

  Future<void> stop() => _runLogged('stop', () => _audioPlayer.stop());

  Future<void> setSpeed(double speed) =>
      _runLogged('setSpeed($speed)', () => _audioPlayer.setSpeed(speed));

  Future<void> dispose() async {
    debugPrint('AudioPlayerService.dispose');
    await _player?.dispose();
    _player = null;
  }

  /// Runs [call] while capturing success/failure for the operations log.
  Future<void> _runLogged(String op, Future<void> Function() call) async {
    try {
      await call();
      debugPrint('AudioPlayerService.$op OK');
    } catch (error, stackTrace) {
      debugPrint('AudioPlayerService.$op FAILED: $error\n$stackTrace');
      rethrow;
    }
  }

  /// Logs recorded-artifact facts (passive; never plays audio).
  Future<void> _runWebDiagnostics(String blobUrl) async {
    await _webDiagnostics.inspect(blobUrl);
  }
}
