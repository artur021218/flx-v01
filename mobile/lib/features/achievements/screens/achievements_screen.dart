import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/achievement_model.dart';
import '../providers/achievements_provider.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(achievementsProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(achievementsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Conquistas')),
      body: switch (state.status) {
        AchievementsStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        AchievementsStatus.error => _buildError(),
        AchievementsStatus.loaded => _buildContent(context, state.data),
      },
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 64),
            const SizedBox(height: 16),
            const Text('Não foi possível carregar suas conquistas.'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ref.read(achievementsProvider.notifier).load(),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<AchievementModel> achievements,
  ) {
    if (achievements.isEmpty) {
      return const Center(child: Text('Nenhuma conquista disponível.'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: achievements
          .map((achievement) => _achievementCard(context, achievement))
          .toList(growable: false),
    );
  }

  Widget _achievementCard(BuildContext context, AchievementModel achievement) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              _iconFor(achievement.icon),
              size: 36,
              color: achievement.isUnlocked ? Colors.amber : Colors.grey,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    achievement.description,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(value: achievement.progress / 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(String? icon) {
    switch (icon) {
      case 'star':
        return Icons.star;
      case 'whatshot':
        return Icons.whatshot;
      case 'local_fire_department':
        return Icons.local_fire_department;
      case 'bolt':
        return Icons.bolt;
      case 'rocket':
        return Icons.rocket;
      case 'emoji_events':
        return Icons.emoji_events;
      default:
        return Icons.stars;
    }
  }
}
