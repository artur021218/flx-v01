import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/assessment_provider.dart';

class AssessmentScreen extends ConsumerStatefulWidget {
  final String sessionId;

  const AssessmentScreen({super.key, required this.sessionId});

  @override
  ConsumerState<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends ConsumerState<AssessmentScreen> {
  /// Guards the Assessment → Summary hand-off: B50 is dispatched once and the
  /// navigation to Summary occurs at most once per screen lifecycle.
  bool _isSubmitting = false;
  bool _summarySent = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(assessmentProvider.notifier).load(widget.sessionId),
    );
  }

  /// Primary CTA (140 entry): ensures B50 has run for the canonical sessionId
  /// and navigates to Summary exactly once. The button is disabled and shows a
  /// progress indicator while the request is in flight.
  Future<void> _handleOpenSummary() async {
    if (_summarySent) return;
    setState(() => _isSubmitting = true);

    final ready =
        await ref.read(assessmentProvider.notifier).prepareForSummary(widget.sessionId);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!ready) return; // error is rendered by the notifier state
    _summarySent = true;
    context.go('/summary/${widget.sessionId}');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(assessmentProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Resultado')),
      body: switch (state.status) {
        AssessmentStatus.loading || AssessmentStatus.generating => const Center(
          child: CircularProgressIndicator(),
        ),
        AssessmentStatus.error => _buildError(state),
        AssessmentStatus.loaded => _buildContent(state),
      },
    );
  }

  Widget _buildError(AssessmentState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(state.error ?? 'Erro'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () =>
                ref.read(assessmentProvider.notifier).load(widget.sessionId),
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(AssessmentState state) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Score card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  'Pontuação Geral',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  '${state.overallScore?.toInt() ?? 0}',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: (state.overallScore ?? 0) >= 70
                        ? Colors.green
                        : Colors.orange,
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
          ...state.competencies!.entries.map(
            (e) => Card(
              child: ListTile(
                title: Text(e.key),
                trailing: Text(
                  '${e.value.toInt()}',
                  style: TextStyle(
                    color: e.value >= 70 ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Summary
        if (state.summary != null) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(state.summary!),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Strengths
        if (state.strengths != null && state.strengths!.isNotEmpty) ...[
          Text('Pontos fortes', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...state.strengths!.map(
            (s) =>
                Chip(label: Text(s), avatar: const Icon(Icons.check, size: 16)),
          ),
          const SizedBox(height: 16),
        ],

        // Improvements
        if (state.improvements != null && state.improvements!.isNotEmpty) ...[
          Text('Melhorar', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...state.improvements!.map(
            (s) => Chip(
              label: Text(s),
              avatar: const Icon(Icons.arrow_upward, size: 16),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Recommendation
        if (state.recommendation != null) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline),
                  const SizedBox(width: 8),
                  Expanded(child: Text(state.recommendation!)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],

        // Immersion V1 — entrada do primeiro fluxo funcional. Só aparece com o
        // Assessment #1 carregado (B50 já rodou). Navega para a experiência;
        // o aluno volta e o retorno à avaliação (Assessment #2) reutiliza todo
        // o fluxo existente.
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => context.go('/immersion/${widget.sessionId}'),
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Viver experiência (Immersão)'),
          ),
        ),
        const SizedBox(height: 8),

        // Buttons
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _isSubmitting ? null : _handleOpenSummary,
            child: _isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Ver resumo da atividade'),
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
