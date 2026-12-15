import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020080Tela1 extends StatelessWidget {
  const Ux020080Tela1({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.grey_100,
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
              children: [
                UxJourneyHeader(
                  title: 'Home personalizada',
                  back: false,
                  onBack: () => context.go('/home'),
                ),
                const SizedBox(height: 18),
                UxGradientHero(
                  title: 'Continue sua evolução\ncom a Jornada 2',
                  subtitle:
                      'Você terminou uma etapa. Veja recomendações baseadas no seu desempenho.',
                  buttonLabel: 'Ver recomendações',
                  onPressed: () => context.go('/ux-020-080-tela-2'),
                ),
                const SizedBox(height: 16),
                const UxSectionTitle('Resumo rápido'),
                const SizedBox(height: 10),
                const Row(
                  children: [
                    _QuickStat('XP hoje', '+20'),
                    SizedBox(width: 8),
                    _QuickStat('Sequência', '3 dias'),
                    SizedBox(width: 8),
                    _QuickStat('Nível', 'Interm. 2'),
                  ],
                ),
                const SizedBox(height: 16),
                const UxPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sugestão da IA',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Seu próximo melhor passo é praticar vocabulário e fluência em contextos de viagem.',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textMedium,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                UxPrimaryButton(
                  label: 'Ver próxima sugestão',
                  onPressed: () => context.go('/ux-020-080-tela-2'),
                ),
              ],
            ),
          ),
          const UxJourneyBottomNav(active: 'Home'),
        ],
      ),
    ),
  );
}

class _QuickStat extends StatelessWidget {
  final String label;
  final String value;

  const _QuickStat(this.label, this.value);

  @override
  Widget build(BuildContext context) => Expanded(
    child: UxPanel(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 9, color: AppColors.textMedium),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}
