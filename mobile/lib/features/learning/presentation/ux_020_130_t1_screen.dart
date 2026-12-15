import 'package:flutter/material.dart';
import 'templates/congrats_stats_template.dart';
import 'templates/ux_components.dart';

class Ux020130T1Screen extends StatelessWidget {
  const Ux020130T1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return CongratsStatsTemplate(
      title: 'Parabéns, Ana! 🎉',
      subtitle: 'Você concluiu a Jornada 2 com dedicação e consistência!',
      hero: UxHeroCircle(
        background: const Color(0xFFE6E6FA),
        icon: Icons.emoji_events,
        iconSize: 100,
        iconColor: Colors.amber,
      ),
      stats: const [
        UxStatTileData(label: 'Jornadas concluídas', value: '2'),
        UxStatTileData(label: 'Tempo total', value: '8h 25min'),
        UxStatTileData(label: 'XP total', value: '1.560 XP'),
      ],
      motivationalCard: UxAiCard(
        background: const Color(0xFFF9FBF9),
        iconSize: 64,
        message:
            'Você está evoluindo!\nCada dia de prática te aproxima da fluência. Continue assim! 💜',
      ),
      ctaLabel: 'Ver meu resumo completo',
      ctaIcon: Icons.arrow_forward,
    );
  }
}