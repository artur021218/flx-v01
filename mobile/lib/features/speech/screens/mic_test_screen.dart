import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:record/record.dart';

import '../providers/speech_provider.dart';

/// Determina se o microfone captou áudio no teste (amplitude máxima
/// observada durante a gravação). Separada para teste unitário.
bool microphoneHeard(double maxAmplitude) => maxAmplitude > 0.05;

/// Teste de microfone do fluxo pós-cadastro (Imagem 1 do protótipo).
///
/// O aluno toca para INICIAR o teste; o app grava por 5s e mede a amplitude.
/// Capturou áudio → "Tudo ok com seu microfone" + Continuar.
/// Nada ouvido → "Não consegui ouvir" + "Tentar novamente".
class MicTestScreen extends ConsumerStatefulWidget {
  const MicTestScreen({super.key});

  @override
  ConsumerState<MicTestScreen> createState() => _MicTestScreenState();
}

enum _MicCheckStatus { idle, testing, heard, notHeard }

class _MicTestScreenState extends ConsumerState<MicTestScreen> {
  static const _testDurationSeconds = 5;

  final AudioRecorder _recorder = AudioRecorder();

  _MicCheckStatus _status = _MicCheckStatus.idle;
  int _countdown = _testDurationSeconds;
  double _maxAmplitude = 0;
  Timer? _timer;
  StreamSubscription<Amplitude>? _amplitudeSubscription;

  @override
  void dispose() {
    _timer?.cancel();
    _amplitudeSubscription?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startTest() async {
    // Android/iOS pedem permissão antes de gravar. Na web o reconhecimento
    // de fala (speech_to_text) já dispara a permissão implícita.
    if (!kIsWeb) {
      final allowed = await _recorder.hasPermission();
      if (!allowed) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permissão de microfone negada.')),
          );
        }
        return;
      }
    }

    setState(() {
      _status = _MicCheckStatus.testing;
      _countdown = _testDurationSeconds;
      _maxAmplitude = 0;
    });

    try {
      if (kIsWeb) {
        // Web: sem amplitude no record; detecta áudio por reconhecimento de fala.
        await ref.read(speechRepositoryProvider).startWebRecognition();
      } else {
        await _recorder.start(const RecordConfig(), path: 'mic_test.m4a');
        _amplitudeSubscription = _recorder
            .onAmplitudeChanged(const Duration(milliseconds: 100))
            .listen((amp) {
          // record reporta decibéis (negativos); mapeia -60..0 dB para 0..1.
          final normalized = ((amp.current + 60) / 60).clamp(0.0, 1.0);
          if (normalized > _maxAmplitude && mounted) {
            setState(() => _maxAmplitude = normalized);
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _status = _MicCheckStatus.idle);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível iniciar o teste.')),
        );
      }
      return;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_countdown > 1) {
        if (mounted) setState(() => _countdown--);
      } else {
        _finishTest();
      }
    });
  }

  Future<void> _finishTest() async {
    _timer?.cancel();

    bool heard;
    if (kIsWeb) {
      // Encerra a captura web; se reconheceu fala, o microfone funcionou.
      try {
        final result = await ref
            .read(speechRepositoryProvider)
            .stopWebRecognition();
        heard = result.text.trim().isNotEmpty;
      } catch (_) {
        heard = false;
      }
    } else {
      await _amplitudeSubscription?.cancel();
      _amplitudeSubscription = null;
      try {
        await _recorder.stop();
      } catch (_) {
        // ignora: encerrar sem áudio gravado trata como "não ouviu"
      }
      heard = microphoneHeard(_maxAmplitude);
    }

    if (!mounted) return;
    setState(() {
      _status = heard ? _MicCheckStatus.heard : _MicCheckStatus.notHeard;
      _maxAmplitude = 0;
    });
  }

  void _retry() {
    _timer?.cancel();
    setState(() => _status = _MicCheckStatus.idle);
  }

  void _continue() {
    // Retorna ao onboarding no passo do Summary (11). A conclusão final do
    // onboarding e a navegação para /home pertencem exclusivamente ao Summary.
    if (mounted) context.go('/onboarding?step=summary');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Teste de microfone')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Teste de microfone',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _description,
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                GestureDetector(
                  onTap: _status == _MicCheckStatus.testing
                      ? _finishTest
                      : _startTest,
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.primaryContainer,
                      border: Border.all(
                        color: _status == _MicCheckStatus.notHeard
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary,
                        width: 4,
                      ),
                    ),
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_status == _MicCheckStatus.testing)
                            CustomPaint(
                              size: const Size.square(180),
                              painter: _RecordingRingPainter(
                                amplitude: _maxAmplitude,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          Icon(
                            _status == _MicCheckStatus.heard
                                ? Icons.check_circle
                                : _status == _MicCheckStatus.notHeard
                                    ? Icons.error_outline
                                    : _status == _MicCheckStatus.testing
                                        ? Icons.stop
                                        : Icons.mic,
                            size: 80,
                            color: _status == _MicCheckStatus.heard
                                ? Colors.green
                                : _status == _MicCheckStatus.notHeard
                                    ? theme.colorScheme.error
                                    : theme.colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Text(
                  _statusText,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _status == _MicCheckStatus.heard
                        ? Colors.green
                        : _status == _MicCheckStatus.notHeard
                            ? theme.colorScheme.error
                            : theme.colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                if (_status == _MicCheckStatus.heard)
                  FilledButton(
                    onPressed: _continue,
                    child: const Text('Continuar'),
                  )
                else if (_status == _MicCheckStatus.notHeard)
                  OutlinedButton(
                    onPressed: _retry,
                    child: const Text('Tentar novamente'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _description {
    switch (_status) {
      case _MicCheckStatus.idle:
        return 'Toque no microfone e fale algo em inglês.';
      case _MicCheckStatus.testing:
        return 'Fale algo em inglês durante a contagem.';
      case _MicCheckStatus.heard:
        return 'Seu microfone está funcionando corretamente.';
      case _MicCheckStatus.notHeard:
        return 'Ajuste o microfone e tente novamente.';
    }
  }

  String get _statusText {
    switch (_status) {
      case _MicCheckStatus.testing:
        return 'Fale algo em inglês... $_countdown';
      case _MicCheckStatus.idle:
        return 'Toque no microfone para começar';
      case _MicCheckStatus.heard:
        return 'Tudo ok com seu microfone';
      case _MicCheckStatus.notHeard:
        return 'Não consegui ouvir';
    }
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