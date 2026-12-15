import 'package:flutter/material.dart';

class Ux020170T3Screen extends StatelessWidget {
  const Ux020170T3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resumo de conquistas'), leading: const Icon(Icons.arrow_back)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Seu desempenho geral', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(height: 150, width: 150, child: Stack(alignment: Alignment.center, children: [CircularProgressIndicator(value: 0.84, strokeWidth: 10, color: Colors.purple), const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('84%', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)), Text('Muito bom!')])])),
            const SizedBox(height: 24),
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [const Icon(Icons.local_fire_department, size: 50, color: Colors.orange), const SizedBox(width: 16), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Pontos totais'), Text('2.450 XP', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))])]))),
            const SizedBox(height: 16),
            _buildStatItem(Icons.alarm, 'Atividades concluídas', '42'),
            _buildStatItem(Icons.playlist_add_check, 'Sequências concluídas', '2'),
            _buildStatItem(Icons.calendar_today, 'Dias de sequência 🔥', '8 dias'),
            _buildStatItem(Icons.timer, 'Tempo total de estudo', '9h 15min'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Ver todas as conquistas'), Icon(Icons.arrow_forward)]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(2),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value) => ListTile(leading: Icon(icon), title: Text(label), trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)));
  Widget _buildBottomNav(int index) => BottomNavigationBar(items: const [BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'), BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Learning'), BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Progress'), BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile')], currentIndex: index, selectedItemColor: Colors.purple, unselectedItemColor: Colors.grey, type: BottomNavigationBarType.fixed);
}
