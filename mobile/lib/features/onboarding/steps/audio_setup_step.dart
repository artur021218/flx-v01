// Este arquivo é a base do fluxo de áudio do onboarding.
// No T3 haverá mais opções para falar/ouvir/etc. Este aqui será a base.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/speech/providers/speech_provider.dart';
import 'package:record/record.dart';

class AudioRecordingVisualizer extends StatelessWidget {
  const AudioRecordingVisualizer({
    required this.isRecording,
    required this.countdown,
    required this.amplitude,
    this.color = Colors.indigo,
    super.key,
  });

  final bool isRecording;
  final int countdown;
  final double amplitude;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final label = isRecording
        ? 'Fale algo em inglês por $countdown segundos'
        : 'Toque no microfone para começar';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isRecording) ...[
          Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 72,
            width: double.infinity,
            child: CustomPaint(
              painter: _AudioWavePainter(amplitude: amplitude, color: color),
            ),
          ),
        ] else ...[
          Icon(Icons.mic_none, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _RecordingRingPainter extends CustomPainter {
  const _RecordingRingPainter({required this.amplitude, required this.color});

  final double amplitude;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 9;
    final paint = Paint()
      ..color = color.withValues(alpha: 0.35 + amplitude.clamp(0.0, 1.0) * 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4 + amplitude.clamp(0.0, 1.0) * 5;
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_RecordingRingPainter oldDelegate) =>
      oldDelegate.amplitude != amplitude || oldDelegate.color != color;
}

class _AudioWavePainter extends CustomPainter {
  const _AudioWavePainter({required this.amplitude, required this.color});

  final double amplitude;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path();
    final centerY = size.height / 2;
    final step = size.width / 48;
    final visibleAmplitude = 5 + (amplitude.clamp(0.0, 1.0) * 27);

    for (var index = 0; index <= 48; index++) {
      final x = index * step;
      final envelope = 0.55 + 0.45 * ((index % 7) / 6);
      final y = centerY - visibleAmplitude * envelope * (index.isEven ? 1 : -1);
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_AudioWavePainter oldDelegate) =>
      oldDelegate.amplitude != amplitude || oldDelegate.color != color;
}

class AudioSetupStep extends ConsumerStatefulWidget {
  const AudioSetupStep({super.key});

  @override
  ConsumerState<AudioSetupStep> createState() => _AudioSetupStepState();
}

class _AudioSetupStepState extends ConsumerState<AudioSetupStep> {
  bool _isRecording = false;
  int _countdown = 5;
  Timer? _timer;
  AudioRecorder _audioRecorder = AudioRecorder();
  StreamSubscription<Amplitude>? _amplitudeSubscription;
  double _amplitude = 0.0;

  @override
  void initState() {
    super.initState();
    _audioRecorder = AudioRecorder();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _amplitudeSubscription?.cancel();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    final speech = ref.read(speechRepositoryProvider);
    final hasPermission = await speech.hasPermission();

    if (!hasPermission) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Permissão para microfone negada. Verifique as configurações do seu dispositivo.',
          ),
        ),
      );
      return;
    }

    if (await _audioRecorder.isRecording()) return;

    setState(() {
      _isRecording = true;
      _countdown = 5;
      _amplitude = 0.0;
    });

    await _audioRecorder.start(const RecordConfig(), path: 'audio_test.m4a');

    _amplitudeSubscription = _audioRecorder
        .onAmplitudeChanged(const Duration(milliseconds: 100))
        .listen((amp) {
          if (!mounted) return;
          setState(() {
            // record reports decibels (usually negative); map -60..0 dB to 0..1.
            _amplitude = ((amp.current + 60) / 60).clamp(0.0, 1.0).toDouble();
          });
        });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 1) {
        setState(() {
          _countdown--;
        });
      } else {
        _stopRecording();
      }
    });
  }

  Future<void> _stopRecording() async {
    _timer?.cancel();
    await _audioRecorder.stop();
    _amplitudeSubscription?.cancel();
    setState(() {
      _isRecording = false;
      _amplitude = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Configurações de áudio',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Vamos testar seu microfone para melhorar sua experiência de fala.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 64),
          GestureDetector(
            onTap: _isRecording ? _stopRecording : _startRecording,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primaryContainer,
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: 0.5),
                  width: 4,
                ),
              ),
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_isRecording)
                      CustomPaint(
                        size: const Size.square(180),
                        painter: _RecordingRingPainter(
                          amplitude: _amplitude,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    Icon(Icons.mic, size: 80, color: theme.colorScheme.primary),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          AudioRecordingVisualizer(
            isRecording: _isRecording,
            countdown: _countdown,
            amplitude: _amplitude,
            color: theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }
}
