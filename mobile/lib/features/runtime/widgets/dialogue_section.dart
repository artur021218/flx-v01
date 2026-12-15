import 'package:flutter/material.dart';

import '../models/dialogue.dart';

class DialogueSection extends StatelessWidget {
  const DialogueSection({
    super.key,
    required this.dialogues,
    this.currentDialogueIndex = 0,
  });

  final List<Dialogue> dialogues;
  final int currentDialogueIndex;

  @override
  Widget build(BuildContext context) {
    if (dialogues.isEmpty) {
      return const SizedBox.shrink();
    }

    if (currentDialogueIndex >= dialogues.length) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dialogue', style: theme.textTheme.headlineSmall),

            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: _DialogueCard(dialogue: dialogues[currentDialogueIndex]),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogueCard extends StatelessWidget {
  const _DialogueCard({required this.dialogue});

  final Dialogue dialogue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(dialogue.title, style: theme.textTheme.titleLarge),

        if (dialogue.description.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(dialogue.description),
        ],

        if (dialogue.scenario.isNotEmpty) ...[
          const SizedBox(height: 8),
          Chip(label: Text(dialogue.scenario)),
        ],

        if (dialogue.estimatedMinutes > 0) ...[
          const SizedBox(height: 8),
          Text(
            'Estimated time: ${dialogue.estimatedMinutes} min',
            style: theme.textTheme.bodySmall,
          ),
        ],

        const SizedBox(height: 16),

        ...dialogue.lines.map(
          (line) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.speaker, style: theme.textTheme.labelLarge),

                  const SizedBox(height: 6),

                  Text(line.text, style: theme.textTheme.bodyLarge),

                  if (line.translation.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      line.translation,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                  ],

                  if (line.phonetic != null && line.phonetic!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(line.phonetic!, style: theme.textTheme.bodySmall),
                  ],

                  if (line.notes != null && line.notes!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(line.notes!, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
