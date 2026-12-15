import 'package:flutter/material.dart';

class Ux020160T5Screen extends StatelessWidget {
  const Ux020160T5Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resumo da prática'), leading: const Icon(Icons.arrow_back)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.luggage, size: 50),
                    const SizedBox(width: 16),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Conversação – Viagens', style: TextStyle(fontWeight: FontWeight.bold)), const Text('Intermediário • 15-20 min')]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Align(alignment: Alignment.centerLeft, child: Text('Seu desempenho', style: TextStyle(fontWeight: FontWeight.bold))),
            _buildStatRow(Icons.timer, 'Pontuação geral', '88%'),
            _buildStatRow(Icons.check_circle, 'Respostas corretas', '5 / 6'),
            _buildStatRow(Icons.access_time, 'Tempo total', '17 min'),
            _buildStatRow(Icons.bookmark, 'Novas palavras', '8'),
            const SizedBox(height: 24),
            const Align(alignment: Alignment.centerLeft, child: Text('O que você aprendeu', style: TextStyle(fontWeight: FontWeight.bold))),
            _buildCheckItem('Como fazer check-in no hotel'),
            _buildCheckItem('Como pedir e dar informações'),
            _buildCheckItem('Vocabulário de transporte'),
            const SizedBox(height: 24),
            const Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [Text('⭐ +120 XP'), Text('🔥 2 dias de sequência')]),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Próximo passo'), Icon(Icons.arrow_forward)]),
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
        currentIndex: 2,
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  Widget _buildStatRow(IconData icon, String label, String value) => ListTile(leading: Icon(icon), title: Text(label), trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)));
  Widget _buildCheckItem(String text) => Row(children: [const Icon(Icons.check, color: Colors.green), const SizedBox(width: 8), Text(text)]);
}
