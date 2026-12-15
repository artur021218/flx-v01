import 'package:flutter/material.dart';

class Ux020170T2Screen extends StatelessWidget {
  const Ux020170T2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Desafio de sequência'), leading: const Icon(Icons.arrow_back)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sequência ativa', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            const Text('Viagens e cotidiano', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Text('8 / 10 atividades concluídas'),
            const SizedBox(height: 16),
            const LinearProgressIndicator(value: 0.8),
            const SizedBox(height: 32),
            const Text('Próxima atividade', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [ListTile(leading: const Icon(Icons.chat), title: const Text('Conversação – Restaurante'), subtitle: const Text('Intermediário • 15-20 min')), const Text('Pratique situações reais em restaurantes e pedidos.')]))),
            const SizedBox(height: 24),
            const Text('Por que esta atividade?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            _buildCheckItem('Você teve 85% em vocabulário de comidas'),
            _buildCheckItem('Conversação é sua próxima prioridade'),
            _buildCheckItem('Situações reais do dia a dia'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Iniciar atividade'), Icon(Icons.arrow_forward)]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(2),
    );
  }

  Widget _buildCheckItem(String text) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [const Icon(Icons.check, color: Colors.green), const SizedBox(width: 8), Flexible(child: Text(text))]));
  Widget _buildBottomNav(int index) => BottomNavigationBar(items: const [BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'), BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Learning'), BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Progress'), BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile')], currentIndex: index, selectedItemColor: Colors.purple, unselectedItemColor: Colors.grey, type: BottomNavigationBarType.fixed);
}
