import 'package:flutter/material.dart';

class Ux020170T4Screen extends StatelessWidget {
  const Ux020170T4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Conquistas desbloqueadas'), leading: const Icon(Icons.arrow_back)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.star, size: 100, color: Colors.orange),
            const Text('Nova conquista!', style: TextStyle(fontWeight: FontWeight.bold)),
            const Text('Explorador', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text('Completou 40 atividades'),
            const Text('+ 200 XP', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple)),
            const SizedBox(height: 32),
            const Align(alignment: Alignment.centerLeft, child: Text('Outras conquistas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
            const SizedBox(height: 16),
            _buildAchievement('Foco diário', 'Estudou 7 dias seguidos', '+ 150 XP', Icons.local_fire_department, Colors.orange),
            _buildAchievement('Conversador', 'Fez 20 conversas', '+ 100 XP', Icons.chat, Colors.purple),
            _buildAchievement('Vocabulário em ação', 'Aprendeu 150 palavras', '+ 150 XP', Icons.school, Colors.green),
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

  Widget _buildAchievement(String title, String subtitle, String reward, IconData icon, Color color) => Card(margin: const EdgeInsets.symmetric(vertical: 8), child: ListTile(leading: Icon(icon, color: color), title: Text(title), subtitle: Text(subtitle), trailing: Text(reward, style: const TextStyle(fontWeight: FontWeight.bold))));
  Widget _buildBottomNav(int index) => BottomNavigationBar(items: const [BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'), BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Learning'), BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Progress'), BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile')], currentIndex: index, selectedItemColor: Colors.purple, unselectedItemColor: Colors.grey, type: BottomNavigationBarType.fixed);
}
