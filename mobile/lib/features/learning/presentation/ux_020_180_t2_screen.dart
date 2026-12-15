import 'package:flutter/material.dart';

class Ux020180T2Screen extends StatelessWidget {
  const Ux020180T2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const Icon(Icons.arrow_back), title: const Text('Seu impacto nesta jornada')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.luggage, size: 60, color: Colors.purple),
                    const SizedBox(width: 16),
                    const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Resumo da Jornada 2', style: TextStyle(fontWeight: FontWeight.bold)), Text('Viagens e cotidiano')]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildDetailRow(Icons.access_time, 'Atividades concluídas', '50/50'),
            _buildDetailRow(Icons.access_time, 'Sequências concluídas', '2'),
            _buildDetailRow(Icons.access_time, 'Tempo total de estudo', '9h 15min'),
            _buildDetailRow(Icons.star_border, 'XP total', '2.450 XP'),
            _buildDetailRow(Icons.chat_bubble_outline, 'Conversas realizadas', '18'),
            _buildDetailRow(Icons.trending_up, 'Palavras aprendidas', '156'),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: () {}, child: const Text('Ver detalhes do impacto')),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(2),
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String value) => ListTile(leading: Icon(icon, color: Colors.green), title: Text(title), trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)));
  Widget _buildBottomNav(int index) => BottomNavigationBar(items: const [BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'), BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Learning'), BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Progress'), BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile')], currentIndex: index, selectedItemColor: Colors.purple, unselectedItemColor: Colors.grey, type: BottomNavigationBarType.fixed);
}
