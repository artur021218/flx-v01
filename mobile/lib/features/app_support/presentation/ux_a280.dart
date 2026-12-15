import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_theme.dart';

class UxAboutScreen extends StatelessWidget {
  const UxAboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Icon(Icons.flight, size: 80, color: AppColors.primary),
              Text('FLYLANG', style: Theme.of(context).textTheme.headlineMedium),
              const Text('Learn to fly'),
              const SizedBox(height: 16),
              const Text('Versão 1.0.0'),
              const SizedBox(height: 16),
              const Text('O FlyLang usa IA para ajudar você a falar inglês com confiança.', textAlign: TextAlign.center),
              const SizedBox(height: 32),
              ...['Termos de uso', 'Politica de privacidade', 'Licenças'].map((e) => ListTile(title: Text(e), trailing: const Icon(Icons.chevron_right))),
            ],
          ),
        ),
      ),
    );
  }
}
