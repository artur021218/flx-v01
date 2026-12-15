import 'package:flutter/material.dart';

class Ux020180T3Screen extends StatelessWidget {
  const Ux020180T3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const Icon(Icons.arrow_back), title: const Text('Seu desempenho geral')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Stack(alignment: Alignment.center, children: [SizedBox(width: 200, height: 200, child: CircularProgressIndicator(value: 0.86, strokeWidth: 10, color: Colors.blue)), Column(children: [const Text('86%', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)), const Text('Desempenho geral', style: TextStyle(fontSize: 12)), const Text('Excelente!', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green))])]),
            const SizedBox(height: 32),
            const Align(alignment: Alignment.centerLeft, child: Text('Por habilidade', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
            const SizedBox(height: 16),
            _buildSkillBar('Fluência', 0.88),
            _buildSkillBar('Vocabulário', 0.85),
            _buildSkillBar('Gramática', 0.82),
            _buildSkillBar('Pronúncia', 0.84),
            _buildSkillBar('Compreensão auditiva', 0.87),
            const SizedBox(height: 32),
            ElevatedButton(onPressed: () {}, child: const Text('Ver evolução completa')),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(2),
    );
  }

  Widget _buildSkillBar(String label, double progress) => Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: const TextStyle(fontWeight: FontWeight.bold)), Text('${(progress * 100).toInt()}%')]), const SizedBox(height: 8), LinearProgressIndicator(value: progress, color: Colors.blue), const SizedBox(height: 16)]);
  Widget _buildBottomNav(int index) => BottomNavigationBar(items: const [BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'), BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Learning'), BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Progress'), BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile')], currentIndex: index, selectedItemColor: Colors.purple, unselectedItemColor: Colors.grey, type: BottomNavigationBarType.fixed);
}
