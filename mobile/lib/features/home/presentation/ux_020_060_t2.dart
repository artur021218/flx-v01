import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import 'ux_jornada_2_mockup_widgets.dart';

class Ux020060Jornada2Tela2 extends StatelessWidget {
  const Ux020060Jornada2Tela2({super.key});

  @override
  Widget build(BuildContext context) => _AnalysisScaffold(
    title: 'Fluência',
    previous: '/ux-020-060-jornada-2-tela-1',
    next: '/ux-020-060-jornada-2-tela-3',
    tab: 'Fluência',
    content: const [
      Text(
        'Fluência                                      90/100',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      SizedBox(height: 22),
      UxWaveform(),
      SizedBox(height: 16),
      Text(
        'Sua fala teve um bom ritmo e poucas pausas.\nContinue assim!',
        style: TextStyle(
          fontSize: 10,
          color: AppColors.textMedium,
          height: 1.4,
        ),
      ),
      SizedBox(height: 22),
      _Metric(label: 'Ritmo da fala', value: 'Bom', progress: .75),
      _Metric(label: 'Pausas', value: '2', progress: null),
      _Metric(label: 'Tempo de fala', value: '48s', progress: .75),
      SizedBox(height: 18),
      _Tip(
        text:
            'Tente conectar ainda mais suas ideias para parecer ainda mais natural.',
      ),
    ],
  );
}

class _AnalysisScaffold extends StatelessWidget {
  final String title;
  final String previous;
  final String next;
  final String tab;
  final List<Widget> content;
  const _AnalysisScaffold({
    required this.title,
    required this.previous,
    required this.next,
    required this.tab,
    required this.content,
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
                const _Tabs(),
                const SizedBox(height: 12),
                UxPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: content,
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

class _Tabs extends StatelessWidget {
  const _Tabs();
  @override
  Widget build(BuildContext context) => const Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        'Fluência',
        style: TextStyle(
          color: uxPurple,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
      Text('Vocabulário', style: TextStyle(fontSize: 9)),
      Text('Gramática', style: TextStyle(fontSize: 9)),
      Text('Pronúncia', style: TextStyle(fontSize: 9)),
    ],
  );
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final double? progress;
  const _Metric({
    required this.label,
    required this.value,
    required this.progress,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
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
            Text(
              value,
              style: const TextStyle(fontSize: 10, color: AppColors.success),
            ),
          ],
        ),
        if (progress != null) ...[
          const SizedBox(height: 7),
          LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            color: uxPurple,
            backgroundColor: uxPurpleSoft,
          ),
        ],
      ],
    ),
  );
}

class _Tip extends StatelessWidget {
  final String text;
  const _Tip({required this.text});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: uxPurpleSoft,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(Icons.lightbulb_outline, color: uxPurple),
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
