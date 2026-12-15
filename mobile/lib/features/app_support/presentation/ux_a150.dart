import 'package:flutter/material.dart';
import 'package:mobile/core/ui/fl_button.dart';
import 'package:mobile/core/theme/app_theme.dart';

class HowItWorksScreen extends StatelessWidget {
  const HowItWorksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Como funciona', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 32),
              _buildStep('1', 'Fale', 'Use o microfone para falar.'),
              _buildStep('2', 'A IA escuta', 'Analisamos sua pronúncia.'),
              _buildStep('3', 'Receba feedback', 'Veja correções e dicas.'),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FLButton(
                  onPressed: () {},
                  child: const Text('ENTENDI, VAMOS LÁ!'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(String number, String title, String subtitle) {
    return ListTile(
      leading: CircleAvatar(backgroundColor: AppColors.primary, child: Text(number, style: const TextStyle(color: Colors.white))),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
    );
  }
}
