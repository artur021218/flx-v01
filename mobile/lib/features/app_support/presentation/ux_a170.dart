import 'package:flutter/material.dart';
import 'package:mobile/core/ui/fl_button.dart';
import 'package:mobile/core/theme/app_theme.dart';

class PlacementTestScreen extends StatelessWidget {
  const PlacementTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Teste de nivelamento', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              Text('Vamos descobrir seu nível atual em alguns minutos.', textAlign: TextAlign.center),
              const SizedBox(height: 32),
              _buildFeature('Avaliação adaptativa', 'Perguntas que se ajustam ao seu nível.'),
              _buildFeature('Fala e compreensão', 'Avaliaremos pronúncia, vocabulário e gramática.'),
              _buildFeature('Resultado personalizado', 'Seu plano será ajustado para você.'),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FLButton(
                  onPressed: () {},
                  child: const Text('COMEÇAR TESTE'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeature(String title, String subtitle) {
    return ListTile(
      leading: const Icon(Icons.check_circle_outline, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
    );
  }
}
