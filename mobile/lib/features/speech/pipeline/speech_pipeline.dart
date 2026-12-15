import '../models/speech_result.dart';
import '../repositories/speech_repository.dart';

class SpeechPipeline {
  SpeechPipeline(this._repository);

  final SpeechRepository _repository;

  Future<SpeechResult> transcribe(String audioPath) {
    return _repository.transcribe(audioPath);
  }
}
