import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/progress/providers/progress_provider.dart';

class ProgressCard extends ConsumerWidget {
  const ProgressCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Seu Progresso', style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            progress.status == ProgressStatus.loading
                ? const Center(child: CircularProgressIndicator())
                : progress.status == ProgressStatus.error
                ? const Text('-')
                : Column(
                    children: [
                      LinearProgressIndicator(
                        value: progress.weeklyGoal > 0
                            ? (progress.weeklyCompleted / progress.weeklyGoal)
                                  .clamp(0.0, 1.0)
                            : 0,
                        minHeight: 12,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${progress.weeklyCompleted} / ${progress.weeklyGoal} min',
                          ),
                          Text('Meta semanal'),
                        ],
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}
