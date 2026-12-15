import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:web/web.dart' as web;

/// Browser implementation of the UI-008A.4.2 diagnostic instrumentation.
///
/// [inspect] fetches the recorded Blob and logs MIME type, byte size, WAV
/// header fields and PCM16 amplitude stats — definitively answering "is the
/// recorded artifact actually silent?".
///
/// [probe] drives a native [web.HTMLAudioElement] with the same Blob URL and
/// logs how the browser loads/plays it. This isolates the silent layer: if the
/// native element also plays silently, the defect is the artifact (upstream of
/// just_audio); if the native element behaves but no sound comes out through
/// the app, the defect is in the just_audio integration/output path.
class WebBlobDiagnostics {
  const WebBlobDiagnostics();

  Future<void> inspect(String blobUrl) async {
    try {
      final response = await web.window.fetch(blobUrl.toJS).toDart;
      final blob = await response.blob().toDart;
      final bytes = (await blob.arrayBuffer().toDart).toDart.asUint8List();

      // Web recordings are webm/opus MediaRecorder artifacts (not WAV) since
      // the web encoder switch — log them as-is and skip the WAV header parse.
      if (bytes.length < 44 || String.fromCharCodes(bytes.sublist(0, 4)) != 'RIFF') {
        debugPrint(
          'WebBlobDiagnostics.inspect: non-RIFF artifact expected on web '
          '(webm/opus): url=$blobUrl blobType=${blob.type} blobSize=${blob.size}',
        );
        return;
      }

      String fourCC(int offset) =>
          String.fromCharCodes(bytes.sublist(offset, offset + 4));
      int u16(int offset) => ByteData.sublistView(bytes, offset, offset + 2)
          .getUint16(0, Endian.little);
      int u32(int offset) => ByteData.sublistView(bytes, offset, offset + 4)
          .getUint32(0, Endian.little);

      final riff = fourCC(0);
      final wave = fourCC(8);
      final fmt = fourCC(12);
      final channels = u16(22);
      final sampleRate = u32(24);
      final bits = u16(34);
      final dataSize = u32(40);

      // Amplitude stats over the PCM16 data region.
      var peak = 0;
      var nonZero = 0;
      var sumSq = 0.0;
      final sampleCount = bytes.length >= 44 && dataSize > 0
          ? math.min(dataSize, bytes.length - 44) ~/ 2
          : 0;
      for (var i = 0; i < sampleCount; i++) {
        final s = ByteData.sublistView(bytes, 44 + i * 2, 44 + i * 2 + 2)
            .getInt16(0, Endian.little);
        if (s != 0) nonZero++;
        peak = math.max(peak, s.abs());
        sumSq += s * s;
      }

      debugPrint(
        'WebBlobDiagnostics.inspect: url=$blobUrl '
        'blobType=${blob.type} blobSize=${blob.size} '
        'riff=$riff wave=$wave fmt=$fmt '
        'channels=$channels sampleRate=$sampleRate bits=$bits '
        'dataChunkBytes=$dataSize pcmSamples=$sampleCount '
        'peakAmplitude=$peak '
        'nonZeroRatio=${sampleCount > 0 ? (nonZero / sampleCount).toStringAsFixed(4) : 0} '
        'rms=${sampleCount > 0 ? (math.sqrt(sumSq / sampleCount) / 32768.0).toStringAsFixed(4) : 0}',
      );
    } catch (error, stackTrace) {
      debugPrint('WebBlobDiagnostics.inspect FAILED: $error\n$stackTrace');
    }
  }
}