import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/onboarding/onboarding_provider.dart';

class LevelStep extends ConsumerWidget {
  const LevelStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedLevel = ref.watch(
      onboardingProvider.select((state) => state.level),
    );

    final levels = {
      'Iniciante': 'Ainda estou começando',
      'Básico': 'Entendo o básico',
      'Intermediário': 'Consigo me comunicar',
      'Avançado': 'Sou fluente na maioria das situações',
      'Proficiente': 'Domínio quase nativo',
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
              'Como você avalia seu nível atual?',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Isso nos ajuda a criar o caminho ideal para você.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            ...levels.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(onboardingProvider.notifier).setLevel(entry.key);
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    backgroundColor: selectedLevel == entry.key
                        ? theme.colorScheme.primaryContainer
                        : Colors.transparent,
                    side: BorderSide(
                      color: selectedLevel == entry.key
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline,
                      width: selectedLevel == entry.key ? 2.0 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.bar_chart),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.key,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              entry.value,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
