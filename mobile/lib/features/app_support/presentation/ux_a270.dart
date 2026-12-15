import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_theme.dart';

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Icon(Icons.help_outline, size: 80, color: AppColors.primary),
              Text('Perguntas frequentes', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              ...['Como funciona o FlyLang?', 'Como a IA avalia minha fala?', 'Quais idiomas o app suporta?', 'Posso usar offline?'].map((e) => Card(child: ListTile(title: Text(e), trailing: const Icon(Icons.chevron_right)))),
              TextButton(onPressed: () {}, child: const Text('VER MAIS PERGUNTAS')),
            ],
          ),
        ),
      ),
    );
  }
}
