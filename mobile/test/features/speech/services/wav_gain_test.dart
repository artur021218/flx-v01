/// Focused unit tests for the recording loudness normalization used on web
/// (UI-008A.4.2): quiet microphone captures are boosted safely, while loud,
/// silent or unsupported inputs pass through untouched.
library;

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/features/speech/services/wav_gain.dart';

/// Builds a 44-byte-header mono PCM16 WAV with [samples] at [sampleRate] Hz,
/// mirroring the app's recording config (PCM, 1 channel, 16-bit LE).
Uint8List _buildWav(List<int> samples, {int sampleRate = 16000}) {
  final dataLen = samples.length * 2;
  final wav = Uint8List(44 + dataLen);
  final view = ByteData.sublistView(wav);
  void fourCC(int offset, String tag) {
    for (var i = 0; i < tag.length; i++) {
      view.setUint8(offset + i, tag.codeUnitAt(i));
    }
  }

  fourCC(0, 'RIFF');
  view.setUint32(4, 36 + dataLen, Endian.little);
  fourCC(8, 'WAVE');
  fourCC(12, 'fmt ');
  view.setUint32(16, 16, Endian.little);
  view.setUint16(20, 1, Endian.little);
  view.setUint16(22, 1, Endian.little);
  view.setUint32(24, sampleRate, Endian.little);
  view.setUint32(28, sampleRate * 2, Endian.little);
  view.setUint16(32, 2, Endian.little);
  view.setUint16(34, 16, Endian.little);
  fourCC(36, 'data');
  view.setUint32(40, dataLen, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    view.setInt16(44 + i * 2, samples[i], Endian.little);
  }
  return wav;
}

int _peak(Uint8List wav) {
  if (wav.length < 44) return 0;
  final view = ByteData.sublistView(wav);
  final dataSize = view.getUint32(40, Endian.little);
  var peak = 0;
  for (var i = 0; i < dataSize ~/ 2; i++) {
    final sample = view.getInt16(44 + i * 2, Endian.little);
    final amplitude = sample.abs();
    if (amplitude > peak) peak = amplitude;
  }
  return peak;
}

void main() {
  group('boostPcm16WavGain (UI-008A.4.2 loudness)', () {
    test('boosts a quiet but non-silent recording up to the target peak', () {
      final quiet = _buildWav([1000, -800, 500, 0, -1000, 900, 600, -700]);
      final out = boostPcm16WavGain(quiet);

      expect(identical(out, quiet), isFalse);
      expect(out.length, quiet.length);
      expect(_peak(out), greaterThan(_peak(quiet)));
      expect(
        _peak(out),
        lessThanOrEqualTo(kTargetRecordingPeak * 32767),
      );
    });

    test('keeps an already-loud recording unchanged (no clipping)', () {
      final loud = _buildWav([30000, -30000, 15000, -15000]);
      final out = boostPcm16WavGain(loud);
      expect(identical(out, loud), isTrue);
    });

    test('keeps digital silence unchanged (nothing to boost)', () {
      final silence = _buildWav(List.filled(200, 0));
      final out = boostPcm16WavGain(silence);
      expect(identical(out, silence), isTrue);
    });

    test('never produces samples outside the signed 16-bit range', () {
      final tiny = _buildWav([1, -1, 3, -3, 2, -2, 1, -1]);
      final out = boostPcm16WavGain(tiny);
      final view = ByteData.sublistView(out);
      for (var i = 0; i < (out.length - 44) ~/ 2; i++) {
        final sample = view.getInt16(44 + i * 2, Endian.little);
        expect(sample.abs(), lessThanOrEqualTo(32767));
      }
      expect(_peak(out), greaterThan(10));
    });

    test('returns malformed / non-WAV input unchanged', () {
      final garbage = Uint8List.fromList(List.filled(100, 42));
      expect(identical(boostPcm16WavGain(garbage), garbage), isTrue);
      final tiny = Uint8List(10);
      expect(identical(boostPcm16WavGain(tiny), tiny), isTrue);
    });
  });
}