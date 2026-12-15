import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/onboarding/onboarding_provider.dart';

class InterestsStep extends ConsumerWidget {
  const InterestsStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedInterests = ref.watch(
      onboardingProvider.select((state) => state.interests),
    );

    final interests = {
      'Tecnologia': Icons.computer,
      'Negócios': Icons.business_center,
      'Viagens': Icons.flight_takeoff,
      'Cultura': Icons.palette,
      'Ciência': Icons.science,
      'Saúde': Icons.favorite_border,
      'Entretenimento': Icons.movie_filter,
      'Esportes': Icons.sports_soccer,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          Text(
            'Quais temas você mais gosta?',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Selecione até 3 temas.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16.0,
            runSpacing: 16.0,
            children: interests.entries.map((entry) {
              final isSelected = selectedInterests.contains(entry.key);
              return InkWell(
                onTap: () {
                  final updated = isSelected
                      ? selectedInterests
                            .where((interest) => interest != entry.key)
                            .toList()
                      : selectedInterests.length < 3
                      ? [...selectedInterests, entry.key]
                      : [...selectedInterests.skip(1), entry.key];
                  ref.read(onboardingProvider.notifier).setInterests(updated);
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 150,
                  height: 120,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surfaceContainerHighest.withValues(
                            alpha: 0.3,
                          ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline,
                      width: isSelected ? 2.0 : 1.0,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        entry.value,
                        size: 40,
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        entry.key,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          ],
        ),
      ),
    );
  }
}
