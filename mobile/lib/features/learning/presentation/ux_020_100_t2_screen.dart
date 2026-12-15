import 'package:flutter/material.dart';
import '../../../core/theme/app_theme_fix.dart';

class Ux020100T2Screen extends StatelessWidget {
  const Ux020100T2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () {}),
        title: const Text('Seu progresso geral'),
        actions: [IconButton(icon: const Icon(Icons.ios_share), onPressed: () {})],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nível atual', style: AppTheme.titleMedium),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(children: [const Icon(Icons.star, color: Colors.blue), const SizedBox(width: 8), Text('Intermediário 2', style: AppTheme.titleMedium)]),
                    const SizedBox(height: 12),
                    const LinearProgressIndicator(value: 0.75),
                    const SizedBox(height: 8),
                    Text('1.200 / 1.600 XP', style: AppTheme.bodySmall),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Desempenho por habilidade', style: AppTheme.titleMedium),
            const SizedBox(height: 16),
            ...['Fluência', 'Vocabulário', 'Gramática', 'Pronúncia'].map((skill) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(skill, style: AppTheme.bodyMedium), Text('90/100', style: AppTheme.bodySmall)]),
                  const SizedBox(height: 4),
                  const LinearProgressIndicator(value: 0.9),
                ],
              ),
            )),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ElevatedButton(
          onPressed: () {},
          child: const Text('Ver detalhes'),
        ),
      ),
    );
  }
}
