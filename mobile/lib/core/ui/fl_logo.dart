import 'package:flutter/material.dart';

class FLLogo extends StatelessWidget {
  const FLLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(Icons.language, size: 64, color: theme.colorScheme.primary),
        const SizedBox(height: 12),
        Text(
          'FlyLang',
          textAlign: TextAlign.center,
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
