import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_fix.dart';

class Ux020130T4Screen extends StatelessWidget {
  const Ux020130T4Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('O que você praticou'), leading: const BackButton()),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          ...[
            {'icon': Icons.chat, 'title': 'Conversações', 'sub': '12 práticas'},
            {'icon': Icons.close, 'title': 'Vocabulário', 'sub': '8 sessões'},
            {'icon': Icons.settings, 'title': 'Gramática', 'sub': '6 práticas'},
            {'icon': Icons.mic, 'title': 'Pronúncia', 'sub': '7 práticas'},
            {'icon': Icons.volume_up, 'title': 'Compreensão auditiva', 'sub': '5 sessões'},
            {'icon': Icons.mic_external_on, 'title': 'Produção oral', 'sub': '5 práticas'},
          ].map((item) => Card(margin: const EdgeInsets.only(bottom: 16), child: ListTile(leading: Icon(item['icon'] as IconData, color: AppColors.primary), title: Text(item['title'] as String), subtitle: Text(item['sub'] as String)))),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(24),
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: AppColors.white),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Ver atividades'), SizedBox(width: 8), Icon(Icons.arrow_forward)]),
        ),
      ),
    );
  }
}
