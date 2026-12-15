import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/onboarding/onboarding_provider.dart';

class ObjectiveStep extends ConsumerWidget {
  const ObjectiveStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedObjective = ref.watch(
      onboardingProvider.select((state) => state.objective),
    );

    final objectives = [
      'Conversar com confiança no dia a dia',
      'Viajar e me comunicar em viagens',
      'Avançar na carreira e no trabalho',
      'Estudar em outro país',
      'Outros objetivos',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Qual é o seu principal objetivo com o inglês?',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          ...objectives.map(
            (objective) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: OutlinedButton(
                onPressed: () {
                  ref.read(onboardingProvider.notifier).setObjective(objective);
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(20),
                  backgroundColor: selectedObjective == objective
                      ? theme.colorScheme.primaryContainer
                      : Colors.transparent,
                  side: BorderSide(
                    color: selectedObjective == objective
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline,
                    width: selectedObjective == objective ? 2.0 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    // TODO: Adicionar ícones correspondentes a cada objetivo
                    const Icon(Icons.chat_bubble_outline), // Placeholder
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        objective,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
