import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/providers/core_providers.dart';
import 'package:mobile/features/activity_selection/providers/activity_selection_provider.dart';
import 'package:mobile/features/recommendation/providers/recommendation_provider.dart';
import 'package:mobile/features/speech/models/speech_result.dart';
import 'package:mobile/features/speech/providers/speech_provider.dart';
import 'package:record/record.dart';

class Ux020030T2a extends ConsumerStatefulWidget {
  const Ux020030T2a({super.key});

  static const purple = Color(0xFF6737D6);

  @override
  ConsumerState<Ux020030T2a> createState() => _Ux020030T2aState();
}

enum _PracticeStatus {
  loading,
  ready,
  recording,
  transcribing,
  saving,
  completed,
  error,
}

class _Ux020030T2aState extends ConsumerState<Ux020030T2a> {
  static const int _minimumSeconds = 60;
  static const int _recommendedSeconds = 120;

  final AudioRecorder _recorder = AudioRecorder();

  _PracticeStatus _status = _PracticeStatus.loading;
  Timer? _timer;
  StreamSubscription<Amplitude>? _amplitudeSubscription;

  int _elapsedSeconds = 0;
  double _amplitude = 0;
  double _maxAmplitude = 0;

  String? _sessionId;
  String? _topicId;
  String? _title;
  String? _subject;
  String? _error;
  String? _transcript;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadPractice);
  }

  String? _firstNonEmptyString(List<dynamic> values) {
    for (final value in values) {
      final text = value?.toString().trim();
      if (text != null && text.isNotEmpty) return text;
    }
    return null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _amplitudeSubscription?.cancel();
    ref.read(speechRepositoryProvider).stopPlayback();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _loadPractice() async {
    try {
      final selection = ref.read(activitySelectionProvider);
      final sessionId = selection.sessionId;

      if (sessionId == null || sessionId.isEmpty) {
        throw StateError(
          'Não existe uma sessão de atividade disponível. Volte para a Tela 2 e inicie a atividade.',
        );
      }

      final api = ref.read(apiClientProvider);
      final response = await api.get('/runtime/$sessionId');
      final data = Map<String, dynamic>.from(response.data as Map);

      final topics = (data['topics'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      if (topics.isEmpty) {
        throw StateError('A atividade não possui um tópico de prática.');
      }

      final currentTopic = data['currentTopic'];
      Map<String, dynamic> topic;

      if (currentTopic is Map) {
        topic = Map<String, dynamic>.from(currentTopic);
      } else {
        final rawIndex = currentTopic is num ? currentTopic.toInt() - 1 : 0;
        final index = rawIndex.clamp(0, topics.length - 1);
        topic = topics[index];
      }

      final topicId = topic['id']?.toString();
      if (topicId == null || topicId.isEmpty) {
        throw StateError('O tópico atual não possui identificador.');
      }

      final recommendation = ref.read(recommendationProvider);
      final topicTitle = _firstNonEmptyString([
        topic['title'],
        topic['name'],
        topic['topic'],
        topic['subject'],
      ]);
      final activityTitle = data['activity'] is Map
          ? _firstNonEmptyString([
              (data['activity'] as Map)['title'],
              (data['activity'] as Map)['name'],
            ])
          : null;

      if (!mounted) return;
      setState(() {
        _sessionId = sessionId;
        _topicId = topicId;
        _title = recommendation.title ??
            activityTitle ??
            'Prática de conversação';
        _subject = topicTitle ?? _title;
        _status = _PracticeStatus.ready;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = _PracticeStatus.error;
        _error = error.toString();
      });
    }
  }

  Future<void> _startRecording() async {
    if (_status != _PracticeStatus.ready) return;

    if (!kIsWeb) {
      final allowed = await _recorder.hasPermission();
      if (!allowed) {
        if (!mounted) return;
        setState(() => _error = 'Permissão de microfone negada.');
        return;
      }
    }

    final speech = ref.read(speechRepositoryProvider);

    try {
      setState(() {
        _status = _PracticeStatus.recording;
        _elapsedSeconds = 0;
        _amplitude = 0;
        _maxAmplitude = 0;
        _transcript = null;
        _error = null;
      });

      if (kIsWeb) {
        await speech.startWebRecognition();
      } else {
        await _recorder.start(
          const RecordConfig(),
          path:
              'flylang_practice_${DateTime.now().millisecondsSinceEpoch}.m4a',
        );

        _amplitudeSubscription = _recorder
            .onAmplitudeChanged(const Duration(milliseconds: 100))
            .listen((amp) {
          final normalized = ((amp.current + 60) / 60).clamp(0.0, 1.0);
          if (!mounted) return;
          setState(() {
            _amplitude = normalized.toDouble();
            if (_amplitude > _maxAmplitude) {
              _maxAmplitude = _amplitude;
            }
          });
        });
      }

      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _elapsedSeconds++);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = _PracticeStatus.ready;
        _error = 'Não foi possível iniciar a gravação: $error';
      });
    }
  }

  Future<void> _stopRecording() async {
    if (_status != _PracticeStatus.recording) return;

    if (_elapsedSeconds < _minimumSeconds) {
      await HapticFeedback.mediumImpact();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Fale por pelo menos 1 minuto para concluir a prática.',
          ),
        ),
      );
      return;
    }

    _timer?.cancel();

    if (!mounted) return;
    setState(() {
      _status = _PracticeStatus.transcribing;
      _amplitude = 0;
    });

    final speech = ref.read(speechRepositoryProvider);

    try {
      SpeechResult? result;

      if (kIsWeb) {
        result = await speech.stopWebRecognition();
      } else {
        final path = await _recorder.stop();
        await _amplitudeSubscription?.cancel();
        _amplitudeSubscription = null;

        if (path != null && _maxAmplitude > 0.05) {
          result = await speech.transcribe(path);
        }
      }

      final text = result?.text.trim() ?? '';
      if (text.isEmpty) {
        throw StateError(
          'Não foi possível obter a transcrição. Tente novamente.',
        );
      }

      if (!mounted) return;
      setState(() {
        _transcript = text;
        _status = _PracticeStatus.saving;
      });

      await _saveAttempt(text);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = _PracticeStatus.error;
        _error = error.toString();
      });
    }
  }

  Future<void> _saveAttempt(String transcript) async {
    final sessionId = _sessionId;
    final topicId = _topicId;

    if (sessionId == null || topicId == null) {
      throw StateError('Sessão ou tópico de prática não disponível.');
    }

    final api = ref.read(apiClientProvider);

    // Persistência da fala:
    // POST /runtime/attempt -> fl_runtime_attempt + atualização do RuntimeState.
    await api.post(
      '/runtime/attempt',
      data: {
        'sessionId': sessionId,
        'topicId': topicId,
        'transcript': transcript,
        'durationMs': _elapsedSeconds * 1000,
      },
    );

    // Esta tela representa uma prática única de fala.
    // Depois de persistir a tentativa, encerramos a ActivitySession para
    // liberar Assessment/Feedback na próxima tela.
    await api.post('/runtime/$sessionId/finish');

    if (!mounted) return;
    setState(() => _status = _PracticeStatus.completed);
  }

  Future<void> _retry() async {
    _timer?.cancel();
    await _amplitudeSubscription?.cancel();
    _amplitudeSubscription = null;

    if (!kIsWeb) {
      try {
        await _recorder.stop();
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      _status = _PracticeStatus.ready;
      _elapsedSeconds = 0;
      _amplitude = 0;
      _maxAmplitude = 0;
      _transcript = null;
      _error = null;
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;
    return '$minutes:${remaining.toString().padLeft(2, '0')}';
  }

  String get _timerLabel {
    if (_elapsedSeconds < _minimumSeconds) {
      return 'Mínimo ${_formatTime(_minimumSeconds)}';
    }
    if (_elapsedSeconds < _recommendedSeconds) {
      return 'Recomendado até ${_formatTime(_recommendedSeconds)}';
    }
    return 'Excelente — ${_formatTime(_elapsedSeconds)}';
  }

  String get _mainPrompt {
    final subject = (_subject ?? _title ?? 'este tema').trim();

    return 'Fale livremente sobre "$subject". Explique suas ideias, dê exemplos e conte experiências relacionadas ao assunto.';
  }

  List<String> get _guidingQuestions {
    final subject = (_subject ?? _title ?? 'this topic').trim();

    return [
      'What is your opinion or experience about $subject?',
      'Can you give some examples related to $subject?',
      'What would you like to do or change about $subject in the future?',
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F8),
      body: SafeArea(child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    switch (_status) {
      case _PracticeStatus.loading:
        return const Center(child: CircularProgressIndicator());

      case _PracticeStatus.error:
        return _ErrorView(
          message: _error ?? 'Não foi possível preparar a prática.',
          onRetry: _loadPractice,
          onBack: () => context.go('/ux-020-030-jornada-2-tela-2'),
        );

      case _PracticeStatus.completed:
        return _CompletedView(
          duration: _formatTime(_elapsedSeconds),
          transcript: _transcript ?? '',
          onContinue: () => context.go('/ux-020-030-jornada-2-tela-3'),
        );

      case _PracticeStatus.ready:
      case _PracticeStatus.recording:
      case _PracticeStatus.transcribing:
      case _PracticeStatus.saving:
        return _PracticeView(
          title: _title ?? 'Prática de fala',
          prompt: _mainPrompt,
          questions: _guidingQuestions,
          status: _status,
          elapsed: _elapsedSeconds,
          timerLabel: _timerLabel,
          amplitude: _amplitude,
          transcript: _transcript,
          onStart: _startRecording,
          onStop: _stopRecording,
          onRetry: _retry,
        );
    }
  }
}

class _PracticeView extends StatelessWidget {
  const _PracticeView({
    required this.title,
    required this.prompt,
    required this.questions,
    required this.status,
    required this.elapsed,
    required this.timerLabel,
    required this.amplitude,
    required this.transcript,
    required this.onStart,
    required this.onStop,
    required this.onRetry,
  });

  final String title;
  final String prompt;
  final List<String> questions;
  final _PracticeStatus status;
  final int elapsed;
  final String timerLabel;
  final double amplitude;
  final String? transcript;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final VoidCallback onRetry;

  bool get recording => status == _PracticeStatus.recording;
  bool get busy =>
      status == _PracticeStatus.transcribing || status == _PracticeStatus.saving;

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;
    return '$minutes:${remaining.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final canStop = elapsed >= _Ux020030T2aState._minimumSeconds;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
          child: Row(
            children: [
              IconButton(
                onPressed: busy || recording
                    ? null
                    : () => context.go(
                        '/ux-020-030-jornada-2-tela-2',
                      ),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const Expanded(
                child: Text(
                  'Prática de fala',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Fale em inglês com suas próprias palavras. Não precisa decorar nem ler uma resposta pronta.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF666666),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5E5E5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tema da conversa',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Ux020030T2a.purple,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        prompt,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.45,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0ECFF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Perguntas para orientar sua fala',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Ux020030T2a.purple,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...questions.asMap().entries.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 11,
                                backgroundColor: Ux020030T2a.purple,
                                child: Text(
                                  '${entry.key + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  entry.value,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Text(
                    _formatTime(elapsed),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: Ux020030T2a.purple,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    timerLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: canStop
                          ? Ux020030T2a.purple
                          : const Color(0xFF777777),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (recording)
                  SizedBox(
                    height: 48,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _WavePainter(
                        amplitude: amplitude,
                        color: Ux020030T2a.purple,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                if (busy)
                  const Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 10),
                        Text(
                          'Estamos preparando sua transcrição e salvando a tentativa...',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: recording ? onStop : onStart,
                      icon: Icon(recording ? Icons.stop : Icons.mic),
                      label: Text(
                        recording
                            ? (canStop
                                ? 'Concluir e enviar'
                                : 'Continue falando...')
                            : 'Começar a falar',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: Ux020030T2a.purple,
                      ),
                    ),
                  ),
                if (recording && !canStop)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text(
                      'A conclusão fica disponível após 1 minuto de fala.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Color(0xFF777777)),
                    ),
                  ),
                if (transcript != null) ...[
                  const SizedBox(height: 18),
                  _TranscriptCard(text: transcript!),
                ],
              ],
            ),
          ),
        ),
        if (status == _PracticeStatus.error)
          Padding(
            padding: const EdgeInsets.all(12),
            child: OutlinedButton(
              onPressed: onRetry,
              child: const Text('Tentar novamente'),
            ),
          ),
      ],
    );
  }
}

class _TranscriptCard extends StatelessWidget {
  const _TranscriptCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE3E3E3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sua transcrição',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                height: 1.45,
                color: Color(0xFF555555),
              ),
            ),
          ],
        ),
      );
}

class _CompletedView extends StatelessWidget {
  const _CompletedView({
    required this.duration,
    required this.transcript,
    required this.onContinue,
  });

  final String duration;
  final String transcript;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 72),
              const SizedBox(height: 18),
              const Text(
                'Prática enviada com sucesso',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Você falou por $duration. Agora vamos analisar seu desempenho.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF666666),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              _TranscriptCard(text: transcript),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: onContinue,
                  style: FilledButton.styleFrom(
                    backgroundColor: Ux020030T2a.purple,
                  ),
                  child: const Text('Ver resultado'),
                ),
              ),
            ],
          ),
        ),
      );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.onBack,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 56,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 14),
              const Text(
                'Não foi possível preparar a prática',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF666666)),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(onPressed: onBack, child: const Text('Voltar')),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: onRetry,
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}

class _WavePainter extends CustomPainter {
  const _WavePainter({required this.amplitude, required this.color});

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
    final visible = 5 + amplitude.clamp(0.0, 1.0) * 22;

    for (var i = 0; i <= 48; i++) {
      final x = i * step;
      final envelope = 0.5 + 0.5 * ((i % 7) / 6);
      final y = centerY - visible * envelope * (i.isEven ? 1 : -1);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) =>
      oldDelegate.amplitude != amplitude || oldDelegate.color != color;
}


/// Compatibility entry point retained because app/router.dart still references
/// AudioSetupStep for the /ux-020-030-t2a route.
///
/// The actual T2A experience is now the speaking-practice screen above.
class AudioSetupStep extends StatelessWidget {
  const AudioSetupStep({super.key});

  @override
  Widget build(BuildContext context) => const Ux020030T2a();
}
