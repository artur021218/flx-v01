import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/onboarding/steps/audio_setup_step.dart';

void main() {
  testWidgets('active microphone visualizer shows recording feedback', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AudioRecordingVisualizer(
            isRecording: true,
            countdown: 4,
            amplitude: 0.72,
          ),
        ),
      ),
    );

    expect(find.text('Fale algo em inglês por 4 segundos'), findsOneWidget);
    expect(find.byType(CustomPaint), findsNWidgets(2));
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('idle microphone visualizer keeps the start instruction', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AudioRecordingVisualizer(
            isRecording: false,
            countdown: 5,
            amplitude: 0,
          ),
        ),
      ),
    );

    expect(find.text('Toque no microfone para começar'), findsOneWidget);
    expect(find.byIcon(Icons.mic_none), findsOneWidget);
  });
}
