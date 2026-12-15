import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/learning_duration_formatter.dart';
import '../providers/progress_provider.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});
  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(progressProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(progressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Meu Progresso')),
      body: switch (state.status) {
        ProgressStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        ProgressStatus.error => _buildError(state),
        ProgressStatus.loaded => _buildContent(state),
      },
    );
  }

  Widget _buildError(ProgressState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(state.error ?? 'Erro'),
          FilledButton(
            onPressed: () => ref.read(progressProvider.notifier).load(),
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(ProgressState state) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Header cards
        _card(
          context,
          Icons.stars,
          '${state.xp} XP',
          '${state.level} • ${state.streak} dias',
          Colors.amber,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _statCard(
                context,
                Icons.timer_outlined,
                formatLearningDuration(state.exerciseSecondsToday),
                'Tempo de aprendizagem hoje',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _statCard(
                context,
                Icons.local_fire_department,
                '${state.streak}',
                'Sequência',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Weekly goal
        _sectionHeader(context, 'Meta Semanal', () => context.go('/goals')),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${state.weeklyCompleted}/${state.weeklyGoal} min'),
                    Text(
                      '${(state.weeklyCompleted / state.weeklyGoal * 100).toInt()}%',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: state.weeklyGoal > 0
                      ? state.weeklyCompleted / state.weeklyGoal
                      : 0,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Competencies
        _sectionHeader(
          context,
          'Competências',
          () => context.go('/competencies'),
        ),
        ...state.competencies
            .take(5)
            .map(
              (c) => Card(
                child: ListTile(
                  title: Text(c['id'] as String? ?? ''),
                  trailing: Text(
                    '${(c['score'] as num?)?.toInt() ?? 0}',
                    style: TextStyle(
                      color: ((c['score'] as num?) ?? 0) >= 60
                          ? Colors.green
                          : Colors.orange,
                    ),
                  ),
                ),
              ),
            ),
        const SizedBox(height: 16),

        // Last activities
        _sectionHeader(context, 'Últimas Atividades', null),
        ...state.lastActivities
            .take(5)
            .map(
              (a) => Card(
                child: ListTile(
                  leading: const Icon(Icons.play_circle_outline),
                  title: Text(a['title'] as String? ?? ''),
                  trailing: Text('${(a['score'] as num?)?.toInt() ?? 0}%'),
                ),
              ),
            ),
        const SizedBox(height: 16),

        // Bottom nav
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () => context.go('/achievements'),
                child: const Text('Conquistas'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.go('/home'),
                child: const Text('Início'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _card(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(
    BuildContext context,
    String title,
    VoidCallback? onTap,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (onTap != null)
          TextButton(onPressed: onTap, child: const Text('Ver tudo')),
      ],
    );
  }
}
