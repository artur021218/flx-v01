import 'package:flutter/material.dart';
import 'templates/next_level_template.dart';

class Ux020150T6Screen extends StatelessWidget {
  const Ux020150T6Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return NextLevelTemplate(
      bodyPadding: const EdgeInsets.all(16),
      appBarAction: const Icon(Icons.close),
      title: 'Prontos para o próximo nível?',
      subtitle:
          'O próximo nível te espera! 🚀\nCada jornada te leva mais longe.\nContinue praticando hoje e veja sua evolução acelerar!',
      hero: const Icon(Icons.rocket_launch, size: 200),
      primaryCtaLabel: 'Escolher próximo desafio',
      primaryCtaIcon: Icons.arrow_forward,
      secondaryCtaLabel: 'Ir para Home',
    );
  }
}