import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/goals_provider.dart';

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});
  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(goalsProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(goalsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Metas')),
      body: switch (state.status) {
        GoalsStatus.loading =>
          const Center(child: CircularProgressIndicator()),
        GoalsStatus.error => _buildError(state),
        GoalsStatus.loaded => _buildContent(context, state),
      },
    );
  }

  Widget _buildError(GoalsState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(state.error ?? 'Erro ao carregar metas'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => ref.read(goalsProvider.notifier).load(),
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, GoalsState state) {
    final goals = state.data!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _goalCard(
          context,
          'Meta Diária',
          '${goals.dailyMinutes}',
          'min',
          90,
        ),
        const SizedBox(height: 12),
        _goalCard(
          context,
          'Meta Semanal',
          '${goals.weeklyCompleted}',
          'de ${goals.weeklyGoal} min',
          goals.weeklyGoal,
        ),
        const SizedBox(height: 12),
        _goalCard(
          context,
          'Meta Mensal',
          '${goals.monthlyCompleted}',
          'de ${goals.monthlyGoal} min',
          goals.monthlyGoal,
        ),
        const SizedBox(height: 24),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(
                  Icons.local_fire_department,
                  size: 48,
                  color: Colors.deepOrange,
                ),
                const SizedBox(height: 8),
                Text(
                  '${goals.currentStreak}',
                  style: Theme.of(context).textTheme.displaySmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text('dias consecutivos'),
                if (goals.lastActivity != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Última atividade: ${goals.lastActivity}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => context.go('/progress'),
          child: const Text('Voltar ao Progresso'),
        ),
      ],
    );
  }

  Widget _goalCard(
    BuildContext context,
    String title,
    String current,
    String target,
    int max,
  ) {
    final pct = max > 0
        ? ((int.tryParse(current) ?? 0) / max).clamp(0.0, 1.0)
        : 0.0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$current $target',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('${(pct * 100).toInt()}%'),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: pct),
          ],
        ),
      ),
    );
  }
}
