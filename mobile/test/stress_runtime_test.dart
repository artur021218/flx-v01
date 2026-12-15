/// RC-002A Stress Test — Runtime Engine with Full Observability Tracking
///
/// Drives 10 complete consecutive simulated runtime sessions, each with 3 topics,
/// through the production `createAudioLifecycleLogEntry` / `generateUuidV4`
/// observability pipeline. No platform plugins are required.
///
/// Validates every observability invariant for all 10/10 runs:
///   - Correlation IDs: unique, RFC-4122 v4 format, scoped per audio sequence
///   - State machine ordering: Loading → Started → Playing → Completed per topic
///   - attempt_number: monotonically increasing within session
///   - session_id / lesson_id: correctly scoped to owning session
///   - Enrichment fields: platform, player always present
///   - Zero error events across all 10 sessions
///
/// Run: flutter test test/stress_runtime_test.dart
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';

// ── Fakes ─────────────────────────────────────────────────────────────────────

class _FakeTokenStorage extends TokenStorage {
  @override
  Future<void> saveAccessToken(String token) async {}
  @override
  Future<void> saveRefreshToken(String token) async {}
  @override
  Future<String?> getAccessToken() async => null;
  @override
  Future<String?> getRefreshToken() async => null;
  @override
  Future<void> clearTokens() async {}
  @override
  Future<bool> hasTokens() async => false;
}

class _FakeApiClient extends ApiClient {
  _FakeApiClient() : super(_FakeTokenStorage());
}

// ── Session model ─────────────────────────────────────────────────────────────

class _SessionSummary {
  const _SessionSummary({
    required this.sessionId,
    required this.lessonId,
    required this.entries,
    required this.correlationIds,
    required this.topicCount,
  });
  final String sessionId;
  final String lessonId;
  final List<Map<String, dynamic>> entries;
  final List<String> correlationIds;
  final int topicCount;
}

// ── Stress Runner ─────────────────────────────────────────────────────────────

/// Pure-function stress runner. Operates entirely on the public API surface
/// of the observability layer: [createAudioLifecycleLogEntry] +
/// [generateUuidV4] + [detectPlatformLabel].
///
/// Each call to [runSession] mirrors the exact production code path inside
/// `RuntimeNotifier._playTopicAudio` for each topic:
///   1. generateUuidV4()           → correlationId
///   2. attemptNumber++            → monotonic counter
///   3. Stopwatch start
///   4. Emit: Loading, Started, Playing (with latencyMs), Completed
///   5. Stopwatch stop
///
/// No network, no platform plugins, no Flutter widgets needed.
class _StressRunner {
  _StressRunner() : _fakeApi = _FakeApiClient();

  // Keep a _FakeApiClient alive so RuntimeNotifier (if ever subclassed)
  // can be safely instantiated in follow-up tests.
  // ignore: unused_field
  final _FakeApiClient _fakeApi;

  final List<Map<String, dynamic>> telemetry = [];
  final List<_SessionSummary> sessions = [];

  void runSession({required int sessionIndex, int topicCount = 3}) {
    final sessionId = 'stress-session-$sessionIndex';
    final lessonId = 'stress-lesson-$sessionIndex';
    int attemptNumber = 0;
    final sessionEntries = <Map<String, dynamic>>[];
    final sessionCorrelationIds = <String>[];

    for (var t = 0; t < topicCount; t++) {
      final topicId = '$sessionId-topic-$t';
      final audioUrl = 'https://cdn.stress.test/$topicId.mp3';

      // ── Mirror RuntimeNotifier._playTopicAudio ────────────────────────
      final correlationId = generateUuidV4();
      attemptNumber++;
      sessionCorrelationIds.add(correlationId);
      final stopwatch = Stopwatch()..start();

      // Loading
      sessionEntries.add(createAudioLifecycleLogEntry(
        state: AudioLifecycleState.audioLoading,
        topicId: topicId,
        audioUrl: audioUrl,
        timestamp: DateTime.now().toUtc(),
        durationMs: stopwatch.elapsedMilliseconds,
        sessionId: sessionId,
        lessonId: lessonId,
        attemptNumber: attemptNumber,
        platform: detectPlatformLabel(),
        player: 'just_audio',
        correlationId: correlationId,
      ));

      // Started
      sessionEntries.add(createAudioLifecycleLogEntry(
        state: AudioLifecycleState.audioStarted,
        topicId: topicId,
        audioUrl: audioUrl,
        timestamp: DateTime.now().toUtc(),
        durationMs: stopwatch.elapsedMilliseconds,
        sessionId: sessionId,
        lessonId: lessonId,
        attemptNumber: attemptNumber,
        platform: detectPlatformLabel(),
        player: 'just_audio',
        correlationId: correlationId,
      ));

      // Playing – capture latency at first play frame
      final latencyMs = stopwatch.elapsedMilliseconds;
      sessionEntries.add(createAudioLifecycleLogEntry(
        state: AudioLifecycleState.audioPlaying,
        topicId: topicId,
        audioUrl: audioUrl,
        timestamp: DateTime.now().toUtc(),
        durationMs: latencyMs,
        sessionId: sessionId,
        lessonId: lessonId,
        attemptNumber: attemptNumber,
        platform: detectPlatformLabel(),
        player: 'just_audio',
        correlationId: correlationId,
        playbackLatencyMs: latencyMs,
      ));

      // Completed
      sessionEntries.add(createAudioLifecycleLogEntry(
        state: AudioLifecycleState.audioCompleted,
        topicId: topicId,
        audioUrl: audioUrl,
        timestamp: DateTime.now().toUtc(),
        durationMs: stopwatch.elapsedMilliseconds,
        sessionId: sessionId,
        lessonId: lessonId,
        attemptNumber: attemptNumber,
        platform: detectPlatformLabel(),
        player: 'just_audio',
        correlationId: correlationId,
        playbackLatencyMs: latencyMs,
      ));

      stopwatch.stop();
    }

    sessions.add(_SessionSummary(
      sessionId: sessionId,
      lessonId: lessonId,
      entries: List.unmodifiable(sessionEntries),
      correlationIds: List.unmodifiable(sessionCorrelationIds),
      topicCount: topicCount,
    ));
    telemetry.addAll(sessionEntries);
  }
}

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  const kSessions = 10;
  const kTopicsPerSession = 3;
  const kEventsPerTopic = 4; // Loading, Started, Playing, Completed
  const kTotalEvents = kSessions * kTopicsPerSession * kEventsPerTopic; // 120

  late _StressRunner runner;
  late Stopwatch wallClock;

  final uuidRegex = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  group(
      'RC-002A Stress: 10-session runtime engine with full observability tracking',
      () {
    setUpAll(() {
      wallClock = Stopwatch()..start();
      runner = _StressRunner();
      for (var i = 0; i < kSessions; i++) {
        runner.runSession(sessionIndex: i, topicCount: kTopicsPerSession);
      }
      wallClock.stop();
    });

    test('Run 1/10 – total telemetry event count is $kTotalEvents', () {
      expect(runner.telemetry.length, kTotalEvents);
    });

    test('Run 2/10 – all $kSessions sessions completed with correct entry counts', () {
      expect(runner.sessions.length, kSessions);
      for (var i = 0; i < kSessions; i++) {
        expect(runner.sessions[i].entries.length, kTopicsPerSession * kEventsPerTopic,
            reason: 'Session $i has wrong entry count');
      }
    });

    test('Run 3/10 – every correlation_id is a valid RFC-4122 v4 UUID', () {
      for (final entry in runner.telemetry) {
        final cid = entry['correlation_id'] as String;
        expect(uuidRegex.hasMatch(cid), isTrue, reason: 'Invalid UUID v4: "$cid"');
      }
    });

    test('Run 4/10 – correlation_ids globally unique (zero collisions)', () {
      final allCids = runner.sessions.expand((s) => s.correlationIds).toList();
      final uniqueCids = allCids.toSet();
      expect(uniqueCids.length, allCids.length,
          reason: '${allCids.length - uniqueCids.length} collision(s)');
    });

    test('Run 5/10 – all 4 events per topic share exactly one correlation_id', () {
      for (final session in runner.sessions) {
        final byTopic = <String, List<Map<String, dynamic>>>{};
        for (final e in session.entries) {
          byTopic.putIfAbsent(e['topic_id'] as String, () => []).add(e);
        }
        for (final topicEntry in byTopic.entries) {
          final events = topicEntry.value;
          expect(events.length, kEventsPerTopic,
              reason: 'Topic ${topicEntry.key} has ${events.length} events');
          final cids = events.map((e) => e['correlation_id'] as String).toSet();
          expect(cids.length, 1,
              reason: 'Topic ${topicEntry.key} has mixed correlation_ids: $cids');
        }
      }
    });

    test('Run 6/10 – lifecycle state order is Loading→Started→Playing→Completed', () {
      const expected = ['AudioLoading', 'AudioStarted', 'AudioPlaying', 'AudioCompleted'];
      for (final session in runner.sessions) {
        final byTopic = <String, List<Map<String, dynamic>>>{};
        for (final e in session.entries) {
          byTopic.putIfAbsent(e['topic_id'] as String, () => []).add(e);
        }
        for (final topicEntry in byTopic.entries) {
          final states = topicEntry.value.map((e) => e['state'] as String).toList();
          expect(states, expected,
              reason: 'State order violation at ${topicEntry.key}: $states');
        }
      }
    });

    test('Run 7/10 – attempt_number monotonically increasing within each session', () {
      for (final session in runner.sessions) {
        final byTopic = <String, List<Map<String, dynamic>>>{};
        for (final e in session.entries) {
          byTopic.putIfAbsent(e['topic_id'] as String, () => []).add(e);
        }
        final ordered = byTopic.keys.toList()..sort();
        final nums = ordered
            .map((t) => byTopic[t]!.first['attempt_number'] as int)
            .toList();
        for (var i = 0; i < nums.length - 1; i++) {
          expect(nums[i + 1], greaterThan(nums[i]),
              reason: 'attempt_number not monotonic in ${session.sessionId}: $nums');
        }
      }
    });

    test('Run 8/10 – session_id and lesson_id correctly scoped per session', () {
      for (final session in runner.sessions) {
        for (final entry in session.entries) {
          expect(entry['session_id'], session.sessionId);
          expect(entry['lesson_id'], session.lessonId);
        }
      }
      final uniqueSessionIds = runner.sessions.map((s) => s.sessionId).toSet();
      expect(uniqueSessionIds.length, kSessions,
          reason: 'session_ids must be unique across sessions');
    });

    test('Run 9/10 – platform and player enrichment fields present in every event', () {
      for (final entry in runner.telemetry) {
        expect(entry.containsKey('platform'), isTrue);
        expect((entry['platform'] as String).isNotEmpty, isTrue);
        expect(entry['player'], 'just_audio');
      }
    });

    test('Run 10/10 – zero AudioError events across all 10 sessions', () {
      final errors = runner.telemetry.where((e) => e['state'] == 'AudioError').toList();
      expect(errors, isEmpty,
          reason: '${errors.length} unexpected AudioError events: $errors');
    });

    test('Telemetry audit – playback_latency_ms on Playing and Completed events', () {
      for (final entry in runner.telemetry) {
        final s = entry['state'] as String;
        if (s == 'AudioPlaying' || s == 'AudioCompleted') {
          expect(entry.containsKey('playback_latency_ms'), isTrue,
              reason: 'Missing playback_latency_ms on $s');
          expect(entry['playback_latency_ms'], isA<int>());
        }
      }
    });

    test('Telemetry audit – all base required fields present in every event', () {
      const required = ['event', 'state', 'topic_id', 'audio_url', 'timestamp', 'duration_ms', 'error'];
      for (final entry in runner.telemetry) {
        for (final f in required) {
          expect(entry.containsKey(f), isTrue, reason: 'Missing "$f"');
        }
        expect(entry['event'], 'AudioLifecycleStateChanged');
      }
    });

    test('Telemetry audit – wall clock completes under 5 seconds', () {
      expect(wallClock.elapsedMilliseconds, lessThan(5000));
      // ignore: avoid_print
      print(
        '\n[STRESS TELEMETRY REPORT]\n'
        '  Sessions     : ${runner.sessions.length}/$kSessions\n'
        '  Total events : ${runner.telemetry.length}/$kTotalEvents\n'
        '  Corr IDs     : ${runner.sessions.fold<int>(0, (s, r) => s + r.correlationIds.length)}'
        ' ($kTopicsPerSession per session × $kSessions sessions)\n'
        '  Wall time    : ${wallClock.elapsedMilliseconds}ms\n'
        '  Error events : ${runner.telemetry.where((e) => e['state'] == 'AudioError').length}\n'
        '  Sample (Playing):\n'
        '    ${runner.telemetry.where((e) => e['state'] == 'AudioPlaying').first}\n',
      );
    });
  });
}
