import 'package:flutter/material.dart';
import 'package:mobile/core/ui/fl_button.dart';
import 'package:mobile/core/theme/app_theme.dart';

class UxSpeechUnavailableScreen extends StatelessWidget {
  const UxSpeechUnavailableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.graphic_eq, size: 100, color: AppColors.primary),
              const SizedBox(height: 32),
              Text(
                'Recurso de fala indisponível',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Seu dispositivo ou navegador não suporta o reconhecimento de fala.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FLButton(
                  onPressed: () {},
                  child: const Text('SAIBA MAIS'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
