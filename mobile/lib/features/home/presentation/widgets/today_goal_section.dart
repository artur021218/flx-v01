import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/goals/providers/goals_provider.dart';
import 'package:mobile/features/progress/providers/progress_provider.dart';

class TodayGoalSection extends ConsumerWidget {
  const TodayGoalSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);
    final progress = ref.watch(progressProvider);
    final theme = Theme.of(context);

    // Meta diária real do backend (GET /goals/current -> dailyMinutes) e tempo
    // de hoje real (GET /progress -> todayMinutes). Placeholder neutro ('-')
    // enquanto os dados não carregam ou em erro — nunca valores fabricados.
    final loaded =
        goals.status == GoalsStatus.loaded && progress.status == ProgressStatus.loaded;
    final goal = goals.data?.dailyMinutes ?? 0;
    final today = progress.todayMinutes;
    final ratio = goal > 0 ? (today / goal).clamp(0.0, 1.0) : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text("Today's Goal", style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    CircularProgressIndicator(
                      value: ratio,
                      strokeWidth: 8,
                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    ),
                    const SizedBox(height: 8),
                    Text(loaded ? '$today / $goal min' : '-'),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      loaded ? progress.xp.toString() : '-',
                      style: theme.textTheme.headlineMedium,
                    ),
                    const Text('XP Earned'),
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