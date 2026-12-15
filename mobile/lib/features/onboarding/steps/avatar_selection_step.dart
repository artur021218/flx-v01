import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/onboarding/onboarding_provider.dart';

class AvatarSelectionStep extends ConsumerWidget {
  const AvatarSelectionStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedAvatar =
        ref.watch(onboardingProvider.select((state) => state.avatar)) ??
        'avatar_f1.png';
    final selectedColor =
        ref.watch(
          onboardingProvider.select((state) => state.avatarBackgroundColor),
        ) ??
        Colors.blue;

    final avatars = <String, IconData>{
      'avatar_f1.png': Icons.face,
      'avatar_f2.png': Icons.sentiment_satisfied,
      'avatar_m1.png': Icons.person,
      'avatar_m2.png': Icons.account_circle,
    };

    final backgroundColors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.pink,
      Colors.purple,
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Personalize seu avatar',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Escolha como deseja ser representado no FlyLang.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          Center(
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: selectedColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                avatars[selectedAvatar],
                size: 136,
                color: theme.colorScheme.onPrimary,
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Cor de fundo',
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: backgroundColors.map((color) {
              final isSelected = selectedColor == color;
              return Semantics(
                button: true,
                selected: isSelected,
                label: 'Cor ${backgroundColors.indexOf(color) + 1}',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    ref
                        .read(onboardingProvider.notifier)
                        .setAvatarBackgroundColor(color);
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(
                              color: theme.colorScheme.primary,
                              width: 3,
                            )
                          : null,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          Text(
            'Avatar',
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: avatars.entries.map((entry) {
              final isSelected = selectedAvatar == entry.key;
              return Semantics(
                button: true,
                selected: isSelected,
                label: 'Avatar ${avatars.keys.toList().indexOf(entry.key) + 1}',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    ref.read(onboardingProvider.notifier).setAvatar(entry.key);
                  },
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: selectedColor,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(
                              color: theme.colorScheme.primary,
                              width: 3,
                            )
                          : null,
                    ),
                    child: Icon(
                      entry.value,
                      size: 40,
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
