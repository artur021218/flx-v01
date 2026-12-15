import 'package:flutter/material.dart';
import 'templates/plan_template.dart';
import 'templates/ux_components.dart';

class Ux020120T4Screen extends StatelessWidget {
  const Ux020120T4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlanTemplate(
      appBarTitle: 'Recomendado para você',
      banner: UxActivityCard(
        label: 'Próxima atividade sugerida',
        icon: Icons.mic,
        title: 'Conversação – Restaurantes',
        subtitle: 'Peça, compreenda e responda em um restaurante.',
        badges: const [UxDurationChip('Intermediário'), UxDurationChip('15-20 min')],
      ),
      sections: const [
        UxPlanSection(
          title: 'Por que recomendamos?',
          items: [
            UxPlanItem(icon: Icons.check, color: Colors.green, title: 'Você mostrou dificuldade com diálogos em restaurantes.'),
            UxPlanItem(icon: Icons.check, color: Colors.green, title: 'Praticar isso agora vai melhorar sua confiança.'),
            UxPlanItem(icon: Icons.check, color: Colors.green, title: 'Situações reais do dia a dia!'),
          ],
        ),
        UxPlanSection(
          title: 'Ou escolha outra atividade',
          carded: true,
          items: [
            UxPlanItem(
              icon: Icons.shield,
              title: 'Vocabulário - Comidas',
              subtitle: '10-15 min',
              trailing: Icon(Icons.chevron_right),
            ),
            UxPlanItem(
              icon: Icons.mic,
              title: 'Pronúncia - Sons do inglês',
              subtitle: '10-15 min',
              trailing: Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
      ctaLabel: 'Iniciar recomendada',
      ctaIcon: Icons.arrow_forward,
      secondaryLabel: 'Escolher outra atividade',
    );
  }
}