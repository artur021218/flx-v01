import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_theme.dart';

class DebugModeScreen extends StatelessWidget {
  const DebugModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Icon(Icons.computer, size: 80, color: AppColors.primary),
              Text('Modo de depuração', style: Theme.of(context).textTheme.headlineSmall),
              const Text('Informações técnicas'),
              const SizedBox(height: 32),
              ...['Transcript', 'Assessment JSON', 'Recommendation', 'Logs'].map((e) => ListTile(title: Text(e), trailing: const Icon(Icons.chevron_right))),
            ],
          ),
        ),
      ),
    );
  }
}
