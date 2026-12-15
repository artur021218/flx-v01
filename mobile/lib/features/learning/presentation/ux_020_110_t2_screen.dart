import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_fix.dart';
import 'templates/plan_template.dart';

class Ux020110T2Screen extends StatelessWidget {
  const Ux020110T2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlanTemplate(
      appBarTitle: 'Seu plano de aprendizado',
      banner: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.star, size: 40, color: Colors.blue),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Intermediário 2', style: AppTheme.titleLarge),
                  Text('Foco: Fluência & Vocabulário', style: AppTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ),
      extras: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Progresso do plano', style: AppTheme.titleMedium),
            const SizedBox(height: 8),
            Text('56% concluído', style: AppTheme.titleLarge),
            const LinearProgressIndicator(value: 0.56),
            Text('28 / 50 atividades', style: AppTheme.bodySmall),
          ],
        ),
      ],
      sections: const [
        UxPlanSection(
          title: 'Próximos marcos',
          items: [
            UxPlanItem(icon: Icons.check_circle_outline, title: 'Completar 30 atividades', value: '+ XP'),
            UxPlanItem(icon: Icons.check_circle_outline, title: 'Sequência de 7 dias', value: '+ XP'),
            UxPlanItem(icon: Icons.check_circle_outline, title: 'Falar por 10 min seguidos', value: '+ XP'),
          ],
        ),
      ],
      ctaLabel: 'Ver plano completo',
    );
  }
}