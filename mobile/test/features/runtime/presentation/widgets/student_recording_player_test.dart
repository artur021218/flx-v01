import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';

import 'package:mobile/core/audio/audio_player_service.dart';
import 'package:mobile/features/runtime/presentation/models/temporary_recording.dart';
import 'package:mobile/features/runtime/widgets/student_recording_player.dart';

/// In-memory [AudioPlayerService] fake — no platform audio channels involved.
class _FakeAudioPlayerService extends AudioPlayerService {
  final _stateController = StreamController<PlayerState>.broadcast();
  final _positionController = StreamController<Duration>.broadcast();

  int loadFileCalls = 0;
  int resumeCalls = 0;
  int pauseCalls = 0;
  int seekCalls = 0;
  bool disposed = false;

  @override
  Stream<PlayerState> get playerStateStream => _stateController.stream;

  @override
  Stream<Duration> get positionStream => _positionController.stream;

  @override
  Future<Duration?> loadFile(String path) async {
    loadFileCalls++;
    return Duration.zero;
  }

  void emitPlaying(bool playing) {
    _stateController.add(
      PlayerState(playing, ProcessingState.ready),
    );
  }

  @override
  Future<void> resume() async {
    resumeCalls++;
    emitPlaying(true);
  }

  @override
  Future<void> pause() async {
    pauseCalls++;
    emitPlaying(false);
  }

  @override
  Future<void> seek(Duration position) async {
    seekCalls++;
    _positionController.add(position);
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await _stateController.close();
    await _positionController.close();
  }
}

final _recording = TemporaryRecording(
  path: '/tmp/flylang_speech.wav',
  duration: const Duration(seconds: 5),
  createdAt: DateTime(2026, 1, 2, 3, 4, 5),
);

Widget _wrap({required StudentRecordingPlayer player}) {
  return MaterialApp(home: Scaffold(body: player));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('renders recording info (duration + createdAt)', (tester) async {
    final fake = _FakeAudioPlayerService();
    await tester.pumpWidget(
      _wrap(
        player: StudentRecordingPlayer(
          recording: _recording,
          onDelete: () {},
          onRecordAgain: () {},
          player: fake,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Your Recording'), findsOneWidget);
    // Duration (0:05) and createdAt (02/01 03:04) rendered in the subtitle.
    expect(find.text('0:05 · 02/01 03:04'), findsOneWidget);
    // The recording path was preloaded through the audio service.
    expect(fake.loadFileCalls, 1);
  });

  testWidgets('displays the recorded duration', (tester) async {
    final fake = _FakeAudioPlayerService();
    await tester.pumpWidget(
      _wrap(
        player: StudentRecordingPlayer(
          recording: _recording,
          onDelete: () {},
          onRecordAgain: () {},
          player: fake,
        ),
      ),
    );
    await tester.pump();

    // Position / total duration label.
    expect(find.text('0:00 / 0:05'), findsOneWidget);
  });

  testWidgets('play control toggles playback state', (tester) async {
    final fake = _FakeAudioPlayerService();
    await tester.pumpWidget(
      _wrap(
        player: StudentRecordingPlayer(
          recording: _recording,
          onDelete: () {},
          onRecordAgain: () {},
          player: fake,
        ),
      ),
    );
    await tester.pump();

    // Starts paused: play button is visible.
    expect(find.byIcon(Icons.play_circle_filled), findsOneWidget);

    // Tap play -> fake emits playing=true -> icon switches to pause.
    await tester.tap(find.byIcon(Icons.play_circle_filled));
    await tester.pump();
    expect(fake.resumeCalls, 1);
    expect(find.byIcon(Icons.pause_circle_filled), findsOneWidget);

    // Tap pause -> fake emits playing=false -> icon switches back to play.
    await tester.tap(find.byIcon(Icons.pause_circle_filled));
    await tester.pump();
    expect(fake.pauseCalls, 1);
    expect(find.byIcon(Icons.play_circle_filled), findsOneWidget);
  });

  testWidgets('dragging the slider seeks the player', (tester) async {
    final fake = _FakeAudioPlayerService();
    await tester.pumpWidget(
      _wrap(
        player: StudentRecordingPlayer(
          recording: _recording,
          onDelete: () {},
          onRecordAgain: () {},
          player: fake,
        ),
      ),
    );
    await tester.pump();

    await tester.drag(find.byType(Slider), const Offset(80, 0));
    await tester.pump();

    expect(fake.seekCalls, greaterThan(0));
  });

  testWidgets('onDelete and onRecordAgain invoke parent callbacks', (
    tester,
  ) async {
    var deleted = false;
    var recordedAgain = false;
    await tester.pumpWidget(
      _wrap(
        player: StudentRecordingPlayer(
          recording: _recording,
          onDelete: () => deleted = true,
          onRecordAgain: () => recordedAgain = true,
          player: _FakeAudioPlayerService(),
        ),
      ),
    );

    await tester.tap(find.text('Delete'));
    await tester.pump();
    expect(deleted, isTrue);

    await tester.tap(find.text('Record Again'));
    await tester.pump();
    expect(recordedAgain, isTrue);
  });

  testWidgets('disposes audio resources cleanly', (tester) async {
    final fake = _FakeAudioPlayerService();
    await tester.pumpWidget(
      _wrap(
        player: StudentRecordingPlayer(
          recording: _recording,
          onDelete: () {},
          onRecordAgain: () {},
          player: fake,
        ),
      ),
    );
    await tester.pump();

    // Replacing the widget tree disposes the player widget.
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.pump();

    expect(fake.disposed, isTrue);
    expect(tester.takeException(), isNull);
  });
}