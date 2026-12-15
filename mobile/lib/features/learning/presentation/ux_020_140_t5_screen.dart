import 'package:flutter/material.dart';

class Ux020140T5Screen extends StatelessWidget {
  const Ux020140T5Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resumo da Jornada 2'), leading: const Icon(Icons.arrow_back)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(child: ListTile(leading: const Icon(Icons.check_circle, color: Colors.green), title: const Text('Concluída com sucesso!'), subtitle: const Text('Parabéns por sua dedicação.'))),
            const SizedBox(height: 16),
            const Text('Seu desempenho'),
            ...[
              {'label': 'Atividades concluídas', 'value': '50 / 50', 'progress': 1.0},
              {'label': 'Fluência', 'value': '78%', 'progress': 0.78},
              {'label': 'Vocabulário', 'value': '82%', 'progress': 0.82},
              {'label': 'Gramática', 'value': '72%', 'progress': 0.72},
              {'label': 'Pronúncia', 'value': '76%', 'progress': 0.76},
            ].map((item) => Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(item['label'] as String), Text(item['value'] as String)]), LinearProgressIndicator(value: item['progress'] as double), const SizedBox(height: 8)])),
            const SizedBox(height: 16),
            Card(child: ListTile(leading: const Icon(Icons.whatshot), title: const Text('780 XP'), trailing: const Icon(Icons.emoji_events), subtitle: const Text('4 badges'))),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Ver certificado'), Icon(Icons.arrow_forward)]),
            ),
          ],
        ),
      ),
    );
  }
}
