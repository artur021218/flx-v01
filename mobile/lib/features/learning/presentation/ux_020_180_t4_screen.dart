import 'package:flutter/material.dart';
import 'templates/rewards_template.dart';
import 'templates/ux_components.dart';

class Ux020180T4Screen extends StatelessWidget {
  const Ux020180T4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return RewardsTemplate(
      bodyPadding: const EdgeInsets.all(16),
      appBarTitle: 'Emblemas conquistados',
      heading: 'Novos emblemas',
      subtitle: 'Você ganhou 3 novos emblemas!',
      featuredBadges: const [
        UxBadge(title: 'Conversador', subtitle: 'Nível 2', icon: Icons.chat),
        UxBadge(title: 'Foco diário', subtitle: '7 dias', icon: Icons.local_fire_department),
        UxBadge(title: 'Viajante', subtitle: 'Nível 1', icon: Icons.flight),
      ],
      rewards: const [
        UxRewardItem(icon: Icons.check_circle, color: Colors.green, title: 'Explorador', subtitle: 'Completou 10 tópicos'),
        UxRewardItem(icon: Icons.check_circle, color: Colors.green, title: 'Comunicador', subtitle: 'Fez 20 conversas'),
        UxRewardItem(icon: Icons.check_circle, color: Colors.green, title: 'Dedicado', subtitle: 'Estudou por 10 horas'),
        UxRewardItem(icon: Icons.check_circle, color: Colors.green, title: 'Foco diário', subtitle: 'Estude por 7 dias seguidos'),
      ],
      summary: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Todos os emblemas (8)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          TextButton(onPressed: () {}, child: const Text('Ver todos')),
        ],
      ),
      ctaLabel: 'Ver todos os emblemas',
      bottomBar: const UxBottomNavBar(currentIndex: 2),
    );
  }
}