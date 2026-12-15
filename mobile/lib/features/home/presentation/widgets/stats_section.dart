import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/progress/providers/progress_provider.dart';

class StatsSection extends ConsumerWidget {
  const StatsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);

    // Vocabulário real: última competência do backend com id 'Vocabulary'
    // (contrato /progress -> competencies[{id,score}]). Placeholder neutro
    // quando ausente — nunca valor fabricado.
    final loaded = progress.status == ProgressStatus.loaded;
    final vocabScore = loaded
        ? _scoreFor(progress.competencies, 'Vocabulary')
        : '-';

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _buildStatCard(
          context,
          'Total XP',
          loaded ? progress.xp.toString() : '-',
          Icons.star,
        ),
        _buildStatCard(
          context,
          'Nível',
          loaded ? progress.level : '-',
          Icons.military_tech,
        ),
        _buildStatCard(
          context,
          'Dias de Ofensiva',
          loaded ? progress.streak.toString() : '-',
          Icons.local_fire_department,
        ),
        // Lições concluídas não é exposta pelo payload /progress atual (B3-10).
        // Em vez de fabricar valor, utilizamos placeholder neutro.
        _buildStatCard(context, 'Lições Concluídas', '-', Icons.check_circle),
        _buildStatCard(context, 'Vocabulário', vocabScore, Icons.translate),
      ],
    );
  }

  String _scoreFor(List<Map<String, dynamic>> competencies, String id) {
    for (final c in competencies) {
      if (c['id'] == id) {
        final score = (c['score'] as num?)?.toInt();
        if (score != null) return '$score';
      }
    }
    return '-';
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(value, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              title,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
