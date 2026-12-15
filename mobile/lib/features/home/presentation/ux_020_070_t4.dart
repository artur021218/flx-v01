import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020070Tela4 extends StatelessWidget {
  const Ux020070Tela4({super.key});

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
                  title: 'Recomendado para você',
                  onBack: () => context.go('/ux-020-070-tela-3'),
                ),
                const SizedBox(height: 17),
                const UxPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Próximo tópico sugerido',
                        style: TextStyle(
                          color: uxPurple,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Fale sobre uma experiência\ninesquecível',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 10),
                      Row(
                        children: [
                          Chip(label: Text('Intermediário')),
                          SizedBox(width: 8),
                          Chip(label: Text('15–20 min')),
                          Spacer(),
                          Text('💡', style: TextStyle(fontSize: 43)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const UxSectionTitle('Por que este tópico?'),
                const SizedBox(height: 8),
                const Text(
                  'Este conteúdo ajuda a ampliar seu vocabulário emocional\ne a usar conectores de forma natural.',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textMedium,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                const UxSectionTitle('Você vai praticar'),
                const SizedBox(height: 9),
                const _PracticeLine('Contar histórias com mais detalhes'),
                const _PracticeLine('Expressar sentimentos e emoções'),
                const _PracticeLine('Conectores e sequências lógicas'),
                const _PracticeLine('Vocabulário de experiências'),
                const SizedBox(height: 16),
                const UxPanel(
                  child: Row(
                    children: [
                      Icon(Icons.chat_bubble_outline, color: uxPurple),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Prévia do que vem por aí. Diálogos reais, exercícios de fala e feedback inteligente da IA.',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textMedium,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                UxPrimaryButton(
                  label: 'Iniciar próximo tópico',
                  onPressed: () => context.go('/ux-020-070-tela-5'),
                ),
                Center(
                  child: TextButton(
                    onPressed: () => context.go('/ux-020-080-tela-1'),
                    child: const Text('Pular por agora'),
                  ),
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

class _PracticeLine extends StatelessWidget {
  final String text;

  const _PracticeLine(this.text);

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
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 10, color: AppColors.textMedium),
          ),
        ),
      ],
    ),
  );
}
