import 'package:flutter/material.dart';

import '../models/grammar.dart';

class GrammarSection extends StatelessWidget {
  const GrammarSection({super.key, required this.grammar});

  final List<Grammar> grammar;

  @override
  Widget build(BuildContext context) {
    if (grammar.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Grammar', style: theme.textTheme.headlineSmall),

            const SizedBox(height: 16),

            ...grammar.map(
              (rule) => Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: _GrammarCard(rule: rule),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GrammarCard extends StatelessWidget {
  const _GrammarCard({required this.rule});

  final Grammar rule;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(rule.title, style: theme.textTheme.titleLarge),

            const SizedBox(height: 12),

            Text(rule.explanation, style: theme.textTheme.bodyLarge),

            if (rule.example.isNotEmpty) ...[
              const SizedBox(height: 16),

              Text('Example', style: theme.textTheme.labelLarge),

              const SizedBox(height: 4),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(rule.example, style: theme.textTheme.bodyMedium),
              ),
            ],

            if (rule.summary.isNotEmpty) ...[
              const SizedBox(height: 16),

              Text('Summary', style: theme.textTheme.labelLarge),

              const SizedBox(height: 4),

              Text(rule.summary, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
