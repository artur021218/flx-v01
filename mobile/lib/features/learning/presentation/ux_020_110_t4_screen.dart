import 'package:flutter/material.dart';
import 'templates/insight_template.dart';
import 'templates/plan_template.dart';
import 'templates/ux_components.dart';

class Ux020110T4Screen extends StatelessWidget {
  const Ux020110T4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return InsightTemplate(
      appBarTitle: 'Dicas para o próximo passo',
      aiCard: UxAiCard(
        title: 'Dica da IA',
        message: 'Foque em ouvir com atenção...',
      ),
      sections: const [
        UxPlanSection(
          title: 'Estratégias que funcionam',
          items: [
            UxPlanItem(icon: Icons.timer, title: 'Ouça o contexto completo'),
            UxPlanItem(icon: Icons.timer, title: 'Use frases conectadas'),
            UxPlanItem(icon: Icons.timer, title: 'Pratique 10-15 min por dia'),
            UxPlanItem(icon: Icons.timer, title: 'Revise vocabulário novo'),
          ],
        ),
      ],
      quote: '"A fluência não é um dom, é um hábito."\\n- FlyLang',
      ctaLabel: 'Entendi, vamos lá!',
    );
  }
}