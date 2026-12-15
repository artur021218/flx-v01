import '../models/recorded_audio.dart';

abstract class SpeechSource {
  Future<RecordedAudio> stop();

  Future<void> start();
}
