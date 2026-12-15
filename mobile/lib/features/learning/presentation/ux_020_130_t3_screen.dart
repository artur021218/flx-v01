import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_fix.dart';
import 'templates/rewards_template.dart';

class Ux020130T3Screen extends StatelessWidget {
  const Ux020130T3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return RewardsTemplate(
      appBarTitle: 'Conquistas da jornada',
      heading: 'Badges conquistados',
      rewards: const [
        UxRewardItem(
          icon: Icons.workspace_premium,
          color: Colors.deepPurple,
          title: 'Explorador',
          subtitle: 'Completou 10 tópicos',
        ),
        UxRewardItem(
          icon: Icons.local_fire_department,
          color: Colors.orange,
          title: 'Foco diário',
          subtitle: 'Praticou todos os dias',
        ),
        UxRewardItem(
          icon: Icons.chat,
          color: Colors.green,
          title: 'Comunicação ativa',
          subtitle: 'Fez 5 conversas',
        ),
        UxRewardItem(
          icon: Icons.emoji_events,
          color: Colors.blue,
          title: 'Dedicado',
          subtitle: 'Concluiu a Jornada 2',
        ),
      ],
      summary: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Recompensas', style: AppTheme.titleMedium),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Icon(Icons.local_fire_department, color: Colors.red),
                  SizedBox(width: 8),
                  Text('780 XP'),
                  SizedBox(width: 24),
                  Icon(Icons.emoji_events, color: Colors.amber),
                  SizedBox(width: 8),
                  Text('4 badges'),
                ],
              ),
            ],
          ),
        ),
      ),
      ctaLabel: 'Ver detalhes as conquistas',
      ctaIcon: Icons.arrow_forward,
    );
  }
}