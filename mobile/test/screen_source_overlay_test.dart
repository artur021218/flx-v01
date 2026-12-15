import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/app/screen_source_overlay.dart';

void main() {
  test('mapeia rotas principais para arquivos de tela', () {
    expect(
      sourceFileForRoute('/learning-profile'),
      'features/learning_profile/learning_profile_screen.dart',
    );
    expect(
      sourceFileForRoute('/mic-test'),
      'features/speech/screens/mic_test_screen.dart',
    );
    expect(
      sourceFileForRoute('/runtime/session-1'),
      'features/runtime/screens/lesson_runtime_screen.dart',
    );
  });

  testWidgets('Shift + clique no ponto mostra origem da tela', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ScreenSourceOverlay(
          route: '/example',
          sourceFile: 'features/example/example_screen.dart',
          child: const Scaffold(body: Text('Tela')),
        ),
      ),
    );

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.tapAt(Offset.zero);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();

    expect(find.text('Origem da tela'), findsOneWidget);
    expect(find.textContaining('mobile/lib/features/example/example_screen.dart'), findsOneWidget);
  });
}