import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/settings/models/settings_model.dart';
import 'package:mobile/features/settings/presentation/screens/settings_screen.dart';
import 'package:mobile/features/settings/providers/settings_provider.dart';
import 'package:mobile/features/settings/repositories/settings_repository.dart';

class _Storage implements TokenStorage {
  @override
  Future<void> clearTokens() async {}
  @override
  Future<String?> getAccessToken() async => null;
  @override
  Future<String?> getRefreshToken() async => null;
  @override
  Future<bool> hasTokens() async => false;
  @override
  Future<void> saveAccessToken(String token) async {}
  @override
  Future<void> saveRefreshToken(String token) async {}
  @override
  Future<String?> readToken() async => getAccessToken();
  @override
  Future<void> deleteToken() async => clearTokens();
}

class _Notifier extends SettingsNotifier {
  _Notifier(this.initial, {this.afterLoad, this.failUpdate = false})
    : super(SettingsRepository(ApiClient(_Storage()))) {
    state = initial;
  }
  final SettingsState initial;
  final SettingsState? afterLoad;
  final bool failUpdate;
  int loadCalls = 0;
  SettingsUpdate? lastUpdate;
  @override
  Future<void> load() async {
    loadCalls++;
    state = afterLoad ?? initial;
  }

  @override
  Future<bool> update(SettingsUpdate update) async {
    lastUpdate = update;
    state = SettingsState(status: SettingsStatus.updating, data: state.data);
    await Future<void>.delayed(Duration.zero);
    if (failUpdate) {
      state = SettingsState(
        status: SettingsStatus.error,
        data: state.data,
        error: StateError('update failed'),
      );
      return false;
    }
    state = SettingsState(
      status: SettingsStatus.loaded,
      data: SettingsModel(
        userId: 'user-1',
        theme: update.theme,
        voiceSpeed: update.voiceSpeed,
        notificationsEnabled: update.notificationsEnabled,
        microphoneEnabled: update.microphoneEnabled,
        speakerEnabled: update.speakerEnabled,
      ),
    );
    return true;
  }
}

final realSettings = SettingsModel(
  userId: 'user-1',
  theme: 'dark',
  voiceSpeed: 1.25,
  notificationsEnabled: false,
  microphoneEnabled: false,
  speakerEnabled: true,
  updatedAt: DateTime(2026, 8, 15, 14, 11, 55),
);

Widget _wrap(_Notifier notifier) => ProviderScope(
  overrides: [settingsProvider.overrideWith((ref) => notifier)],
  child: const MaterialApp(home: SettingsScreen()),
);

void main() {
  testWidgets('renderiza loading', (tester) async {
    await tester.pumpWidget(
      _wrap(_Notifier(SettingsState(status: SettingsStatus.loading))),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('renderiza dados reais persistidos', (tester) async {
    await tester.pumpWidget(
      _wrap(
        _Notifier(
          SettingsState(status: SettingsStatus.loaded, data: realSettings),
        ),
      ),
    );
    expect(find.textContaining('Configura'), findsOneWidget);
    expect(find.text('dark'), findsOneWidget);
    expect(find.text('user-1'), findsOneWidget);
    expect(find.textContaining('2026-08-15'), findsOneWidget);
  });

  testWidgets('data null mostra estado neutro sem campos persistidos', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(_Notifier(SettingsState(status: SettingsStatus.loaded))),
    );
    expect(find.textContaining('ainda'), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-save')), findsOneWidget);
    expect(find.text('user-1'), findsNothing);
  });

  testWidgets('erro de leitura permite retry', (tester) async {
    final notifier = _Notifier(
      SettingsState(status: SettingsStatus.error, error: 'read failed'),
      afterLoad: SettingsState(
        status: SettingsStatus.loaded,
        data: realSettings,
      ),
    );
    await tester.pumpWidget(_wrap(notifier));
    expect(find.byKey(const ValueKey('settings-retry')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings-retry')));
    await tester.pump();
    expect(notifier.loadCalls, 2);
    expect(find.text('user-1'), findsOneWidget);
  });

  testWidgets('controles alteram draft e PUT envia payload restrito', (
    tester,
  ) async {
    final notifier = _Notifier(
      SettingsState(status: SettingsStatus.loaded, data: realSettings),
    );
    await tester.pumpWidget(_wrap(notifier));
    await tester.tap(find.byType(Switch).first);
    await tester.ensureVisible(find.byKey(const ValueKey('settings-save')));
    await tester.tap(find.byKey(const ValueKey('settings-save')));
    await tester.pumpAndSettle();
    expect(notifier.lastUpdate?.toJson(), {'notificationsEnabled': true});
    expect(find.textContaining('salvas'), findsOneWidget);
  });

  testWidgets('update error preserva formulÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¡rio', (
    tester,
  ) async {
    final notifier = _Notifier(
      SettingsState(status: SettingsStatus.loaded, data: realSettings),
      failUpdate: true,
    );
    await tester.pumpWidget(_wrap(notifier));
    await tester.tap(find.byType(Switch).first);
    await tester.tap(find.byKey(const ValueKey('settings-save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-retry')), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-theme')), findsOneWidget);
    expect(notifier.lastUpdate?.toJson(), {'notificationsEnabled': true});
  });
}
