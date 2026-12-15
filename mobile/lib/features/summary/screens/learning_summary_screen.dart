import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/summary_provider.dart';
import '../../learning/providers/course_provider.dart';
import '../../runtime/providers/runtime_provider.dart';
import '../../../core/utils/learning_duration_formatter.dart';

class LearningSummaryScreen extends ConsumerStatefulWidget {
  final String sessionId;

  const LearningSummaryScreen({super.key, required this.sessionId});

  @override
  ConsumerState<LearningSummaryScreen> createState() => _LearningSummaryScreenState();
}

class _LearningSummaryScreenState extends ConsumerState<LearningSummaryScreen> {
  bool _isLoadingNext = false;

  /// Pedagogic outcomes relayed from [startFromLesson] (backed by the backend
  /// `for-lesson` contract). The screen shows the appropriate state and does
  /// NOT start another Activity when the backend reports these.
  bool _courseCompleted = false;
  bool _contentPending = false;

  /// Guards the Summary → Feedback hand-off: navigation to the Feedback (150)
  /// route happens at most once per screen lifecycle (double-tap safe).
  bool _feedbackSent = false;

  /// REINFORCE (B16-F) — indica que uma nova session para a MESMA Activity está
  /// sendo criada (POST /activity-session). Evita double-tap e reentrada: o CTA
  /// é desabilitado enquanto `true` e uma tentativa só é criada no toque
  /// explícito do aluno — nunca em load()/rebuild().
  bool _isReinforcing = false;

  /// Fire-once guard: uma vez iniciado, o reforço não é reiniciado por tap
  /// repetido. Só reseta em caso de falha (para nova tentativa).
  bool _reinforceSent = false;

  /// B60 is an internal backend step: the summary payload (xp, scores,
  /// competencies) is already in [SummaryState] after [SummaryNotifier.load].
  /// The CTA only navigates with the canonical sessionId — no redundant HTTP.
  Future<void> _handleOpenFeedback() async {
    if (_feedbackSent) return;
    _feedbackSent = true;
    context.go('/feedback/${widget.sessionId}');
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(summaryProvider.notifier).load(widget.sessionId));
  }

  /// Starts the NEXT activity via `POST /activity-session/for-lesson` on the
  /// current lesson exposed by the backend. The backend is the authority for
  /// the Lesson→Activity mapping: the Summary consumes that decision and never
  /// re-creates the same lesson on its own. On CONTENT_PENDING / COURSE_COMPLETED
  /// it shows the appropriate state and does NOT start another session.
  Future<void> _handleNextActivity() async {
    setState(() => _isLoadingNext = true);
    try {
      final lesson = await ref.read(courseRepositoryProvider).getCurrentLesson();
      final result = await ref
          .read(runtimeProvider.notifier)
          .startFromLesson(lesson.lessonId);

      if (!mounted) return;
      if (result == StartLessonResult.courseCompleted) {
        setState(() => _courseCompleted = true);
      } else if (result == StartLessonResult.contentPending) {
        setState(() => _contentPending = true);
      }
      // started: navigation is handled by ref.listen below once sessionId is set.
    } catch (_) {
      // No lesson found or any error → reset and go home.
      if (mounted) context.go('/home');
    } finally {
      if (mounted) setState(() => _isLoadingNext = false);
    }
  }

  /// REINFORCE (B16-F) — cria uma NOVA session para a MESMA Activity que o
  /// Backend sugeriu (`summary.retryActivityId`), via `POST /activity-session`
  /// (mecanismo existente de criação). O Mobile NÃO recalcula thresholds: usa a
  /// string `suggestedState` recebida do Summary.
  ///
  /// A session só é criada neste toque EXPLÍCITO do aluno — nunca em load()/
  /// rebuild()/reentrada. Fire-once (_reinforceSent) + botão desabilitado
  /// durante a criação evitam double-tap criando duas sessions.
  Future<void> _handleReinforce() async {
    if (_reinforceSent) return;
    final activityId = ref.read(summaryProvider).retryActivityId;
    if (activityId == null) return;

    _reinforceSent = true;
    setState(() => _isReinforcing = true);

    final ok = await ref.read(runtimeProvider.notifier).startActivity(activityId);

    // A navegação para o Runtime da nova session é feita pelo
    // ref.listen(runtimeProvider) abaixo (sessionId setado ao final de
    // startActivity → loadSession). Aqui apenas tratamos falha.
    if (!ok && mounted) {
      setState(() {
        _isReinforcing = false;
        _reinforceSent = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(summaryProvider);

    // Navigate to runtime once startFromLesson has created a session.
    ref.listen<RuntimeState>(runtimeProvider, (_, rState) {
      if (rState.sessionId != null &&
          rState.status != RuntimeStatus.creatingSession &&
          rState.status != RuntimeStatus.error) {
        context.go('/runtime/${rState.sessionId}');
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Resumo da Atividade')),
      body: switch (state.status) {
        SummaryStatus.loading => const Center(child: CircularProgressIndicator()),
        SummaryStatus.error => _buildError(state),
        SummaryStatus.loaded => _buildContent(state),
      },
    );
  }

  Widget _buildError(SummaryState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(state.error ?? 'Erro'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => ref.read(summaryProvider.notifier).load(widget.sessionId),
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(SummaryState state) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // XP Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.stars, size: 48, color: Colors.amber),
                const SizedBox(height: 8),
                Text('+${state.xp ?? 0} XP', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Ganhos nesta atividade', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Duration & Topics
        Row(
          children: [
            Expanded(child: _infoCard(context, Icons.timer_outlined, 'Duração', formatLearningDuration(state.durationSeconds ?? 0))),
            const SizedBox(width: 8),
            Expanded(child: _infoCard(context, Icons.flag_outlined, 'Tópicos', '${state.topicsCompleted ?? 0}')),
          ],
        ),
        const SizedBox(height: 16),

        // Tempo de exercício e tempo de fala (B11-B, sempre em segundos).
        // `sessionActiveSeconds` fica no model p/ evolução futura e NÃO é exibido
        // como segunda métrica nesta etapa (evita reencenar o mesmo valor).
        Row(
          children: [
            Expanded(child: _infoCard(context, Icons.fitness_center_outlined, 'Tempo de exercício', formatLearningDuration(state.exerciseSeconds ?? 0))),
            const SizedBox(width: 8),
            Expanded(child: _infoCard(context, Icons.record_voice_over_outlined, 'Tempo de fala', formatLearningDuration(state.speechSeconds ?? 0))),
          ],
        ),
        const SizedBox(height: 16),

        // Score
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Pontuação', style: TextStyle(fontSize: 16)),
                Text(
                  '${state.overallScore?.toInt() ?? 0}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: (state.overallScore ?? 0) >= 70 ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Competencies
        if (state.competencies != null && state.competencies!.isNotEmpty) ...[
          Text('Competências', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...state.competencies!.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SizedBox(width: 120, child: Text(e.key)),
                Expanded(child: LinearProgressIndicator(value: e.value / 100)),
                const SizedBox(width: 8),
                Text('${e.value.toInt()}'),
              ],
            ),
          )),
          const SizedBox(height: 24),
        ],

        // Feedback (150) entry: navigates exactly once, reusing the B60
        // summary payload already fetched by the provider.
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _feedbackSent ? null : _handleOpenFeedback,
            child: const Text('Ver feedback completo'),
          ),
        ),
        const SizedBox(height: 8),

        // Continue button — decision owned by the backend's for-lesson contract.
        // COURSE_COMPLETED / CONTENT_PENDING stop the flow and never start a new session.
        if (_courseCompleted) ...[
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Curso concluído! 🎉 Você completou a jornada.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Conclusão de jornada → experiência de conquista (UX-020-180,
          // reutilizada). O backend foi a autoridade (COURSE_COMPLETED); o
          // Mobile só navega para a celebração de conquista desbloqueada.
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => context.go('/journey-achieved'),
              child: const Text('Ver minha conquista'),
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
        ] else if (_contentPending) ...[
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'A próxima atividade ainda não está disponível.',
                textAlign: TextAlign.center,
              ),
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
        ] else if (state.suggestedState == 'REINFORCE') ...[
          // B16-F — REINFORCE V1 (SAME ACTIVITY). Action positiva (sem sensação
          // de erro), reutilizando a estrutura visual de Card do Summary. A
          // session para a MESMA Activity só é criada no toque explícito abaixo.
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.replay, size: 32, color: Colors.orange),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vale reforçar!',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Bons hábitos se constroem com prática. Pratique esta mesma atividade novamente.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _isReinforcing ? null : _handleReinforce,
              child: _isReinforcing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Praticar novamente'),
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
        ] else ...[
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _isLoadingNext ? null : _handleNextActivity,
              child: _isLoadingNext
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Próxima atividade'),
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
      ],
    );
  }

  Widget _infoCard(BuildContext context, IconData icon, String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}