import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';

class TeacherPromptCard extends ConsumerWidget {
  const TeacherPromptCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(runtimeProvider);
    final theme = Theme.of(context);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.person)),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    state.currentPrompt ?? '',
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
            // TODO: Add audio controls
          ],
        ),
      ),
    );
  }
}