/// Focused unit tests for the non-platform-specific logic inside
/// [AudioPlayerService] — Web artifact resolution and lazy lifecycle.
/// Platform-touching calls (just_audio channels) are deliberately not
/// exercised here; widget tests inject a fake service for those.
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/core/audio/audio_player_service.dart';

void main() {
  group('AudioPlayerService Web artifact resolution (UI-008A.4.1)', () {
    test('isBlobObjectUrl detects browser Blob Object URLs', () {
      expect(
        isBlobObjectUrl(
          'blob:http://localhost:53953/'
          '6b1f2a3c-4d5e-4f60-8a9b-0c1d2e3f4a5b',
        ),
        isTrue,
      );
      expect(isBlobObjectUrl('blob:https://flylang.app/rec-1'), isTrue);
    });

    test('isBlobObjectUrl rejects filesystem and placeholder paths', () {
      expect(isBlobObjectUrl('/tmp/flylang_speech.wav'), isFalse);
      expect(isBlobObjectUrl('flylang_speech.wav'), isFalse);
    });

    test('isBlobObjectUrl rejects regular http(s) media URLs', () {
      expect(
        isBlobObjectUrl('https://cdn.example.test/topic-1.mp3'),
        isFalse,
      );
      expect(
        isBlobObjectUrl('http://localhost:8080/audio/speech.wav'),
        isFalse,
      );
    });

    test('dispose is a safe no-op before any player is initialized', () async {
      final service = AudioPlayerService();
      // Must not touch platform channels nor throw (lazy init lifecycle).
      await service.dispose();
    });

    test('dispose may be called multiple times without errors', () async {
      final service = AudioPlayerService();
      await service.dispose();
      await service.dispose();
    });
  });
}