import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/recommendation_provider.dart';
import '../../activity_selection/providers/activity_selection_provider.dart';

class NextRecommendationScreen extends ConsumerStatefulWidget {
  const NextRecommendationScreen({super.key});

  @override
  ConsumerState<NextRecommendationScreen> createState() =>
      _NextRecommendationScreenState();
}

class _NextRecommendationScreenState
    extends ConsumerState<NextRecommendationScreen> {
  /// Guarda a criação da nova sessão: bloqueia duplo toque e impede
  /// duplicar `POST /activity-session` enquanto em voo.
  bool _sessionInFlight = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(recommendationProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recommendationProvider);

    ref.listen<RecommendationState>(recommendationProvider, (_, state) {
      // No redirect here — user must click start
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Próxima Atividade')),
      body: switch (state.status) {
        RecommendationStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        RecommendationStatus.error => _buildError(state),
        RecommendationStatus.loaded => _buildContent(state),
      },
    );
  }

  /// Cria uma NOVA ActivitySession via `POST /activity-session` (pipeline
  /// existente) e navega exatamente uma vez para 110 Prepare & Start com o
  /// sessionId canônico retornado. A sessão anterior nunca é reutilizada.
  Future<void> _startNewSession(String activityId) async {
    if (_sessionInFlight) return;
    setState(() => _sessionInFlight = true);

    final notifier = ref.read(activitySelectionProvider.notifier);
    await notifier.startActivity(activityId);

    if (!mounted) return;
    final selectionState = ref.read(activitySelectionProvider);
    setState(() => _sessionInFlight = false);

    final newSessionId = selectionState.sessionId;
    if (newSessionId == null || newSessionId.isEmpty) {
      // Falha: permanece em 160 com erro padrão no provider; retry via CTA.
      return;
    }
    if (!mounted) return;
    context.go('/start/$newSessionId');
  }

  Widget _buildError(RecommendationState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(state.error ?? 'Erro'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => ref.read(recommendationProvider.notifier).load(),
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(RecommendationState state) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 32),
        const Icon(Icons.lightbulb, size: 64, color: Colors.amber),
        const SizedBox(height: 16),
        Text(
          'Sua próxima atividade',
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),

        // Recommendation card
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.title ?? '',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                if (state.reason != null) ...[
                  Text('Por que esta atividade?'),
                  const SizedBox(height: 8),
                  Text(
                    state.reason!,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 16),
                    const SizedBox(width: 4),
                    Text('${state.estimatedMinutes ?? 10} min'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),

        // Start button — cria uma NOVA ActivitySession via POST /activity-session
        // e navega exatamente uma vez para 110 Prepare & Start.
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.play_arrow),
            label: const Text('Iniciar próxima atividade'),
            onPressed: (_sessionInFlight || state.activityId == null)
                ? null
                : () => _startNewSession(state.activityId!),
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
}
