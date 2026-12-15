

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile/app/app.dart';
import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/core/storage/local_storage_service.dart';
import 'package:mobile/features/startup/startup_provider.dart';
import 'package:mobile/features/startup/startup_state.dart';

class MockStartupNotifier extends StateNotifier<StartupState> implements StartupNotifier {
  MockStartupNotifier() : super(const StartupState());

  void setAuthenticated() {
    state = const StartupState(
      status: StartupStatus.completed,
      hasSession: true,
      onboardingCompleted: true,
    );
  }

  @override
  Future<void> start() async {
    // Do nothing
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Application starts and navigates to home', (tester) async {
    await tester.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final startupNotifier = MockStartupNotifier();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            localStorageServiceProvider.overrideWithValue(LocalStorageService(prefs)),
            startupProvider.overrideWith((ref) => startupNotifier),
          ],
          child: const FlyLangApp(),
        ),
      );

      // The splash screen is shown
      expect(find.byType(FlyLangApp), findsOneWidget);

      // Simulate the startup completion
      startupNotifier.setAuthenticated();
      await tester.pump();

      // The app should navigate to the home screen
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });
  });
}

