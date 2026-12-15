import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_theme.dart';

class UxPreparingActivityScreen extends StatelessWidget {
  const UxPreparingActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                color: AppColors.white,
                strokeWidth: 4,
              ),
              const SizedBox(height: 32),
              Text(
                'Preparando sua atividade',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Carregando conteúdo e IA para sua melhor experiência.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.white.withValues(alpha: 0.9)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
