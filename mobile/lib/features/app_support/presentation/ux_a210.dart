import 'package:flutter/material.dart';
import 'package:mobile/core/ui/fl_button.dart';
import 'package:mobile/core/theme/app_theme.dart';

class UnlockPotentialScreen extends StatelessWidget {
  const UnlockPotentialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.workspace_premium, size: 100, color: AppColors.primary),
              const SizedBox(height: 32),
              Text('Desbloqueie todo seu potencial', style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Text('Recursos ilimitados, feedback avançado e relatórios detalhados para acelerar sua evolução.', style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
              const SizedBox(height: 32),
              SizedBox(width: double.infinity, child: FLButton(onPressed: () {}, child: const Text('VER PLANOS'))),
            ],
          ),
        ),
      ),
    );
  }
}
