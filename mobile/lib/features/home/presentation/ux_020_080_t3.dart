import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020080Tela3 extends StatelessWidget {
  const Ux020080Tela3({super.key});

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
                  title: 'Detalhes da recomendação',
                  onBack: () => context.go('/ux-020-080-tela-2'),
                ),
                const SizedBox(height: 18),
                const UxPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'O que você vai praticar',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 12),
                      _Line('Novas palavras para viagens'),
                      _Line('Expressões úteis em aeroportos e hotéis'),
                      _Line('Construção de respostas mais completas'),
                      _Line('Pronúncia com feedback inteligente'),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const UxPanel(
                  child: Row(
                    children: [
                      Icon(Icons.schedule_rounded, color: uxPurple),
                      SizedBox(width: 10),
                      Text(
                        'Duração estimada: 15–20 min',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                UxPrimaryButton(
                  label: 'Ver mais opções',
                  onPressed: () => context.go('/ux-020-080-tela-4'),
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

class _Line extends StatelessWidget {
  final String text;

  const _Line(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        const Icon(Icons.check_circle_outline, color: uxPurple, size: 17),
        const SizedBox(width: 10),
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
