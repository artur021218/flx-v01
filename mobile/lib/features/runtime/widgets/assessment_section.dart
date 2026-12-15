import 'package:flutter/material.dart';

import '../models/assessment.dart';

class AssessmentSection extends StatelessWidget {
  const AssessmentSection({super.key, required this.assessments});

  final List<Assessment> assessments;

  @override
  Widget build(BuildContext context) {
    if (assessments.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No assessment available.'),
        ),
      );
    }

    return Card(
      child: ExpansionTile(
        initiallyExpanded: true,
        leading: const Icon(Icons.quiz),
        title: const Text('Assessment'),
        children: assessments.map((assessment) {
          return ListTile(
            leading: const Icon(Icons.assignment),
            title: Text(assessment.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (assessment.description.isNotEmpty)
                  Text(assessment.description),

                const SizedBox(height: 8),

                Text('Passing score: ${assessment.passingScore}%'),
                Text('Max attempts: ${assessment.maxAttempts}'),

                if (assessment.timeLimitSeconds > 0)
                  Text('Time limit: ${assessment.timeLimitSeconds} seconds'),
              ],
            ),
            trailing: assessment.published
                ? const Icon(Icons.check_circle, color: Colors.green)
                : const Icon(Icons.schedule, color: Colors.orange),
          );
        }).toList(),
      ),
    );
  }
}
