import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/learning/providers/course_provider.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';

class HeaderSection extends ConsumerWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(runtimeProvider);
    final currentLesson = ref.watch(currentLessonProvider);
    final theme = Theme.of(context);

    return Column(
      children: [
        currentLesson.when(
          loading: () => const CircularProgressIndicator(),
          error: (error, _) => Text(error.toString()),
          data: (lesson) => Text(
            lesson.title,
            style: theme.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Topic ${state.currentTopicIndex + 1} of ${state.totalTopics}',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: state.progress),
      ],
    );
  }
}