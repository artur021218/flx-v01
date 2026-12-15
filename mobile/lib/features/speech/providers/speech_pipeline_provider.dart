import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../pipeline/speech_pipeline.dart';
import 'speech_provider.dart';

final speechPipelineProvider = Provider<SpeechPipeline>((ref) {
  return SpeechPipeline(ref.read(speechRepositoryProvider));
});
