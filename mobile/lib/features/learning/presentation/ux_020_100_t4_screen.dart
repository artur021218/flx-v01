import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_fix.dart';
import 'templates/plan_template.dart';

class Ux020100T4Screen extends StatelessWidget {
  const Ux020100T4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlanTemplate(
      appBarTitle: 'Plano recomendado',
      banner: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text('Meta escolhida', style: AppTheme.labelSmall),
              const SizedBox(height: 8),
              Text('Viajar com confiança', style: AppTheme.headlineMedium),
            ],
          ),
        ),
      ),
      sections: const [
        UxPlanSection(
          items: [
            UxPlanItem(icon: Icons.info, title: 'Foco principal', subtitle: 'Detalhe do item...'),
            UxPlanItem(icon: Icons.info, title: 'Práticas diárias', subtitle: 'Detalhe do item...'),
            UxPlanItem(icon: Icons.info, title: 'Habilidades', subtitle: 'Detalhe do item...'),
            UxPlanItem(icon: Icons.info, title: 'Próxima revisão', subtitle: 'Detalhe do item...'),
          ],
        ),
      ],
      ctaLabel: 'Começar agora',
    );
  }
}