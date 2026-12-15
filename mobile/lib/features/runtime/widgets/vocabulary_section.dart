import 'package:flutter/material.dart';

import '../models/vocabulary.dart';

class VocabularySection extends StatelessWidget {
  const VocabularySection({super.key, required this.vocabulary});

  final List<Vocabulary> vocabulary;

  @override
  Widget build(BuildContext context) {
    if (vocabulary.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vocabulary', style: theme.textTheme.headlineSmall),

            const SizedBox(height: 16),

            ...vocabulary.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _VocabularyCard(item: item),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VocabularyCard extends StatelessWidget {
  const _VocabularyCard({required this.item});

  final Vocabulary item;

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
            Text(item.word, style: theme.textTheme.titleMedium),

            const SizedBox(height: 6),

            Text(item.translation, style: theme.textTheme.bodyLarge),

            if (item.phonetic != null && item.phonetic!.isNotEmpty) ...[
              const SizedBox(height: 8),

              Text(item.phonetic!, style: theme.textTheme.bodySmall),
            ],

            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (item.partOfSpeech.isNotEmpty)
                  Chip(label: Text(item.partOfSpeech)),

                if (item.difficulty.isNotEmpty)
                  Chip(label: Text(item.difficulty)),
              ],
            ),

            if (item.example.isNotEmpty) ...[
              const SizedBox(height: 12),

              Text('Example', style: theme.textTheme.labelLarge),

              const SizedBox(height: 4),

              Text(item.example, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
