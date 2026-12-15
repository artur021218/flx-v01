import 'package:flutter/material.dart';
import 'templates/plan_template.dart';
import 'templates/ux_components.dart';

class Ux020110T3Screen extends StatelessWidget {
  const Ux020110T3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlanTemplate(
      appBarTitle: 'Próxima prática',
      banner: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: UxDurationChip('Recomendado para você'),
          ),
          const SizedBox(height: 16),
          UxActivityCard(
            layout: UxActivityCardLayout.hero,
            icon: Icons.card_travel,
            title: 'Conversa – Viagens',
            description: 'Pratique situações reais...',
            badges: const [UxDurationChip('Intermediário'), UxDurationChip('15-20 min')],
          ),
        ],
      ),
      sections: const [
        UxPlanSection(
          title: 'O que você vai praticar',
          items: [
            UxPlanItem(icon: Icons.check, color: Colors.green, title: 'Perguntar informações'),
            UxPlanItem(icon: Icons.check, color: Colors.green, title: 'Dar e entender direções'),
            UxPlanItem(icon: Icons.check, color: Colors.green, title: 'Vocabulário de viagem'),
          ],
        ),
      ],
      ctaLabel: 'Iniciar prática',
    );
  }
}