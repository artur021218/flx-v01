import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_fix.dart';
import 'templates/insight_template.dart';
import 'templates/plan_template.dart';

class Ux020130T5Screen extends StatelessWidget {
  const Ux020130T5Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return InsightTemplate(
      appBarTitle: 'Insights da sua jornada',
      banner: Card(
        color: AppColors.primary,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jornada 3\\nViagens e cotidiano',
                style: AppTheme.titleLarge.copyWith(color: AppColors.white),
              ),
              const SizedBox(height: 8),
              Text(
                'Aprofunde conversas em situações reais do dia a dia.',
                style: AppTheme.bodyMedium.copyWith(color: AppColors.white),
              ),
              const SizedBox(height: 16),
              Chip(
                label: Text(
                  'Intermediário',
                  style: AppTheme.bodySmall.copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      ),
      sections: const [
        UxPlanSection(
          title: 'O que você vai trabalhar',
          items: [
            UxPlanItem(icon: Icons.check, color: Colors.green, title: 'Conversações mais longas'),
            UxPlanItem(icon: Icons.check, color: Colors.green, title: 'Compreensão auditiva avançada'),
            UxPlanItem(icon: Icons.check, color: Colors.green, title: 'Vocabulário de viagens'),
            UxPlanItem(icon: Icons.check, color: Colors.green, title: 'Expressões idiomáticas'),
          ],
        ),
      ],
      footerCard: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text('Comece quando quiser!', style: AppTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                'Seu progresso é salvo e você continua de onde parou.',
                textAlign: TextAlign.center,
                style: AppTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
      ctaLabel: 'Começar Jornada 3',
      ctaIcon: Icons.arrow_forward,
    );
  }
}