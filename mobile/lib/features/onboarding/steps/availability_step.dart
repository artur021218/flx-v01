import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/onboarding/onboarding_provider.dart';

class AvailabilityStep extends ConsumerWidget {
  const AvailabilityStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedAvailability = ref.watch(
      onboardingProvider.select((state) => state.availability),
    );

    final availabilities = [
      '5 a 10 minutos',
      '10 a 20 minutos',
      '20 a 30 minutos',
      '30 a 45 minutos',
      '45 a 60 minutos',
      'Mais de 60 minutos',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Quanto tempo você pode estudar por dia?',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Vamos respeitar sua rotina.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          RadioGroup<String>(
            groupValue: selectedAvailability,
            onChanged: (value) {
              if (value != null) {
                ref.read(onboardingProvider.notifier).setAvailability(value);
              }
            },
            child: Column(
              children: availabilities
                  .map(
                    (availability) => Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: RadioListTile<String>(
                        value: availability,
                        title: Text(
                          availability,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        controlAffinity: ListTileControlAffinity.trailing,
                        activeColor: theme.colorScheme.primary,
                        tileColor: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: selectedAvailability == availability
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline,
                            width: selectedAvailability == availability
                                ? 2.0
                                : 1.0,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
