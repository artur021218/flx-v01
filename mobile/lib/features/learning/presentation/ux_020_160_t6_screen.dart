import 'package:flutter/material.dart';

class Ux020160T6Screen extends StatelessWidget {
  const Ux020160T6Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Próximos desafios'), leading: const Icon(Icons.arrow_back)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: Colors.purple[50],
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(children: [Text('Desafios desbloqueados!', style: TextStyle(fontWeight: FontWeight.bold)), Text('Continue evoluindo e desbloqueie mais conquistas.')]),
              ),
            ),
            const SizedBox(height: 24),
            const Align(alignment: Alignment.centerLeft, child: Text('Desafios recomendados para você', style: TextStyle(fontWeight: FontWeight.bold))),
            _buildChallengeItem('Conversação – Restaurante', 'Intermediário', '15-20 min', Icons.chat),
            _buildChallengeItem('Vocabulário – Comidas', 'Intermediário', '10-15 min', Icons.restaurant),
            _buildChallengeItem('Pronúncia – Entonação', 'Intermediário', '10-15 min', Icons.mic),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('Desafio de sequência'),
                    const Text('Complete 3 atividades hoje para manter sua sequência ativa!'),
                    const Text('2 / 3 concluídas'),
                    const LinearProgressIndicator(value: 0.66),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Ver todos os desafios'), Icon(Icons.arrow_forward)]),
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

  Widget _buildChallengeItem(String title, String level, String duration, IconData icon) => ListTile(leading: Icon(icon), title: Text(title), subtitle: Text('$level • $duration'));
}
