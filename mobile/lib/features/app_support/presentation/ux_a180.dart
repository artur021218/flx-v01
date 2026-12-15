import 'package:flutter/material.dart';
import 'package:mobile/core/ui/fl_button.dart';

class ChoosePlanScreen extends StatelessWidget {
  const ChoosePlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Text('Escolha seu plano', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              Text('Aprenda sem limites com todos os recursos do FlyLang.', textAlign: TextAlign.center),
              const SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Align(alignment: Alignment.topRight, child: Chip(label: Text('MAIS POPULAR', style: TextStyle(fontSize: 10)))),
                      Text('Premium Anual', style: Theme.of(context).textTheme.titleLarge),
                      Text('R\$ 39,90 /mês', style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 16),
                      const Text('✓ Acesso ilimitado\n✓ Todos os recursos Premium\n✓ Feedback ilimitado de IA\n✓ Relatórios avançados'),
                      const SizedBox(height: 16),
                      SizedBox(width: double.infinity, child: FLButton(onPressed: () {}, child: const Text('ESCOLHER PLANO'))),
                    ],
                  ),
                ),
              ),
              TextButton(onPressed: () {}, child: const Text('Ver outros planos')),
            ],
          ),
        ),
      ),
    );
  }
}
