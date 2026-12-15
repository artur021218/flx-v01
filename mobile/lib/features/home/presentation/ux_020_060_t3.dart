import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020060Jornada2Tela3 extends StatelessWidget {
  const Ux020060Jornada2Tela3({super.key});

  @override
  Widget build(BuildContext context) => _VocabularyScaffold(
    previous: '/ux-020-060-jornada-2-tela-2',
    next: '/ux-020-060-jornada-2-tela-4',
    child: const [
      Text(
        'Vocabulário                                      82/100',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      SizedBox(height: 22),
      Text(
        'Palavras fortes que você usou',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
      SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          Chip(label: Text('explore')),
          Chip(label: Text('culture')),
          Chip(label: Text('traditional')),
          Chip(label: Text('travel')),
          Chip(label: Text('destination')),
        ],
      ),
      SizedBox(height: 20),
      Text(
        'Sugestões para expandir',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
      SizedBox(height: 10),
      _Suggestion('instead of “a lot of” use “many”'),
      _Suggestion('instead of “very good” use “excellent”'),
      _Suggestion('use more specific adjectives'),
      SizedBox(height: 16),
      _TipBox(
        text:
            'Tente usar expressões mais específicas para deixar sua fala mais rica.',
      ),
    ],
  );
}

class _VocabularyScaffold extends StatelessWidget {
  final String previous;
  final String next;
  final List<Widget> child;
  const _VocabularyScaffold({
    required this.previous,
    required this.next,
    required this.child,
  });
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
                  onBack: () => context.go(previous),
                ),
                const SizedBox(height: 15),
                const _AnalysisTabs(active: 'Vocabulário'),
                const SizedBox(height: 12),
                UxPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: child,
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

class _AnalysisTabs extends StatelessWidget {
  final String active;
  const _AnalysisTabs({required this.active});
  @override
  Widget build(BuildContext context) => const Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text('Fluência', style: TextStyle(fontSize: 9)),
      Text(
        'Vocabulário',
        style: TextStyle(
          color: uxPurple,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
      Text('Gramática', style: TextStyle(fontSize: 9)),
      Text('Pronúncia', style: TextStyle(fontSize: 9)),
    ],
  );
}

class _Suggestion extends StatelessWidget {
  final String text;
  const _Suggestion(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Chip(
      label: Text(text, style: const TextStyle(color: uxPurple, fontSize: 9)),
    ),
  );
}

class _TipBox extends StatelessWidget {
  final String text;
  const _TipBox({required this.text});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: uxPurpleSoft,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(Icons.lightbulb_outline, color: uxPurple),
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
