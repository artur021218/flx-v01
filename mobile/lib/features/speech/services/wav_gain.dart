import 'dart:typed_data';

/// Largest linear gain applied when raising a quiet recording. Hard cap so a
/// very quiet (or nearly silent) capture is not blown into distortion/noise.
const double kMaxRecordingGain = 8.0;

/// Target peak after normalization, in the signed 16-bit [-1, 1] range.
const double kTargetRecordingPeak = 0.85;

/// Applies a safe linear gain to an in-memory mono PCM16 WAV so quiet
/// microphone captures play back at full scale. Returns the input instance
/// unchanged when the data is not a supported mono PCM16 WAV or is digital
/// silence (peak == 0) or already loud enough (raw gain <= 1).
///
/// Header assumptions match the app's WAV recording config: 44-byte header,
/// PCM (fmt = 1), mono, 16-bit little-endian samples.
Uint8List boostPcm16WavGain(
  Uint8List wav, {
  double targetPeak = kTargetRecordingPeak,
  double maxGain = kMaxRecordingGain,
}) {
  if (wav.length < 44) return wav;
  if (_ascii(wav, 0) != 'RIFF' ||
      _ascii(wav, 8) != 'WAVE' ||
      _ascii(wav, 12) != 'fmt ') {
    return wav;
  }

  final view = ByteData.sublistView(wav);
  if (view.getUint16(20, Endian.little) != 1) return wav; // PCM only
  if (view.getUint16(22, Endian.little) != 1) return wav; // mono only
  if (view.getUint16(34, Endian.little) != 16) return wav; // 16-bit only

  final dataSize = view.getUint32(40, Endian.little);
  if (dataSize == 0 || 44 + dataSize > wav.length) return wav;
  final sampleCount = dataSize ~/ 2;

  var peak = 0;
  for (var i = 0; i < sampleCount; i++) {
    final sample = view.getInt16(44 + i * 2, Endian.little);
    final amplitude = sample.abs();
    if (amplitude > peak) peak = amplitude;
  }
  if (peak == 0) return wav; // digital silence — nothing to boost

  final rawGain = targetPeak * 32767 / peak;
  final gain = rawGain < 1.0
      ? 1.0
      : (rawGain > maxGain ? maxGain : rawGain);
  if (gain == 1.0) return wav; // already loud enough

  final out = Uint8List.fromList(wav);
  final outView = ByteData.sublistView(out);
  for (var i = 0; i < sampleCount; i++) {
    final sample = view.getInt16(44 + i * 2, Endian.little);
    final scaled = (sample * gain).round().clamp(-32768, 32767);
    outView.setInt16(44 + i * 2, scaled, Endian.little);
  }
  return out;
}

String _ascii(Uint8List bytes, int offset) =>
    String.fromCharCodes(bytes.sublist(offset, offset + 4));