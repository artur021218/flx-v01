import 'package:flutter/material.dart';

class Ux020160T2Screen extends StatelessWidget {
  const Ux020160T2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes da atividade'), leading: const Icon(Icons.arrow_back)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('Conversação – Viagens', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const Text('Intermediário', style: TextStyle(color: Colors.purple)),
                    const Text('15-20 min'),
                    const SizedBox(height: 16),
                    const Placeholder(fallbackHeight: 100),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('O que você vai praticar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            _buildCheckItem('Perguntar e dar direções'),
            _buildCheckItem('Fazer check-in no hotel'),
            _buildCheckItem('Falar sobre transporte'),
            _buildCheckItem('Resolver imprevistos'),
            const SizedBox(height: 24),
            const Text('Tópicos abordados', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['Viagens', 'Direções', 'Hotel', 'Transporte'].map((t) => Chip(label: Text(t))).toList(),
            ),
            const SizedBox(height: 24),
            const Text('Como funciona', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            const Text('Você conversa com a IA em situações reais. Ela responde e te dá feedback imediato para você evoluir.'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Iniciar atividade'), Icon(Icons.arrow_forward)]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Learning'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Progress'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: 1,
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  Widget _buildCheckItem(String text) => Row(children: [const Icon(Icons.check, color: Colors.green), const SizedBox(width: 8), Text(text)]);
}
