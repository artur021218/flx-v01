import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';

void main() {
  group('audio lifecycle log contract', () {
    test('exposes every certification state label', () {
      expect(AudioLifecycleState.values.map((state) => state.label), [
        'AudioLoading',
        'AudioStarted',
        'AudioPlaying',
        'AudioCompleted',
        'AudioError',
      ]);
    });

    test('serializes structured context and nullable fields', () {
      final entry = createAudioLifecycleLogEntry(
        state: AudioLifecycleState.audioCompleted,
        topicId: 'topic-1',
        audioUrl: 'https://example.test/topic-1.mp3',
        timestamp: DateTime.parse('2026-08-07T12:00:00+01:00'),
        durationMs: 1500,
      );

      expect(entry, {
        'event': 'AudioLifecycleStateChanged',
        'state': 'AudioCompleted',
        'topic_id': 'topic-1',
        'audio_url': 'https://example.test/topic-1.mp3',
        'timestamp': '2026-08-07T11:00:00.000Z',
        'duration_ms': 1500,
        'error': null,
      });
    });

    test('includes exception and stack trace in AudioError', () {
      final entry = createAudioLifecycleLogEntry(
        state: AudioLifecycleState.audioError,
        topicId: 'topic-2',
        audioUrl: 'https://example.test/topic-2.mp3',
        timestamp: DateTime.utc(2026, 8, 7, 12),
        durationMs: 12,
        error: StateError('Autoplay blocked'),
        stackTrace: StackTrace.fromString('player_service.dart:42'),
      );

      expect(entry['error'], contains('Bad state: Autoplay blocked'));
      expect(entry['error'], contains('player_service.dart:42'));
    });
  });

  // ── RC-002A: new observability enrichment fields ────────────────────────
  group('audio lifecycle log enrichment fields (RC-002A)', () {
    test('emits all new fields when provided', () {
      final entry = createAudioLifecycleLogEntry(
        state: AudioLifecycleState.audioPlaying,
        topicId: 'topic-3',
        audioUrl: 'https://cdn.example.test/topic-3.mp3',
        timestamp: DateTime.utc(2026, 8, 7, 12),
        durationMs: 800,
        sessionId: 'sess-abc-123',
        lessonId: 'lesson-42',
        attemptNumber: 2,
        platform: 'android',
        browser: null,
        player: 'just_audio',
        correlationId: 'aaaaaaaa-bbbb-4ccc-8ddd-eeeeeeeeeeee',
        playbackLatencyMs: 312,
        audioSizeBytes: 204800,
        httpStatus: 200,
      );

      expect(entry['session_id'], 'sess-abc-123');
      expect(entry['lesson_id'], 'lesson-42');
      expect(entry['topic_id'], 'topic-3'); // existing field preserved
      expect(entry['attempt_number'], 2);
      expect(entry['platform'], 'android');
      expect(entry.containsKey('browser'), isFalse); // null → omitted
      expect(entry['player'], 'just_audio');
      expect(entry['correlation_id'], 'aaaaaaaa-bbbb-4ccc-8ddd-eeeeeeeeeeee');
      expect(entry['playback_latency_ms'], 312);
      expect(entry['audio_size_bytes'], 204800);
      expect(entry['http_status'], 200);
      // Core fields still present
      expect(entry['event'], 'AudioLifecycleStateChanged');
      expect(entry['state'], 'AudioPlaying');
      expect(entry['error'], isNull);
    });

    test('omits optional enrichment fields when null', () {
      final entry = createAudioLifecycleLogEntry(
        state: AudioLifecycleState.audioLoading,
        topicId: 'topic-4',
        audioUrl: 'https://cdn.example.test/topic-4.mp3',
        timestamp: DateTime.utc(2026, 8, 7, 13),
      );

      // Newly-added optional keys must not appear when not provided.
      for (final key in const [
        'session_id',
        'lesson_id',
        'attempt_number',
        'platform',
        'browser',
        'player',
        'correlation_id',
        'playback_latency_ms',
        'audio_size_bytes',
        'http_status',
      ]) {
        expect(entry.containsKey(key), isFalse,
            reason: '"$key" should be absent when not supplied');
      }
    });

    test('generateUuidV4 returns a valid v4 UUID format', () {
      final uuid = generateUuidV4();
      // RFC-4122: 8-4-4-4-12 hex chars separated by hyphens
      final uuidRegex = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      );
      expect(uuidRegex.hasMatch(uuid), isTrue,
          reason: 'Expected a v4 UUID, got: $uuid');
    });

    test('generateUuidV4 produces unique values', () {
      final ids = List.generate(200, (_) => generateUuidV4()).toSet();
      expect(ids.length, 200);
    });
  });
}
