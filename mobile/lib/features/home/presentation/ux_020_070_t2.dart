import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020070Tela2 extends StatelessWidget {
  const Ux020070Tela2({super.key});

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
                  title: 'O que você praticou',
                  onBack: () => context.go('/ux-020-070-tela-1'),
                ),
                const SizedBox(height: 17),
                const UxPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tópico',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.travel_explore, color: uxPurple, size: 27),
                          SizedBox(width: 12),
                          Text(
                            'Descreva um destino que\nvocê já visitou',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const UxPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Competências trabalhadas',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 16),
                      _Bar('Fluência', .9, '90/100'),
                      _Bar('Vocabulário', .82, '82/100'),
                      _Bar('Gramática', .78, '78/100', orange: true),
                      _Bar('Pronúncia', .88, '88/100'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const UxPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Atividades realizadas',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 12),
                      _Done('Fala gravada'),
                      _Done('Análise de vocabulário'),
                      _Done('Análise gramatical'),
                      _Done('Feedback da IA'),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                UxPrimaryButton(
                  label: 'Ver detalhes do feedback',
                  onPressed: () => context.go('/ux-020-070-tela-3'),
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

class _Bar extends StatelessWidget {
  final String label;
  final double value;
  final String score;
  final bool orange;

  const _Bar(this.label, this.value, this.score, {this.orange = false});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
            ),
            Text(score, style: const TextStyle(fontSize: 9)),
          ],
        ),
        const SizedBox(height: 5),
        LinearProgressIndicator(
          value: value,
          minHeight: 5,
          color: orange ? Colors.orange : AppColors.success,
          backgroundColor: uxPurpleSoft,
        ),
      ],
    ),
  );
}

class _Done extends StatelessWidget {
  final String text;

  const _Done(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        const Icon(
          Icons.check_circle_outline,
          color: AppColors.success,
          size: 17,
        ),
        const SizedBox(width: 9),
        Text(
          text,
          style: const TextStyle(fontSize: 10, color: AppColors.textMedium),
        ),
      ],
    ),
  );
}
