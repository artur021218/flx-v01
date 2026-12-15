import 'package:flutter/material.dart';
import 'templates/plan_template.dart';
import 'templates/ux_components.dart';

class Ux020100T3Screen extends StatelessWidget {
  const Ux020100T3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlanTemplate(
      appBarTitle: 'Escolha sua próxima meta',
      sections: const [
        UxPlanSection(
          title: 'Metas sugeridas para você',
          items: [
            UxPlanItem(
              icon: Icons.flight,
              title: 'Viajar com confiança',
              subtitle: 'Descrição da meta aqui...',
              badges: [UxDurationChip('Intermediário'), UxDurationChip('15-20 min/dia')],
            ),
            UxPlanItem(
              icon: Icons.work,
              title: 'Inglês para carreira',
              subtitle: 'Descrição da meta aqui...',
              badges: [UxDurationChip('Intermediário'), UxDurationChip('15-20 min/dia')],
            ),
            UxPlanItem(
              icon: Icons.chat,
              title: 'Conversas naturais',
              subtitle: 'Descrição da meta aqui...',
              badges: [UxDurationChip('Intermediário'), UxDurationChip('15-20 min/dia')],
            ),
          ],
        ),
      ],
      ctaLabel: 'Escolher meta',
    );
  }
}