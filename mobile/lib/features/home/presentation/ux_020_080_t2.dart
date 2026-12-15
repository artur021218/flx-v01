import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020080Tela2 extends StatelessWidget {
  const Ux020080Tela2({super.key});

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
                  title: 'Recomendação principal',
                  onBack: () => context.go('/ux-020-080-tela-1'),
                ),
                const SizedBox(height: 18),
                UxGradientHero(
                  title: 'Expandir vocabulário\nde viagens ✈️',
                  subtitle:
                      'Aprenda novas palavras, conectores e respostas mais naturais.',
                  buttonLabel: 'Continuar',
                  onPressed: () => context.go('/ux-020-080-tela-3'),
                ),
                const SizedBox(height: 14),
                const UxPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Por que esta recomendação?',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Baseada no seu desempenho recente, esta atividade reforça vocabulário e melhora confiança em situações reais.',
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
                  label: 'Ver detalhes da recomendação',
                  onPressed: () => context.go('/ux-020-080-tela-3'),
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
