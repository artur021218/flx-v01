import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/progress/models/progress_model.dart';
import 'package:mobile/features/progress/providers/progress_provider.dart';
import 'package:mobile/features/progress/repositories/progress_repository.dart';
import 'package:mobile/features/progress/screens/progress_screen.dart';

class _TokenStorage extends TokenStorage {
  @override
  Future<void> clearTokens() async {}
  @override
  Future<void> deleteToken() async {}
  @override
  Future<String?> getAccessToken() async => 't';
  @override
  Future<String?> getRefreshToken() async => 't';
  @override
  Future<bool> hasTokens() async => true;
  @override
  Future<String?> readToken() async => 't';
  @override
  Future<void> saveAccessToken(String token) async {}
  @override
  Future<void> saveRefreshToken(String token) async {}
}

class _FakeProgressNotifier extends ProgressNotifier {
  _FakeProgressNotifier(this._state)
    : super(ProgressRepository(ApiClient(_TokenStorage())));

  final ProgressState _state;

  @override
  Future<void> load() async {
    state = _state;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpProgress(
    WidgetTester tester, {
    required ProgressModel model,
  }) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = ProgressState(status: ProgressStatus.loaded, data: model);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          progressProvider.overrideWith(
            (ref) => _FakeProgressNotifier(state),
          ),
        ],
        child: const MaterialApp(home: ProgressScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Progress: exerciseSecondsToday=690 -> 11m 30s (nunca min cru)', (
    tester,
  ) async {
    await pumpProgress(
      tester,
      model: const ProgressModel(
        xp: 300,
        level: 'A2',
        streak: 5,
        studyMinutes: 100,
        dailyGoal: 20,
        todayMinutes: 15,
        weeklyGoal: 90,
        weeklyCompleted: 30,
        exerciseSecondsToday: 690,
      ),
    );

    expect(find.text('11m 30s'), findsOneWidget);
    expect(find.text('Tempo de aprendizagem hoje'), findsOneWidget);
    // O inteiro cru / "690 min" nunca é a métrica de tempo.
    expect(find.textContaining('690 min'), findsNothing);
    expect(find.text('${690}min'), findsNothing);
  });

  testWidgets('Progress: exerciseSecondsToday=0 -> 0s (texto válido)', (
    tester,
  ) async {
    await pumpProgress(
      tester,
      model: const ProgressModel(
        xp: 0,
        level: 'A1',
        streak: 0,
        weeklyGoal: 90,
        exerciseSecondsToday: 0,
      ),
    );

    expect(find.text('0s'), findsOneWidget);
  });
}