import 'dart:js_interop';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:web/web.dart' as web;

import 'wav_gain.dart';

/// Browser implementation: boosts quiet microphone captures so they play back
/// at a comfortable level. Fetches the recorded WAV, normalizes the PCM16
/// samples in memory, and returns a fresh Object URL (the old one is revoked).
/// Falls back to the original URL on any failure.
class WebRecordingNormalizer {
  const WebRecordingNormalizer();

  Future<String> normalize(String blobUrl) async {
    try {
      final response = await web.window.fetch(blobUrl.toJS).toDart;
      final blob = await response.blob().toDart;
      final bytes = (await blob.arrayBuffer().toDart).toDart.asUint8List();

      final boosted = boostPcm16WavGain(bytes);
      if (identical(boosted, bytes)) return blobUrl; // nothing to boost

      final newBlob = web.Blob(
        <JSUint8Array>[boosted.toJS].toJS,
        web.BlobPropertyBag(type: 'audio/wav'),
      );
      web.URL.revokeObjectURL(blobUrl);
      final boostedUrl = web.URL.createObjectURL(newBlob);
      debugPrint(
        'WebRecordingNormalizer: boosted $blobUrl -> $boostedUrl '
        '(${bytes.length} -> ${boosted.length} bytes)',
      );
      return boostedUrl;
    } catch (error, stackTrace) {
      // Playback/transcription continue with the original artifact.
      debugPrint('WebRecordingNormalizer failed: $error\n$stackTrace');
      return blobUrl;
    }
  }
}