import 'package:flutter/material.dart';
import 'package:mobile/core/ui/fl_button.dart';
import 'package:mobile/core/theme/app_theme.dart';

class AccountDeactivatedScreen extends StatelessWidget {
  const AccountDeactivatedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_off, size: 100, color: AppColors.error),
              const SizedBox(height: 32),
              Text('Conta desativada', style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Text('Esta conta foi desativada. Se você acha que isso foi um erro, entre em contato com o suporte.', style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
              const SizedBox(height: 32),
              SizedBox(width: double.infinity, child: FLButton(onPressed: () {}, child: const Text('FALE COM SUPORTE'))),
            ],
          ),
        ),
      ),
    );
  }
}
