import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';

import '../repositories/speech_repository.dart';
import '../services/player_service.dart';
import '../services/recorder_service.dart';
import '../services/speech_to_text_service.dart';

final recorderServiceProvider = Provider<RecorderService>((ref) {
  return RecorderService();
});

final playerServiceProvider = Provider<PlayerService>((ref) {
  return PlayerService();
});

final speechToTextServiceProvider = Provider<SpeechToTextService>((ref) {
  return SpeechToTextService();
});

final speechRepositoryProvider = Provider<SpeechRepository>((ref) {
  return SpeechRepository(
    ref.read(apiClientProvider),
    ref.read(recorderServiceProvider),
    ref.read(playerServiceProvider),
    ref.read(speechToTextServiceProvider),
  );
});
