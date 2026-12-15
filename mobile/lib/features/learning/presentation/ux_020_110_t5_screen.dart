import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_fix.dart';

class Ux020110T5Screen extends StatelessWidget {
  const Ux020110T5Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seu desempenho geral')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            SegmentedButton(segments: const [ButtonSegment(value: 0, label: Text('Semana')), ButtonSegment(value: 1, label: Text('Mês')), ButtonSegment(value: 2, label: Text('Tudo'))], selected: const {0}, onSelectionChanged: (v) {}),
            const SizedBox(height: 24),
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Evolução da fluência', style: AppTheme.titleMedium), const SizedBox(height: 16), const SizedBox(height: 150, child: Placeholder()), Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: ['S','T','Q','Q','S','S','D'].map((d) => Text(d)).toList())]))),
            const SizedBox(height: 24),
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Distribuição de habilidades', style: AppTheme.titleMedium), ...['Fluência', 'Vocabulário', 'Gramática', 'Pronúncia'].map((h) => Column(children: [Text(h), const LinearProgressIndicator(value: 0.7)]))]))),
          ],
        ),
      ),
      bottomNavigationBar: Padding(padding: const EdgeInsets.all(24), child: ElevatedButton(onPressed: () {}, child: const Text('Ver relatório completo'))),
    );
  }
}
