import 'package:flutter/material.dart';

class Ux020170T6Screen extends StatelessWidget {
  const Ux020170T6Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Próxima sequência'), leading: const Icon(Icons.arrow_back)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: Colors.purple,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text('Próxima sequência', style: TextStyle(color: Colors.white70)),
                    const Text('Trabalho e carreira', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    const Text('10 atividades', style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 16),
                    Text('Comunicação profissional para reuniões, apresentações e negociações.', style: TextStyle(color: Colors.white), textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: () {}, child: const Text('Ver sequência')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Align(alignment: Alignment.centerLeft, child: Text('O que você vai desenvolver', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
            _buildCheckItem('Reuniões e apresentações'),
            _buildCheckItem('E-mails e mensagens profissionais'),
            _buildCheckItem('Negociação e persuasão'),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: () {},
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Ir para Home'), Icon(Icons.home)]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(2),
    );
  }

  Widget _buildCheckItem(String text) => ListTile(leading: const Icon(Icons.check, color: Colors.green), title: Text(text));
  Widget _buildBottomNav(int index) => BottomNavigationBar(items: const [BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'), BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Learning'), BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Progress'), BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile')], currentIndex: index, selectedItemColor: Colors.purple, unselectedItemColor: Colors.grey, type: BottomNavigationBarType.fixed);
}
