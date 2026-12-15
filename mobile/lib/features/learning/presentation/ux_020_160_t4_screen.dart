import 'package:flutter/material.dart';

class Ux020160T4Screen extends StatelessWidget {
  const Ux020160T4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feedback instantâneo'), leading: const Icon(Icons.arrow_back)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Muito bem, Ana! 👏', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Text('Seu desempenho nesta resposta'),
            const SizedBox(height: 24),
            SizedBox(height: 150, width: 150, child: Stack(alignment: Alignment.center, children: [CircularProgressIndicator(value: 0.88, strokeWidth: 10, color: Colors.purple), const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('88%', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)), Text('Excelente!')])])),
            const SizedBox(height: 24),
            const Text('Análise da sua fala', style: TextStyle(fontWeight: FontWeight.bold)),
            _buildBar('Fluência', 0.92),
            _buildBar('Vocabulário', 0.85),
            _buildBar('Gramática', 0.84),
            _buildBar('Pronúncia', 0.90),
            const SizedBox(height: 24),
            const Align(alignment: Alignment.centerLeft, child: Text('Destaques positivos', style: TextStyle(fontWeight: FontWeight.bold))),
            _buildCheckItem('Frase clara e objetiva'),
            _buildCheckItem('Vocabulário adequado'),
            _buildCheckItem('Pronúncia muito boa'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Ver resumo da prática'), Icon(Icons.arrow_forward)]),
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

  Widget _buildBar(String label, double value) => Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label), Text('${(value * 100).toInt()}%')]), LinearProgressIndicator(value: value)]);
  Widget _buildCheckItem(String text) => Row(children: [const Icon(Icons.check, color: Colors.green), const SizedBox(width: 8), Text(text)]);
}
