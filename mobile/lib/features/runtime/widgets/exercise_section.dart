import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../models/exercise_option.dart';

class ExerciseSection extends StatefulWidget {
  const ExerciseSection({super.key, required this.exercises});

  final List<Exercise> exercises;

  @override
  State<ExerciseSection> createState() => _ExerciseSectionState();
}

class _ExerciseSectionState extends State<ExerciseSection> {
  final Map<String, String> _answers = {};

  @override
  Widget build(BuildContext context) {
    if (widget.exercises.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Exercises', style: theme.textTheme.headlineSmall),

            const SizedBox(height: 16),

            ...widget.exercises.map(
              (exercise) => Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: _ExerciseCard(
                  exercise: exercise,
                  selectedOptionId: _answers[exercise.id],
                  onChanged: (optionId) {
                    setState(() {
                      _answers[exercise.id] = optionId;
                    });
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.selectedOptionId,
    required this.onChanged,
  });

  final Exercise exercise;
  final String? selectedOptionId;
  final ValueChanged<String> onChanged;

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
            Text(exercise.question, style: theme.textTheme.titleMedium),

            if (exercise.instruction.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(exercise.instruction),
            ],

            const SizedBox(height: 16),

            RadioGroup<String>(
              groupValue: selectedOptionId,
              onChanged: (value) {
                if (value != null) {
                  onChanged(value);
                }
              },
              child: Column(
                children: exercise.options
                    .map(
                      (ExerciseOption option) => RadioListTile<String>(
                        value: option.id,
                        title: Text(option.text),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
