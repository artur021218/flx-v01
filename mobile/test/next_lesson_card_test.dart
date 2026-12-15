/// Home → NextLessonCard: the card must NOT present the current lesson as a
/// fabricated "Próxima lição". It only shows what /learning/current-lesson
/// exposes and forwards the backend lessonId to the for-lesson start path.
///
/// Run: flutter test test/next_lesson_card_test.dart
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/home/presentation/widgets/next_lesson_card.dart';
import 'package:mobile/features/learning/models/current_lesson.dart';
import 'package:mobile/features/learning/providers/course_provider.dart';
import 'package:mobile/features/learning/repositories/course_repository.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';

class _TokenStorage implements TokenStorage {
  @override
  Future<void> clearTokens() async {}
  @override
  Future<void> deleteToken() async {}
  @override
  Future<String?> getAccessToken() async => null;
  @override
  Future<String?> getRefreshToken() async => null;
  @override
  Future<bool> hasTokens() async => false;
  @override
  Future<String?> readToken() async => null;
  @override
  Future<void> saveAccessToken(String token) async {}
  @override
  Future<void> saveRefreshToken(String token) async {}
}

class _FakeApiClient extends ApiClient {
  _FakeApiClient() : super(_TokenStorage());
}

class _FakeCourseRepository extends CourseRepository {
  _FakeCourseRepository({required this.lesson}) : super(_FakeApiClient());
  final CurrentLesson lesson;
  @override
  Future<CurrentLesson> getCurrentLesson() async => lesson;
}

/// Runtime everyday-fake: records startFromLesson and holds a non-creating state.
class _FakeRuntimeNotifier extends RuntimeNotifier {
  _FakeRuntimeNotifier() : super(_FakeApiClient()) {
    state = const RuntimeState().copyWith(
      status: RuntimeStatus.waitingStudent,
      sessionId: 's1',
    );
  }

  String? lastStartedLesson;

  @override
  Future<StartLessonResult> startFromLesson(String lessonId) async {
    lastStartedLesson = lessonId;
    return StartLessonResult.started;
  }
}

const _lesson = CurrentLesson(
  lessonId: 'lesson-xyz',
  title: 'Greetings',
  unitNumber: 1,
  lessonNumber: 2,
  courseCode: 'en-a1',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget pump(WidgetTester tester, _FakeRuntimeNotifier runtime) {
    return ProviderScope(
      overrides: [
        courseRepositoryProvider.overrideWithValue(
          _FakeCourseRepository(lesson: _lesson),
        ),
        runtimeProvider.overrideWith((ref) => runtime),
      ],
      child: const MaterialApp(home: Scaffold(body: NextLessonCard())),
    );
  }

  testWidgets('Home does not invent "Próxima lição" when it only has currentLesson', (
    tester,
  ) async {
    final runtime = _FakeRuntimeNotifier();
    await tester.pumpWidget(pump(tester, runtime));
    await tester.pumpAndSettle();

    // It shows the current lesson as "Continuar jornada" — never a fabricated next.
    expect(find.text('Continuar jornada'), findsOneWidget);
    expect(find.text('Próxima lição'), findsNothing);
    expect(find.text('Greetings'), findsOneWidget);
    expect(find.text('Continuar aprendendo'), findsOneWidget);
  });

  testWidgets('tap forwards the backend current lesson to for-lesson start', (
    tester,
  ) async {
    final runtime = _FakeRuntimeNotifier();
    await tester.pumpWidget(pump(tester, runtime));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continuar aprendendo'));
    await tester.pump();

    // The card consumes the backend current lesson (no local next-lesson math).
    expect(runtime.lastStartedLesson, 'lesson-xyz');
  });
}