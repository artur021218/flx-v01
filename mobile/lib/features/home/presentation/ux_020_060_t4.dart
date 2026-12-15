import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020060Jornada2Tela4 extends StatelessWidget {
  const Ux020060Jornada2Tela4({super.key});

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
                  title: 'Análise detalhada',
                  rightLabel: 'Sair',
                  onBack: () => context.go('/ux-020-060-jornada-2-tela-3'),
                ),
                const SizedBox(height: 15),
                const _GrammarTabs(),
                const SizedBox(height: 12),
                const UxPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gramática                                      78/100',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 22),
                      Text(
                        'Pontos fortes',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10),
                      _Check('Uso correto dos tempos verbais'),
                      _Check('Estrutura das frases muito boa'),
                      _Check('Concordância correta'),
                      SizedBox(height: 18),
                      Text(
                        'Oportunidades de melhoria',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10),
                      _Warning('Atenção ao uso de preposições'),
                      _Warning('Evite repetições de palavras'),
                      _Warning('Use conectores para ligar ideias'),
                      SizedBox(height: 18),
                      _GrammarTip(),
                    ],
                  ),
                ),
                
              ],
            ),
          ),
          const UxJourneyBottomNav(active: 'Learning'),
        ],
      ),
    ),
  );
}

class _GrammarTabs extends StatelessWidget {
  const _GrammarTabs();

  @override
  Widget build(BuildContext context) => const Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text('Fluência', style: TextStyle(fontSize: 9)),
      Text('Vocabulário', style: TextStyle(fontSize: 9)),
      Text(
        'Gramática',
        style: TextStyle(
          color: uxPurple,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
      Text('Pronúncia', style: TextStyle(fontSize: 9)),
    ],
  );
}

class _Check extends StatelessWidget {
  final String text;
  const _Check(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: Row(
      children: [
        const Icon(Icons.check_rounded, color: AppColors.success, size: 18),
        const SizedBox(width: 9),
        Text(
          text,
          style: const TextStyle(fontSize: 10, color: AppColors.textMedium),
        ),
      ],
    ),
  );
}

class _Warning extends StatelessWidget {
  final String text;
  const _Warning(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: Row(
      children: [
        const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 18),
        const SizedBox(width: 9),
        Text(
          text,
          style: const TextStyle(fontSize: 10, color: AppColors.textMedium),
        ),
      ],
    ),
  );
}

class _GrammarTip extends StatelessWidget {
  const _GrammarTip();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: uxPurpleSoft,
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Row(
      children: [
        Icon(Icons.lightbulb_outline, color: uxPurple),
        SizedBox(width: 9),
        Expanded(
          child: Text(
            '“Connectores como however, also, because” deixam suas ideias mais claras.',
            style: TextStyle(fontSize: 10, color: AppColors.textMedium),
          ),
        ),
      ],
    ),
  );
}
