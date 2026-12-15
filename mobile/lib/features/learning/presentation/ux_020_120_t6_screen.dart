import 'package:flutter/material.dart';
import 'templates/congrats_stats_template.dart';
import 'templates/ux_components.dart';

class Ux020120T6Screen extends StatelessWidget {
  const Ux020120T6Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return CongratsStatsTemplate(
      appBarTitle: 'Continue evoluindo',
      showBack: false,
      appBarAction: IconButton(
        icon: const Icon(Icons.close),
        onPressed: () {},
      ),
      title: 'O melhor ainda está por vir!',
      subtitle:
          'Você está no caminho da fluência.\nContinue praticando e celebre cada conquista.',
      hero: UxHeroCircle(
        background: const Color(0xFFE6E6FA),
        icon: Icons.terrain,
        iconSize: 100,
        iconColor: Colors.blue,
      ),
      motivationalCard: const Column(
        children: [
          UxInfoRow(icon: Icons.calendar_today, title: 'Sequência atual', value: '3 dias'),
          UxInfoRow(icon: Icons.inventory, title: 'Práticas concluídas', value: '7'),
          UxInfoRow(icon: Icons.timer, title: 'XP acumulado', value: '780 XP'),
          UxInfoRow(icon: Icons.star_border, title: 'Nível atual', value: 'Intermediário 2'),
        ],
      ),
      ctaLabel: 'Ir para Home',
      ctaIcon: Icons.home,
    );
  }
}