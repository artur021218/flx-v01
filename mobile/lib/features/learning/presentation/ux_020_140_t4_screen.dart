import 'package:flutter/material.dart';
import 'templates/progress_advice_template.dart';
import 'templates/ux_components.dart';

class Ux020140T4Screen extends StatelessWidget {
  const Ux020140T4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProgressAdviceTemplate(
      bodyPadding: const EdgeInsets.all(16),
      appBarTitle: 'Preparado para o próximo desafio?',
      title: 'Continue sua evolução!',
      subtitle: 'A consistência é o que transforma esforço em fluência.',
      hero: const Icon(Icons.pie_chart, size: 150),
      advice: const [
        UxAdviceItem(
          icon: Icons.timer,
          title: 'Pratique 15 min por dia',
          subtitle: 'Pequenas ações geram grandes resultados.',
        ),
        UxAdviceItem(
          icon: Icons.language,
          title: 'Use o inglês em situações reais',
          subtitle: 'Converse, escute e pense em inglês.',
        ),
        UxAdviceItem(
          icon: Icons.favorite,
          title: 'Celebre cada conquista',
          subtitle: 'Cada passo importa!',
        ),
      ],
      ctaLabel: 'Escolher Jornada 3',
      ctaIcon: Icons.arrow_forward,
    );
  }
}