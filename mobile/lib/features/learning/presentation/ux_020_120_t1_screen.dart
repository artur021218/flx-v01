import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_fix.dart';
import 'templates/congrats_stats_template.dart';
import 'templates/ux_components.dart';

class Ux020120T1Screen extends StatelessWidget {
  const Ux020120T1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return CongratsStatsTemplate(
      title: 'Muito bem, Ana! 🎉',
      subtitle: 'Sua consistência está construindo resultados incríveis.',
      hero: UxHeroCircle(
        border: true,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.rocket_launch, size: 48, color: AppColors.primary),
            Text('3 dias', style: AppTheme.titleLarge),
            Text('de sequência', style: AppTheme.bodySmall),
          ],
        ),
      ),
      stats: const [
        UxStatTileData(label: 'Práticas concluídas', value: '7'),
        UxStatTileData(label: 'Tempo total', value: '4h 30min'),
        UxStatTileData(label: 'XP total', value: '780 XP'),
      ],
      motivationalCard: UxAiCard(
        background: const Color(0xFFF9FBF9),
        iconSize: 64,
        message:
            'Pequenos passos todos os dias levam a grandes conquistas. Continue assim! 💜',
      ),
      ctaLabel: 'Ver minha evolução',
      ctaIcon: Icons.arrow_forward,
    );
  }
}