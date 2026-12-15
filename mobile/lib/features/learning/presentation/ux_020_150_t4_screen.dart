import 'package:flutter/material.dart';

class Ux020150T4Screen extends StatelessWidget {
  const Ux020150T4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Desafios diários para você'), leading: const Icon(Icons.arrow_back)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(child: ListTile(leading: const Icon(Icons.flag, color: Colors.green), title: const Text('Desafio de hoje'), subtitle: const Text('Fale por 2 minutos sobre sua viagem dos sonhos.'))),
          ...[
            {'title': 'Microdesafio', 'sub': 'Aprenda 10 palavras novas', 'time': '5 min', 'icon': Icons.abc},
            {'title': 'Pronúncia', 'sub': 'Pratique sons longos', 'time': '10 min', 'icon': Icons.mic},
            {'title': 'Escuta ativa', 'sub': 'Ouça e repita', 'time': '8 min', 'icon': Icons.volume_up},
            {'title': 'Gramática', 'sub': 'Complete 5 frases', 'time': '7 min', 'icon': Icons.book},
          ].map((d) => ListTile(leading: Icon(d['icon'] as IconData), title: Text(d['title'] as String), subtitle: Text('${d['sub']}\n${d['time']}'))),
          const Card(child: ListTile(title: Text('Bônus de sequência'), subtitle: Text('Complete todos os desafios de hoje e ganhe +100 XP extra!'))),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: () {}, child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Começar desafios'), Icon(Icons.arrow_forward)])),
        ],
      ),
    );
  }
}
