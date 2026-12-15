import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_fix.dart';
import 'templates/plan_template.dart';

class Ux020120T3Screen extends StatelessWidget {
  const Ux020120T3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlanTemplate(
      appBarTitle: 'Seu plano atualizado',
      banner: Card(
        color: const Color(0xFFF9FBF9),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Plano ajustado para você\\nBaseado no seu desempenho',
                  style: AppTheme.bodyMedium,
                ),
              ),
              const Icon(Icons.trending_up, color: AppColors.success, size: 32),
            ],
          ),
        ),
      ),
      extras: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Foco da próxima etapa', style: AppTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Fluência em situações reais\\nVamos intensificar conversação e vocabulário funcional.',
              style: AppTheme.bodyMedium,
            ),
          ],
        ),
      ],
      sections: const [
        UxPlanSection(
          title: 'Próximos objetivos',
          items: [
            UxPlanItem(icon: Icons.check, color: AppColors.success, title: 'Praticar conversação diária'),
            UxPlanItem(icon: Icons.check, color: AppColors.success, title: 'Ampliar vocabulário temático'),
            UxPlanItem(icon: Icons.check, color: AppColors.success, title: 'Melhorar pronúncia e fluência'),
          ],
        ),
      ],
      footerCard: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nível atual', style: AppTheme.bodyMedium),
              const SizedBox(height: 8),
              Text('Intermediário 2', style: AppTheme.titleLarge),
              const SizedBox(height: 8),
              const LinearProgressIndicator(value: 0.8),
              Text('1.980 / 2.400 XP', style: AppTheme.bodySmall),
            ],
          ),
        ),
      ),
      ctaLabel: 'Ver detalhes do plano',
      ctaIcon: Icons.arrow_forward,
    );
  }
}