import 'package:flutter/material.dart';

import '../models/runtime_lesson.dart';

class LessonHeader extends StatelessWidget {
  const LessonHeader({super.key, required this.lesson});

  final RuntimeLesson lesson;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lesson.title, style: theme.textTheme.headlineSmall),

            if (lesson.description.isNotEmpty) ...[
              const SizedBox(height: 12),

              Text(lesson.description, style: theme.textTheme.bodyLarge),
            ],

            const SizedBox(height: 20),

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _InfoChip(
                  label: 'Dialogues',
                  value: lesson.dialogues.length.toString(),
                ),
                _InfoChip(
                  label: 'Vocabulary',
                  value: lesson.vocabulary.length.toString(),
                ),
                _InfoChip(
                  label: 'Grammar',
                  value: lesson.grammar.length.toString(),
                ),
                _InfoChip(
                  label: 'Exercises',
                  value: lesson.exercises.length.toString(),
                ),
                _InfoChip(
                  label: 'Assessment',
                  value: lesson.assessments.length.toString(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text('$label: $value'));
  }
}
