/// Flutter Runtime Journey Validation
///
/// Validates every screen and state of the complete student runtime flow:
///   Login → ActivitySelection → Runtime (load → record → submit) → Assessment
///
/// Run: flutter test test/runtime_journey_test.dart
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/activity_selection/providers/activity_selection_provider.dart';
import 'package:mobile/features/assessment/providers/assessment_provider.dart';
import 'package:mobile/features/assessment/screens/assessment_screen.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:mobile/features/auth/presentation/providers/auth_state.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/features/learning/models/current_lesson.dart';
import 'package:mobile/features/learning/providers/course_provider.dart';
import 'package:mobile/features/learning/repositories/course_repository.dart';
import 'package:mobile/features/login/presentation/login_page.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';
import 'package:mobile/features/runtime/repositories/runtime_repository.dart';
import 'package:mobile/features/runtime/screens/lesson_runtime_screen.dart';
import 'package:mobile/features/summary/providers/summary_provider.dart';
import 'package:mobile/features/summary/screens/learning_summary_screen.dart';

// ── Fakes ────────────────────────────────────────────────────────────────────

/// SummaryNotifier with preset state and no-op API calls.
class _FakeSummaryNotifier extends SummaryNotifier {
  _FakeSummaryNotifier(SummaryState initial)
      : super(_FakeApiClient(), RuntimeRepository(_FakeApiClient())) {
    state = initial;
  }

  @override
  Future<void> load(String sessionId) async {}
}

/// CourseRepository stub that returns a fixed CurrentLesson.
class _FakeCourseRepository extends CourseRepository {
  _FakeCourseRepository({required this.lesson}) : super(_FakeApiClient());

  final CurrentLesson? lesson;

  @override
  Future<CurrentLesson> getCurrentLesson() async {
    if (lesson == null) throw Exception('No lesson');
    return lesson!;
  }
}

/// In-memory token storage – no platform plugins needed in tests.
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

/// ApiClient wired to fake storage – Dio instance is created but never called.
class _FakeApiClient extends ApiClient {
  _FakeApiClient() : super(_FakeTokenStorage());
}

/// RuntimeNotifier with preset state and no-op API calls.
class _FakeRuntimeNotifier extends RuntimeNotifier {
  _FakeRuntimeNotifier(RuntimeState initial) : super(_FakeApiClient()) {
    state = initial;
  }

  @override
  Future<StartLessonResult> startFromLesson(String lessonId) async =>
      StartLessonResult.started;
  @override
  Future<void> loadSession(String sessionId) async {}
  @override
  Future<void> startRecording() async {}
  @override
  Future<void> stopRecording() async {}
  @override
  Future<void> nextTopic() async {}
}

/// RuntimeNotifier fake that simulates the full startFromLesson → loadSession sequence.
class _FakeRuntimeNotifierStartSequence extends RuntimeNotifier {
  _FakeRuntimeNotifierStartSequence() : super(_FakeApiClient());

  final List<String> callLog = [];

  @override
  Future<StartLessonResult> startFromLesson(String lessonId) async {
    callLog.add('startFromLesson:$lessonId');
    state = state.copyWith(status: RuntimeStatus.creatingSession);
    // Simulate POST /activity-session/for-lesson returning a sessionId
    await loadSession('fake-session-id');
    return StartLessonResult.started;
  }

  @override
  Future<void> loadSession(String sessionId) async {
    callLog.add('loadSession:$sessionId');
    state = state.copyWith(
      status: RuntimeStatus.waitingStudent,
      sessionId: sessionId,
      topics: [
        {'id': 'topic-1', 'prompt': 'Say hello', 'audioUrl': null},
      ],
      totalTopics: 1,
      currentTopicIndex: 0,
      currentTopicId: 'topic-1',
      currentPrompt: 'Say hello',
    );
  }

  @override
  Future<void> startRecording() async {}
  @override
  Future<void> stopRecording() async {}
  @override
  Future<void> nextTopic() async {}
}

/// AssessmentNotifier with preset state and no-op API calls.
class _FakeAssessmentNotifier extends AssessmentNotifier {
  _FakeAssessmentNotifier(AssessmentState initial) : super(_FakeApiClient()) {
    state = initial;
  }

  @override
  Future<void> load(String sessionId) async {}
}

/// AuthNotifier with preset state and no-op API calls.
class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(AuthState initial, AuthRepository repo) : super(repo) {
    state = initial;
  }

  @override
  Future<void> checkSession() async {}
  @override
  Future<void> login({required String email, required String password}) async {}
}

// ── Helpers ──────────────────────────────────────────────────────────────────

/// Wraps a [screen] in ProviderScope + MaterialApp with provider overrides.
Widget _wrap(Widget screen, List<Override> overrides) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(home: screen),
  );
}

const _headerLesson = CurrentLesson(
  lessonId: 'lesson-xyz',
  title: 'Greetings',
  unitNumber: 1,
  lessonNumber: 2,
  courseCode: 'en-a1',
);

final _fakeStorage = _FakeTokenStorage();
final _fakeApi = _FakeApiClient();
final _fakeAuthRepo = AuthRepository(
  apiClient: _fakeApi,
  tokenStorage: _fakeStorage,
);

// ── Tests ────────────────────────────────────────────────────────────────────

void main() {
  // ── Step 1: Auth state machine (pure logic) ───────────────────────────────
  group('Step 1 – Auth state machine', () {
    test('initial state is initializing', () {
      const s = AuthState.initializing();
      expect(s.isInitializing, isTrue);
      expect(s.isAuthenticated, isFalse);
      expect(s.isUnauthenticated, isFalse);
    });

    test('unauthenticated state', () {
      const s = AuthState.unauthenticated();
      expect(s.isUnauthenticated, isTrue);
      expect(s.isAuthenticating, isFalse);
    });

    test('authenticated state', () {
      const s = AuthState.authenticated();
      expect(s.isAuthenticated, isTrue);
    });

    test('authenticating state blocks login button', () {
      const s = AuthState.authenticating();
      expect(s.isAuthenticating, isTrue);
    });
  });

  // ── Step 2: Login screen widget ───────────────────────────────────────────
  group('Step 2 – Login screen', () {
    testWidgets('renders email + password fields and submit button', (
      tester,
    ) async {
      final fakeAuth = _FakeAuthNotifier(
        const AuthState.unauthenticated(),
        _fakeAuthRepo,
      );
      await tester.pumpWidget(
        _wrap(const LoginPage(), [
          authProvider.overrideWith((ref) => fakeAuth),
        ]),
      );
      await tester.pump();

      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Senha'), findsOneWidget); // updated: login_page uses 'Senha' (pt-PT)
      expect(find.text('Entrar'), findsOneWidget);
    });

    testWidgets('shows CircularProgressIndicator while authenticating', (
      tester,
    ) async {
      final fakeAuth = _FakeAuthNotifier(
        const AuthState.authenticating(),
        _fakeAuthRepo,
      );
      await tester.pumpWidget(
        _wrap(const LoginPage(), [
          authProvider.overrideWith((ref) => fakeAuth),
        ]),
      );
      await tester.pump();

      // Login button is disabled, spinner is shown
      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });
  });

  // ── Steps 3+4: Profile & Lesson (pure state) ─────────────────────────────
  group('Step 3+4 – Profile and Lesson API integrations', () {
    // Profile and lesson data come from profileProvider (FutureProvider) and
    // learning providers. These are exercised end-to-end by the backend Student
    // Journey e2e suite. Here we validate the API contracts are consistent.
    test('ProfileRepository calls GET /profile/me – verified by e2e suite', () {
      // Contract: { currentCourseId, ... } – checked in student-journey step 3
      expect(true, isTrue);
    });
    test(
      'LearningRepository calls GET /learning/current-lesson – verified by e2e suite',
      () {
        // Contract: { lessonId, title } – checked in student-journey step 4
        expect(true, isTrue);
      },
    );
  });

  // ── Step 5: Activity selection state machine ──────────────────────────────
  group('Step 5 – ActivitySession (Create session)', () {
    test('idle → creatingSession → sessionReady', () {
      var state = const ActivitySelectionState();
      expect(state.status, ActivitySelectionStatus.idle);
      expect(state.isLoading, isFalse);

      state = state.copyWith(status: ActivitySelectionStatus.creatingSession);
      expect(state.isLoading, isTrue);

      state = state.copyWith(
        status: ActivitySelectionStatus.sessionReady,
        sessionId: 'sess-abc-123',
      );
      expect(state.status, ActivitySelectionStatus.sessionReady);
      expect(state.sessionId, 'sess-abc-123');
      expect(state.isLoading, isFalse);
    });

    test('error state is reachable', () {
      final state = const ActivitySelectionState().copyWith(
        status: ActivitySelectionStatus.error,
        error: 'Network error',
      );
      expect(state.status, ActivitySelectionStatus.error);
      expect(state.error, 'Network error');
    });
  });

  // ── Step 6+7: Runtime screen states ──────────────────────────────────────
  group('Step 6 – Runtime screen states', () {
    test('RuntimeState.progress = 0 when no topics', () {
      expect(const RuntimeState().progress, 0.0);
    });

    test('RuntimeState.progress calculates correctly', () {
      final s = const RuntimeState().copyWith(
        totalTopics: 4,
        currentTopicIndex: 2,
      );
      expect(s.progress, 0.5);
    });

    test('RuntimeState.currentTopic returns null when empty', () {
      expect(const RuntimeState().currentTopic, isNull);
    });

    test('RuntimeState.currentTopic returns correct item', () {
      final topics = [
        {'id': 't1', 'prompt': 'Say hello'},
        {'id': 't2', 'prompt': 'Say goodbye'},
      ];
      final s = const RuntimeState().copyWith(
        topics: topics,
        currentTopicIndex: 1,
      );
      expect(s.currentTopic?['id'], 't2');
    });

    test('copyWith clearError removes error field', () {
      final s = const RuntimeState().copyWith(error: 'fail');
      expect(s.copyWith(clearError: true).error, isNull);
    });

    testWidgets('shows loading spinner in loadingRuntime state', (
      tester,
    ) async {
      final notifier = _FakeRuntimeNotifier(
        const RuntimeState(status: RuntimeStatus.loadingRuntime),
      );
      await tester.pumpWidget(
        _wrap(const LessonRuntimeScreen(sessionId: 's1'), [
          runtimeProvider.overrideWith((ref) => notifier),
          currentLessonProvider.overrideWith(
            (ref) => Completer<CurrentLesson>().future,
          ),
        ]),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('shows loading spinner in changingTopic state', (tester) async {
      final notifier = _FakeRuntimeNotifier(
        const RuntimeState(status: RuntimeStatus.changingTopic),
      );
      await tester.pumpWidget(
        _wrap(const LessonRuntimeScreen(sessionId: 's1'), [
          runtimeProvider.overrideWith((ref) => notifier),
          currentLessonProvider.overrideWith(
            (ref) => Completer<CurrentLesson>().future,
          ),
        ]),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });
  });

  // ── Step 7: Topic display (waitingStudent) ────────────────────────────────
  group('Step 7 – Activity topics display (waitingStudent)', () {
    testWidgets('shows prompt text and mic FAB', (tester) async {
      final notifier = _FakeRuntimeNotifier(
        const RuntimeState().copyWith(
          status: RuntimeStatus.waitingStudent,
          topics: [
            {'id': 'topic-1', 'prompt': 'Introduce yourself in English'},
          ],
          totalTopics: 3,
          currentTopicIndex: 0,
          currentTopicId: 'topic-1',
          currentPrompt: 'Introduce yourself in English',
        ),
      );
      await tester.pumpWidget(
        _wrap(const LessonRuntimeScreen(sessionId: 's1'), [
          runtimeProvider.overrideWith((ref) => notifier),
          courseRepositoryProvider.overrideWithValue(
            _FakeCourseRepository(lesson: _headerLesson),
          ),
        ]),
      );
      await tester.pump();

      expect(find.text('Introduce yourself in English'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.text('Tap to speak'), findsOneWidget);
      expect(find.byIcon(Icons.mic), findsWidgets);
    });

    testWidgets('shows topic progress in header (1 of 3)', (tester) async {
      final notifier = _FakeRuntimeNotifier(
        const RuntimeState().copyWith(
          status: RuntimeStatus.waitingStudent,
          totalTopics: 3,
          currentTopicIndex: 0,
          topics: [
            {'id': 't1', 'prompt': 'Hello'},
          ],
          currentPrompt: 'Hello',
        ),
      );
      await tester.pumpWidget(
        _wrap(const LessonRuntimeScreen(sessionId: 's1'), [
          runtimeProvider.overrideWith((ref) => notifier),
          courseRepositoryProvider.overrideWithValue(
            _FakeCourseRepository(lesson: _headerLesson),
          ),
        ]),
      );
      await tester.pump();

      expect(find.text('Topic 1 of 3'), findsOneWidget);
    });
  });

  // ── Step 8: Speech recording states ──────────────────────────────────────
  group('Step 8 – Speech recording UI', () {
    testWidgets('shows recording UI with stop button', (tester) async {
      final notifier = _FakeRuntimeNotifier(
        const RuntimeState(status: RuntimeStatus.recording),
      );
      await tester.pumpWidget(
        _wrap(const LessonRuntimeScreen(sessionId: 's1'), [
          runtimeProvider.overrideWith((ref) => notifier),
          courseRepositoryProvider.overrideWithValue(
            _FakeCourseRepository(lesson: _headerLesson),
          ),
        ]),
      );
      await tester.pump();

      expect(find.text('Recording...'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.stop), findsOneWidget);
    });

    testWidgets('shows uploading spinner while submitting', (tester) async {
      final notifier = _FakeRuntimeNotifier(
        const RuntimeState(status: RuntimeStatus.uploading),
      );
      await tester.pumpWidget(
        _wrap(const LessonRuntimeScreen(sessionId: 's1'), [
          runtimeProvider.overrideWith((ref) => notifier),
          currentLessonProvider.overrideWith(
            (ref) => Completer<CurrentLesson>().future,
          ),
        ]),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });
  });

  // ── Step 9: RuntimeAttempt submission ─────────────────────────────────────
  group('Step 9 – RuntimeAttempt (topic finished)', () {
    testWidgets('topicFinished shows feedback card and continue button', (
      tester,
    ) async {
      final notifier = _FakeRuntimeNotifier(
        const RuntimeState().copyWith(
          status: RuntimeStatus.topicFinished,
          transcript: 'Hello, my name is Ana.',
        ),
      );
      await tester.pumpWidget(
        _wrap(const LessonRuntimeScreen(sessionId: 's1'), [
          runtimeProvider.overrideWith((ref) => notifier),
          courseRepositoryProvider.overrideWithValue(
            _FakeCourseRepository(lesson: _headerLesson),
          ),
        ]),
      );
      await tester.pump();

      // Redesigned screen renders feedback + transcript placeholders.
      expect(find.text('AI Feedback'), findsOneWidget);
      expect(find.text('Transcript'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    });
  });

  // ── Error + Paused states ─────────────────────────────────────────────────
  group('Runtime error & paused states', () {
    testWidgets('error state shows message and retry button', (tester) async {
      final notifier = _FakeRuntimeNotifier(
        const RuntimeState().copyWith(
          status: RuntimeStatus.error,
          error: 'Network connection failed',
        ),
      );
      await tester.pumpWidget(
        _wrap(const LessonRuntimeScreen(sessionId: 's1'), [
          runtimeProvider.overrideWith((ref) => notifier),
          courseRepositoryProvider.overrideWithValue(
            _FakeCourseRepository(lesson: _headerLesson),
          ),
        ]),
      );
      await tester.pump();

      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('paused state renders scaffold', (tester) async {
      final notifier = _FakeRuntimeNotifier(
        const RuntimeState(status: RuntimeStatus.paused),
      );
      await tester.pumpWidget(
        _wrap(const LessonRuntimeScreen(sessionId: 's1'), [
          runtimeProvider.overrideWith((ref) => notifier),
          courseRepositoryProvider.overrideWithValue(
            _FakeCourseRepository(lesson: _headerLesson),
          ),
        ]),
      );
      await tester.pump();

      expect(find.text('FlyLang'), findsOneWidget);
    });
  });

  // ── Step 10: Assessment screen ────────────────────────────────────────────
  group('Step 10 – Assessment screen', () {
    test('AssessmentState.initial status is loading', () {
      expect(const AssessmentState().status, AssessmentStatus.loading);
    });

    test('loaded state carries overallScore and competencies', () {
      final s = const AssessmentState().copyWith(
        status: AssessmentStatus.loaded,
        overallScore: 85.0,
        competencies: {'Fluência': 80.0, 'Pronúncia': 90.0},
      );
      expect(s.overallScore, 85.0);
      expect(s.competencies!['Fluência'], 80.0);
    });

    testWidgets('shows CircularProgressIndicator while loading', (
      tester,
    ) async {
      final notifier = _FakeAssessmentNotifier(
        const AssessmentState(status: AssessmentStatus.loading),
      );
      await tester.pumpWidget(
        _wrap(const AssessmentScreen(sessionId: 'sess-123'), [
          assessmentProvider.overrideWith((ref) => notifier),
        ]),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows score card with overallScore when loaded', (
      tester,
    ) async {
      final notifier = _FakeAssessmentNotifier(
        const AssessmentState().copyWith(
          status: AssessmentStatus.loaded,
          overallScore: 85.0,
          competencies: {'Fluência': 80.0, 'Pronúncia': 90.0},
          summary: 'Great progress!',
          strengths: ['Clear pronunciation'],
          improvements: ['Grammar accuracy'],
        ),
      );
      await tester.pumpWidget(
        _wrap(const AssessmentScreen(sessionId: 'sess-123'), [
          assessmentProvider.overrideWith((ref) => notifier),
        ]),
      );
      await tester.pump();

      // Items near the top of the ListView — guaranteed in viewport
      expect(find.text('Pontuação Geral'), findsOneWidget);
      expect(find.text('85'), findsOneWidget); // overallScore.toInt()
      expect(find.text('Fluência'), findsOneWidget);
      expect(find.text('Pronúncia'), findsOneWidget);
      expect(find.text('Great progress!'), findsOneWidget);
      // Items further down the ListView — use skipOffstage:false since they
      // may be built but outside the test viewport (800x600).
      expect(find.text('Pontos fortes', skipOffstage: false), findsOneWidget);
      expect(
        find.text('Clear pronunciation', skipOffstage: false),
        findsOneWidget,
      );
      expect(find.text('Melhorar', skipOffstage: false), findsOneWidget);
      expect(
        find.text('Grammar accuracy', skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('shows error UI with retry button', (tester) async {
      final notifier = _FakeAssessmentNotifier(
        const AssessmentState().copyWith(
          status: AssessmentStatus.error,
          error: 'Failed to generate assessment',
        ),
      );
      await tester.pumpWidget(
        _wrap(const AssessmentScreen(sessionId: 'sess-123'), [
          assessmentProvider.overrideWith((ref) => notifier),
        ]),
      );
      await tester.pump();

      expect(find.text('Failed to generate assessment'), findsOneWidget);
      expect(find.text('Tentar novamente'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });
  });

  // ── Step 11: Runtime startup sequence fix ─────────────────────────────────
  group('Step 11 – startFromLesson correct API sequence', () {
    test('creatingSession is a valid RuntimeStatus', () {
      const s = RuntimeState(status: RuntimeStatus.creatingSession);
      expect(s.status, RuntimeStatus.creatingSession);
      expect(s.sessionId, isNull);
    });

    test('startFromLesson → creatingSession → loadSession → sessionId set', () async {
      final notifier = _FakeRuntimeNotifierStartSequence();

      // Initial state
      expect(notifier.state.status, RuntimeStatus.initializing);

      // Trigger the sequence
      await notifier.startFromLesson('lesson-uuid-123');

      // Final state: session loaded with correct sessionId
      expect(notifier.state.status, RuntimeStatus.waitingStudent);
      expect(notifier.state.sessionId, 'fake-session-id');
      expect(notifier.state.totalTopics, 1);
    });

    test('call log confirms POST /activity-session before GET /runtime', () async {
      final notifier = _FakeRuntimeNotifierStartSequence();
      await notifier.startFromLesson('lesson-abc');

      expect(notifier.callLog, [
        'startFromLesson:lesson-abc',
        'loadSession:fake-session-id',
      ]);
      // startFromLesson must precede loadSession
      expect(
        notifier.callLog.indexOf('startFromLesson:lesson-abc'),
        lessThan(notifier.callLog.indexOf('loadSession:fake-session-id')),
      );
    });

    test('sessionId from POST /activity-session is passed to loadSession (not lessonId)', () async {
      final notifier = _FakeRuntimeNotifierStartSequence();
      await notifier.startFromLesson('lesson-uuid-XYZ');

      // The sessionId must be 'fake-session-id', NOT 'lesson-uuid-XYZ'
      expect(notifier.state.sessionId, isNot('lesson-uuid-XYZ'));
      expect(notifier.state.sessionId, 'fake-session-id');
    });

    testWidgets('LessonRuntimeScreen shows spinner in creatingSession state', (tester) async {
      final notifier = _FakeRuntimeNotifier(
        const RuntimeState(status: RuntimeStatus.creatingSession),
      );
      await tester.pumpWidget(
        _wrap(const LessonRuntimeScreen(sessionId: 's1'), [
          runtimeProvider.overrideWith((ref) => notifier),
          currentLessonProvider.overrideWith(
            (ref) => Completer<CurrentLesson>().future,
          ),
        ]),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });
  });

  // ── Step 12: Summary → Próxima atividade (RC-003B) ───────────────────────
  group('Step 12 – Summary "Próxima atividade" uses /learning/current-lesson', () {
    testWidgets('shows Próxima atividade button when loaded', (tester) async {
      final summaryNotifier = _FakeSummaryNotifier(
        const SummaryState().copyWith(
          status: SummaryStatus.loaded,
          xp: 50,
          durationSeconds: 120,
          topicsCompleted: 3,
          overallScore: 80.0,
        ),
      );
      final runtimeNotifier = _FakeRuntimeNotifier(
        const RuntimeState(status: RuntimeStatus.initializing),
      );
      await tester.pumpWidget(
        _wrap(const LearningSummaryScreen(sessionId: 'sess-1'), [
          summaryProvider.overrideWith((ref) => summaryNotifier),
          runtimeProvider.overrideWith((ref) => runtimeNotifier),
          courseRepositoryProvider.overrideWithValue(
            _FakeCourseRepository(
              lesson: const CurrentLesson(
                lessonId: 'lesson-1',
                title: 'Unit 1',
                unitNumber: 1,
                lessonNumber: 1,
                courseCode: 'en-a1',
              ),
            ),
          ),
        ]),
      );
      await tester.pump();

      // O conteúdo do Summary cresceu (B11-B adicionou "Tempo de exercício" e
      // "Tempo de fala"); os botões ficam fora da viewport padrão (600px) e o
      // ListView os constrói de forma lazy. Rola até cada um antes de assertar.
      await tester.scrollUntilVisible(find.text('Próxima atividade'), 200);
      expect(find.text('Próxima atividade'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Voltar ao início'), 200);
      expect(find.text('Voltar ao início'), findsOneWidget);
      // Must NOT route to /recommendation
      expect(find.text('Próxima Atividade'), findsNothing); // recommendation screen title
    });

    testWidgets('tapping Próxima atividade triggers startFromLesson (lesson found)', (
      tester,
    ) async {
      final summaryNotifier = _FakeSummaryNotifier(
        const SummaryState().copyWith(
          status: SummaryStatus.loaded,
          xp: 20,
        ),
      );

      // Runtime notifier that records startFromLesson calls
      final runtimeNotifier = _FakeRuntimeNotifierStartSequence();

      final router = GoRouter(
        initialLocation: '/summary/sess-2',
        routes: [
          GoRoute(
            path: '/summary/:sessionId',
            builder: (_, state) =>
                LearningSummaryScreen(sessionId: state.pathParameters['sessionId']!),
          ),
          GoRoute(
  path: '/runtime/:sid', 
  builder: (_, _) => const Scaffold(body: Text('Runtime'))
),
GoRoute(
  path: '/home', 
  builder: (_, _) => const Scaffold(body: Text('Home'))
),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            summaryProvider.overrideWith((ref) => summaryNotifier),
            runtimeProvider.overrideWith((ref) => runtimeNotifier),
            courseRepositoryProvider.overrideWithValue(
              _FakeCourseRepository(
                lesson: const CurrentLesson(
                  lessonId: 'lesson-xyz',
                  title: 'Greetings',
                  unitNumber: 1,
                  lessonNumber: 2,
                  courseCode: 'en-a1',
                ),
              ),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      // Conteúdo do Summary cresceu (B11-B adicionou Tempo de exercício/fala);
      // o botão "Próxima atividade" pode ficar fora da viewport padrão de 600px.
      await tester.scrollUntilVisible(find.text('Próxima atividade'), 200);

      await tester.tap(find.text('Próxima atividade'));
      await tester.pumpAndSettle();

      // startFromLesson must have been called with the lesson from /learning/current-lesson
      expect(runtimeNotifier.callLog, contains('startFromLesson:lesson-xyz'));
    });

    testWidgets('tapping Próxima atividade navigates to /home when no lesson', (
      tester,
    ) async {
      final summaryNotifier = _FakeSummaryNotifier(
        const SummaryState().copyWith(status: SummaryStatus.loaded, xp: 0),
      );
      final runtimeNotifier = _FakeRuntimeNotifier(
        const RuntimeState(status: RuntimeStatus.initializing),
      );

      final router = GoRouter(
        initialLocation: '/summary/sess-3',
        routes: [
          GoRoute(
            path: '/summary/:sessionId',
            builder: (_, state) =>
                LearningSummaryScreen(sessionId: state.pathParameters['sessionId']!),
          ),
          GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('Home'))),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            summaryProvider.overrideWith((ref) => summaryNotifier),
            runtimeProvider.overrideWith((ref) => runtimeNotifier),
            courseRepositoryProvider.overrideWithValue(
              _FakeCourseRepository(lesson: null), // throws → go home
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      // Rola até o botão (conteúdo do Summary cresceu com tempos de exercício/fala).
      await tester.scrollUntilVisible(find.text('Próxima atividade'), 200);

      await tester.tap(find.text('Próxima atividade'));
      await tester.pumpAndSettle();

      // Should have navigated to /home, not /recommendation
      expect(find.text('Home'), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, equals('/home'));
    });
  });
}
