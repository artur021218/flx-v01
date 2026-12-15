import 'package:flutter/material.dart';
import 'templates/progress_advice_template.dart';
import 'templates/ux_components.dart';

class Ux020150T1Screen extends StatelessWidget {
  const Ux020150T1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return ProgressAdviceTemplate(
      bodyPadding: const EdgeInsets.all(16),
      appBarTitle: 'Continue evoluindo',
      title: 'Incrível, Ana! 🎉',
      subtitle: 'Você concluiu a Jornada 2 com dedicação e consistência!',
      hero: const Icon(Icons.emoji_events, size: 120, color: Colors.orange),
      advice: const [
        UxAdviceItem(title: 'Jornadas concluídas', value: '2'),
        UxAdviceItem(title: 'Sequência atual', value: '8 dias 🔥'),
        UxAdviceItem(title: 'XP total', value: '1.560 XP'),
        UxAdviceItem(
          icon: Icons.face,
          iconColor: Colors.purple,
          background: Color(0xFFF3E5F5),
          title:
              'Você está de parabéns! 💜\nA consistência transforma esforço em resultado.\nVamos para o próximo desafio?',
        ),
      ],
      ctaLabel: 'Ver minhas conquistas',
      ctaIcon: Icons.arrow_forward,
      bottomBar: const UxBottomNavBar(),
    );
  }
}