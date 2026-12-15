import 'package:flutter/material.dart';

class Ux020180T5Screen extends StatelessWidget {
  const Ux020180T5Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const Icon(Icons.arrow_back), title: const Text('Próximo passo sugerido')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: Colors.teal,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text('Próxima experiência', style: TextStyle(color: Colors.white)),
                    const Text('Trabalho e carreira', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    const Icon(Icons.work, size: 80, color: Colors.white),
                    const SizedBox(height: 16),
                    const Text('Intermediário 2', style: TextStyle(color: Colors.white, backgroundColor: Colors.white24)),
                    const SizedBox(height: 16),
                    const Text('Prepare-se para situações do mundo profissional com mais confiança.', style: TextStyle(color: Colors.white), textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildFeatureItem('10 atividades'),
            _buildFeatureItem('Novas conversas e vocabulário'),
            _buildFeatureItem('Comunicação profissional'),
            _buildFeatureItem('Apresentações e reuniões'),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: () {}, child: const Text('Começar nova experiência')),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(2),
    );
  }

  Widget _buildFeatureItem(String text) => ListTile(leading: const Icon(Icons.star_border, color: Colors.green), title: Text(text));
  Widget _buildBottomNav(int index) => BottomNavigationBar(items: const [BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'), BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Learning'), BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Progress'), BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile')], currentIndex: index, selectedItemColor: Colors.purple, unselectedItemColor: Colors.grey, type: BottomNavigationBarType.fixed);
}
