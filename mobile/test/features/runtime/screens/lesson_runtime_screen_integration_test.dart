/// UI-008A.4 — StudentRecordingPlayer integrated into the runtime recording flow.
///
/// Screen-level verification of the presentation-layer recording lifecycle:
///   waitingStudent → record → topicFinished (player) → Record Again / Delete
///   restore the recording UI. RuntimeState never carries audio paths; the
///   TemporaryRecording is local presentation state built from the notifier's
///   recordingCompleted events.
///
/// Run: flutter test test/features/runtime/screens/lesson_runtime_screen_integration_test.dart
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/learning/models/current_lesson.dart';
import 'package:mobile/features/learning/providers/course_provider.dart';
import 'package:mobile/features/learning/repositories/course_repository.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';
import 'package:mobile/features/runtime/screens/lesson_runtime_screen.dart';
import 'package:mobile/features/runtime/widgets/recording_area.dart';
import 'package:mobile/features/runtime/widgets/student_recording_player.dart';

// ── Fakes ────────────────────────────────────────────────────────────────────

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

class _FakeCourseRepository extends CourseRepository {
  _FakeCourseRepository({required this.lesson}) : super(_FakeApiClient());

  final CurrentLesson lesson;

  @override
  Future<CurrentLesson> getCurrentLesson() async => lesson;
}

/// RuntimeNotifier fake that simulates the recording lifecycle deterministically:
/// emits recordingCompleted events and transitions RuntimeState exactly like
/// the production notifier would after a successful stopRecording().
class _FakeRuntimeNotifier extends RuntimeNotifier {
  _FakeRuntimeNotifier(RuntimeState initial) : super(_FakeApiClient()) {
    state = initial;
  }

  final _completedController = StreamController<RecordingCompleted>.broadcast();

  @override
  Stream<RecordingCompleted> get recordingCompleted =>
      _completedController.stream;

  @override
  Future<StartLessonResult> startFromLesson(String lessonId) async =>
      StartLessonResult.started;
  @override
  Future<void> loadSession(String sessionId) async {}
  @override
  Future<void> nextTopic() async {}

  @override
  Future<void> startRecording() async {
    state = state.copyWith(status: RuntimeStatus.recording);
  }

  @override
  Future<void> stopRecording() async {
    _completedController.add((
      path: '/tmp/flylang_speech.wav',
      duration: const Duration(seconds: 5),
    ));
    state = state.copyWith(
      status: RuntimeStatus.topicFinished,
      transcript: 'Hello, my name is Ana.',
    );
  }

  /// Simulates the production `nextTopic()` landing on the last topic.
  void completeActivity() {
    state = state.copyWith(
      status: RuntimeStatus.activityCompleted,
      sessionId: 's1',
    );
  }
}

// ── Helpers ──────────────────────────────────────────────────────────────────

final _currentLesson = const CurrentLesson(
  lessonId: 'lesson-xyz',
  title: 'Greetings',
  unitNumber: 1,
  lessonNumber: 2,
  courseCode: 'en-a1',
);

Widget _wrap(RuntimeNotifier notifier) {
  return ProviderScope(
    overrides: [
      runtimeProvider.overrideWith((ref) => notifier),
      courseRepositoryProvider.overrideWithValue(
        _FakeCourseRepository(lesson: _currentLesson),
      ),
    ],
    child: const MaterialApp(home: LessonRuntimeScreen(sessionId: 's1')),
  );
}

RuntimeState _waitingState() => const RuntimeState().copyWith(
  status: RuntimeStatus.waitingStudent,
  totalTopics: 1,
  currentTopicIndex: 0,
  topics: [
    {'id': 'topic-1', 'prompt': 'Say hello', 'audioUrl': null},
  ],
  currentTopicId: 'topic-1',
  currentPrompt: 'Say hello',
);

/// Records and stops a topic through the real UI (the FAB toggles mic → stop),
/// landing in topicFinished with the StudentRecordingPlayer visible.
Future<void> _recordAndStop(WidgetTester tester) async {
  _setPhoneViewport(tester);
  await tester.tap(find.byType(FloatingActionButton));
  await tester.pump();
  expect(find.text('Recording...'), findsOneWidget);
  await tester.tap(find.byType(FloatingActionButton));
  await tester.pumpAndSettle();
}

/// The topic-finished stack (prompt + recording player + feedback + transcript)
/// is taller than flutter_test's default 800×600 window; use a phone-sized
/// viewport so layout assertions run without overflow.
void _setPhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('UI-008A.4 recording integration', () {
    testWidgets('recording UI appears initially (no TemporaryRecording yet)', (
      tester,
    ) async {
      _setPhoneViewport(tester);
      final notifier = _FakeRuntimeNotifier(_waitingState());
      await tester.pumpWidget(_wrap(notifier));
      await tester.pump();

      expect(find.byType(RecordingArea), findsOneWidget);
      expect(find.text('Tap to speak'), findsOneWidget);
      expect(find.byType(StudentRecordingPlayer), findsNothing);
    });

    testWidgets('stopping a recording shows StudentRecordingPlayer', (
      tester,
    ) async {
      final notifier = _FakeRuntimeNotifier(_waitingState());
      await tester.pumpWidget(_wrap(notifier));
      await tester.pump();

      await _recordAndStop(tester);

      // TemporaryRecording present → player rendered with the recording info.
      expect(find.byType(StudentRecordingPlayer), findsOneWidget);
      expect(find.text('Your Recording'), findsOneWidget);
      expect(find.text('0:00 / 0:05'), findsOneWidget);
      expect(find.text('Record Again'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets(
      'Record Again clears the player and restores the recording UI',
      (tester) async {
        final notifier = _FakeRuntimeNotifier(_waitingState());
        await tester.pumpWidget(_wrap(notifier));
        await tester.pump();

        await _recordAndStop(tester);
        expect(find.byType(StudentRecordingPlayer), findsOneWidget);

        await tester.tap(find.text('Record Again'));
        await tester.pumpAndSettle();

        expect(find.byType(StudentRecordingPlayer), findsNothing);
        // Back to the ready-to-record state: the mic GRAVAR button is shown and
        // the recorder is NOT auto-started (explicit two-step flow).
        expect(find.byType(RecordingArea), findsOneWidget);
        expect(find.text('Tap to speak'), findsOneWidget);
        expect(find.text('Recording...'), findsNothing);
      },
    );

    testWidgets('Delete removes the player and resets to the recording UI', (
      tester,
    ) async {
      final notifier = _FakeRuntimeNotifier(_waitingState());
      await tester.pumpWidget(_wrap(notifier));
      await tester.pump();

      await _recordAndStop(tester);
      expect(find.byType(StudentRecordingPlayer), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.byType(StudentRecordingPlayer), findsNothing);
      // deleteRecording() → ready-to-record state, transcript reset.
      expect(find.byType(RecordingArea), findsOneWidget);
      expect(find.text('Tap to speak'), findsOneWidget);
    });

    testWidgets('backend completion navigates to assessment', (tester) async {
      final notifier = _FakeRuntimeNotifier(
        _waitingState().copyWith(sessionId: 's1', totalTopics: 1),
      );

      final router = GoRouter(
        initialLocation: '/runtime/s1',
        routes: [
          GoRoute(
            path: '/runtime/:sid',
            builder: (context, state) =>
                const LessonRuntimeScreen(sessionId: 's1'),
          ),
          GoRoute(
            path: '/assessment/:sessionId',
            builder: (context, state) => Scaffold(
              body: Text('Assessment ${state.pathParameters['sessionId']}'),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            runtimeProvider.overrideWith((ref) => notifier),
            courseRepositoryProvider.overrideWithValue(
              _FakeCourseRepository(lesson: _currentLesson),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();

      notifier.completeActivity();
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/assessment/s1');
      expect(find.text('Assessment s1'), findsOneWidget);
    });
  });
}
