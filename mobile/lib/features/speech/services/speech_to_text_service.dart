import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

class SpeechToTextService {
  final SpeechToText _speech = SpeechToText();

  Completer<String>? _completer;

  String _recognizedText = '';

  Future<bool> initialize() async {
    return _speech.initialize(
      debugLogging: true,
      onStatus: (status) {
        debugPrint('STATUS: $status');
      },
      onError: (error) {
        debugPrint('ERROR: ${error.errorMsg}');

        if (_completer != null && !_completer!.isCompleted) {
          _completer!.completeError(error.errorMsg);
        }
      },
    );
  }

  Future<void> start() async {
    _recognizedText = '';

    _completer = Completer<String>();

    await _speech.listen(
      onResult: (result) {
        _recognizedText = result.recognizedWords;

        debugPrint('RESULT: $_recognizedText');
      },
      listenOptions: SpeechListenOptions(
        partialResults: true,
        listenMode: ListenMode.confirmation,
      ),
    );
  }

  Future<String> stop() async {
    await _speech.stop();

    return _recognizedText;
  }

  bool get isListening => _speech.isListening;
}
