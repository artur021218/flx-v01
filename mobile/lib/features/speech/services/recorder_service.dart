import 'package:record/record.dart';

class RecorderService {
  final AudioRecorder _recorder = AudioRecorder();

  Future<bool> hasPermission() {
    return _recorder.hasPermission();
  }

  Future<void> start(String path) async {
    // WAV PCM16 16kHz mono on every platform. On web the captured WAV is
    // post-processed for loudness (see WebRecordingNormalizer); record_web
    // encodes synchronously into the browser, and Chrome is also env-reminded
    // to use the CORRECT (non-virtual) microphone when several are present.
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
      ),
      path: path,
    );
  }

  Stream<Amplitude> amplitudeStream(Duration interval) {
    return _recorder.onAmplitudeChanged(interval);
  }

  Future<String?> stop() async {
    return _recorder.stop();
  }

  Future<void> dispose() async {
    await _recorder.dispose();
  }
}
