import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/features/speech/providers/speech_provider.dart';
import 'package:mobile/features/speech/services/web_recording_normalizer.dart';

import '../providers/immersion_provider.dart';

/// Immersion V1 — primeiro fluxo funcional.
///
/// Fases (pedagogia oficial): Tentativa 1 → Assessment #1 → Immersion 1–2 min
/// → conversa natural (mesmo território) → Assessment #2 (existente) →
/// Feedback/Dicas (Summary existente).
///
/// - A Immersion NÃO é quiz de compreensão: o prompt da conversa pergunta
///   sobre a VIDA do aluno, nunca "o que aconteceu no conteúdo".
/// - A voz é o elemento principal quando há áudio (narrationAudioUrl); sem
///   áudio (gap de TTS), a narração é apresentada em texto com aviso honesto.
/// - A 2ª produção é gravada/transcrita com a infraestrutura existente
///   (SpeechRepository + Whisper) e avaliada pelos endpoints existentes.
class ImmersionScreen extends ConsumerStatefulWidget {
  final String sourceSessionId;

  const ImmersionScreen({super.key, required this.sourceSessionId});

  @override
  ConsumerState<ImmersionScreen> createState() => _ImmersionScreenState();
}

class _ImmersionScreenState extends ConsumerState<ImmersionScreen> {
  bool _recording = false;
  bool _transcribing = false;
  bool _submitDone = false;
  Stopwatch? _recordingWatch;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(immersionProvider.notifier).load(widget.sourceSessionId),
    );
  }

  Future<void> _toggleRecording() async {
    final repo = ref.read(speechRepositoryProvider);

    if (_recording) {
      await _stopRecording();
    } else {
      _recordingWatch = Stopwatch()..start();
      final tempPath = kIsWeb
          ? 'flylang_immersion.wav'
          : '/tmp/flylang_immersion.wav';
      setState(() => _recording = true);
      try {
        await repo.startRecording(tempPath);
      } catch (error, stackTrace) {
        setState(() {
          _recording = false;
          _recordingWatch = null;
        });
        debugPrint('Immersion: failed to start recording $error $stackTrace');
      }
    }
  }

  Future<void> _stopRecording() async {
    final repo = ref.read(speechRepositoryProvider);
    setState(() {
      _recording = false;
      _transcribing = true;
    });

    try {
      final rawPath = await repo.stopRecording();
      _recordingWatch?.stop();
      final measuredDuration = _recordingWatch?.elapsed ?? Duration.zero;

      String finalPath;
      if (kIsWeb && rawPath != null) {
        finalPath = await const WebRecordingNormalizer().normalize(rawPath);
      } else if (rawPath != null) {
        finalPath = rawPath;
      } else {
        throw StateError('Recording produced no audio path.');
      }

      final result = await repo.transcribe(finalPath);
      if (!mounted) return;

      final notifier = ref.read(immersionProvider.notifier);
      // V1.2 — encadeamento: cada resposta alimenta a próxima pergunta.
      await notifier.submitTurn(
        result.text,
        durationMs: measuredDuration.inMilliseconds,
      );
      if (!mounted) return;

      var done = false;
      if (ref.read(immersionProvider).conversationFinished) {
        done = await notifier.finishConversation();
        if (!mounted) return;
      }

      setState(() {
        _transcribing = false;
        _submitDone = done;
      });
    } catch (error, stackTrace) {
      debugPrint('Immersion: failed to submit conversation $error $stackTrace');
      if (mounted) {
        setState(() => _transcribing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(immersionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Immersão')),
      body: switch (state.phase) {
        ImmersionPhase.loading || ImmersionPhase.submitting => const Center(
          child: CircularProgressIndicator(),
        ),
        ImmersionPhase.error => _buildError(state, context),
        ImmersionPhase.ready ||
        ImmersionPhase.conversation => _buildContent(state, context),
      },
    );
  }

  Widget _buildError(ImmersionState state, BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              state.error ?? 'Erro',
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () =>
                ref.read(immersionProvider.notifier).load(widget.sourceSessionId),
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
Widget _buildContent(ImmersionState state, BuildContext context) {
    final hasConversation = state.conversationSessionId != null;
    final showResult =
        hasConversation && _submitDone && state.transcript != null;

    if (showResult) {
      return _buildResult(state, context);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Viva uma breve experiência em inglês. Depois, vamos conversar sobre você.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Chip(label: Text('Nível ${state.level ?? 'A1'}')),
            if (state.theme != null) ...[
              const SizedBox(width: 8),
              Chip(label: Text('Tema: ${state.theme!}')),
            ],
          ],
        ),
        const SizedBox(height: 16),

        // ── Narração (experiência) ────────────────────────────────────────
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Experiência',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(state.narration ?? '',
                    style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 12),
                if (state.audioLoading)
                  const Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else if (state.audioAvailable && state.audioBytes != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton.filledTonal(
                      icon: const Icon(Icons.volume_up),
                      onPressed: () => ref
                          .read(immersionProvider.notifier)
                          .playNarration(),
                      tooltip: 'Ouvir',
                    ),
                  )
                else
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Áudio em breve',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // ── Conversa natural (mesmo território) ───────────────────────────
        if (!hasConversation) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Agora vamos conversar',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    state.prompts.isNotEmpty
                        ? state.prompts.first
                        : 'Conte-me sobre você.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () =>
                  ref.read(immersionProvider.notifier).startConversation(),
              child: const Text('Continuar para a conversa'),
            ),
          ),
        ] else ...[
          // V1.2 — encadeamento conversacional: histórico de turnos + pergunta
          // atual (que nasce da resposta anterior do aluno).
          ...state.conversationTurns.indexed.map((entry) {
            final index = entry.$1;
            final turn = entry.$2;
            return Card(
              key: ValueKey('turn-$index'),
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bubble(
                      context,
                      text: turn['prompt'] ?? '',
                      byStudent: false,
                    ),
                    // Só renderiza a bolha do aluno quando há texto real
                    // (transcript); evita bolhas vazias/"You" quando o STT
                    // retorna ruído/curto.
                    if ((turn['student'] ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      _bubble(
                        context,
                        text: turn['student']!.trim(),
                        byStudent: true,
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
          if (state.currentPrompt != null) ...[
            const SizedBox(height: 4),
            _bubble(context, text: state.currentPrompt!, byStudent: false),
            const SizedBox(height: 12),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  FloatingActionButton.large(
                    onPressed: _transcribing ? null : _toggleRecording,
                    child: Icon(
                      _recording || _transcribing ? Icons.stop : Icons.mic,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _transcribing
                        ? 'Enviando sua resposta...'
                        : _recording
                            ? 'Gravando... toque para parar'
                            : 'Toque para falar',
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
Widget _buildResult(ImmersionState state, BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, size: 32, color: Colors.orange),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Você viveu a experiência e voltou a falar sobre você. '
                    'Veja como foi sua conversa.',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (state.tip != null) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline),
                  const SizedBox(width: 8),
                  Expanded(child: Text(state.tip!)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              final conversationSessionId = state.conversationSessionId;
              if (conversationSessionId == null) return;
              context.go('/assessment/$conversationSessionId');
            },
            child: const Text('Ver meu resultado'),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => context.go('/home'),
            child: const Text('Voltar ao início'),
          ),
        ),
      ],
    );
  }

  Widget _bubble(BuildContext context, {required String text, required bool byStudent}) {
    return Align(
      alignment: byStudent ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: byStudent
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
      ),
    );
  }
}