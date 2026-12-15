import '../models/recorded_audio.dart';
import 'speech_source.dart';

class NativeSpeechSource implements SpeechSource {
  @override
  Future<void> start() {
    throw UnimplementedError();
  }

  @override
  Future<RecordedAudio> stop() {
    throw UnimplementedError();
  }
}
