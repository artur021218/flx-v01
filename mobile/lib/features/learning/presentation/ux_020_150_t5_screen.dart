import 'package:flutter/material.dart';
import 'templates/plan_template.dart';

class Ux020150T5Screen extends StatelessWidget {
  const Ux020150T5Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlanTemplate(
      bodyPadding: const EdgeInsets.all(16),
      appBarTitle: 'Seu plano de evolução',
      banner: const Card(
        child: ListTile(
          leading: Icon(Icons.show_chart),
          title: Text('Plano personalizado'),
          subtitle: Text('Baseado no seu desempenho e objetivos.'),
        ),
      ),
      sections: const [
        UxPlanSection(
          title: 'Próximos marcos',
          items: [
            UxPlanItem(icon: Icons.check_circle, title: 'Concluir Jornada 3', subtitle: '0 / 50 atividades'),
            UxPlanItem(icon: Icons.whatshot, title: 'Alcançar 10 dias de sequência', subtitle: '8 / 10 dias'),
            UxPlanItem(icon: Icons.star, title: 'Ganhar 2.500 XP', subtitle: '1.560 / 2.500 XP'),
          ],
        ),
      ],
      footerCard: const Card(
        child: ListTile(
          title: Text('Foco da semana'),
          subtitle: Text('Melhorar conversação e vocabulário de viagens.'),
        ),
      ),
      ctaLabel: 'Ver plano completo',
      ctaIcon: Icons.arrow_forward,
      outlinedCta: true,
    );
  }
}