import 'package:flutter/material.dart';

class Ux020170T5Screen extends StatelessWidget {
  const Ux020170T5Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seu perfil de evolução'), leading: const Icon(Icons.arrow_back)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Nível atual'),
            ListTile(leading: const Icon(Icons.shield, size: 40, color: Colors.blue), title: const Text('Intermediário 2', style: TextStyle(fontWeight: FontWeight.bold))),
            const LinearProgressIndicator(value: 0.8),
            const Text('2.450 / 3.000 XP'),
            const Text('Faltam 550 XP para Intermediário 3'),
            const SizedBox(height: 24),
            _buildSection('Suas forças', [Icons.check, Icons.check, Icons.check], ['Vocabulário muito bom', 'Pronúncia em evolução', 'Gramática consistente'], Colors.green),
            _buildSection('Pontos de melhoria', [Icons.close, Icons.close], ['Conversação mais natural', 'Escuta em ambientes reais'], Colors.red),
            const SizedBox(height: 24),
            const Text('Recomendação personalizada', style: TextStyle(fontWeight: FontWeight.bold)),
            const Text('Foque em conversas longas e escuta ativa para o próximo nível.'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Ver plano personalizado'), Icon(Icons.arrow_forward)]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(2),
    );
  }

  Widget _buildSection(String title, List<IconData> icons, List<String> items, Color color) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), ...List.generate(items.length, (i) => ListTile(leading: Icon(icons[i], color: color), title: Text(items[i])))]);
  Widget _buildBottomNav(int index) => BottomNavigationBar(items: const [BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'), BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Learning'), BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Progress'), BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile')], currentIndex: index, selectedItemColor: Colors.purple, unselectedItemColor: Colors.grey, type: BottomNavigationBarType.fixed);
}
