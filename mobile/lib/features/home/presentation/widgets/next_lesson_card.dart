import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/learning/providers/course_provider.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';

class NextLessonCard extends ConsumerWidget {
  const NextLessonCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLesson = ref.watch(currentLessonProvider);
    final runtimeState = ref.watch(runtimeProvider);
    final isCreatingSession = runtimeState.status == RuntimeStatus.creatingSession;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: currentLesson.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text(error.toString()),
          data: (lesson) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Continuar jornada',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              // The backend owns "next lesson"; the card only shows the current
              // lesson exposed by /learning/current-lesson. It must NOT present
              // it as "Próxima lição" (that would invent a next lesson locally).
              Text(lesson.title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              isCreatingSession
                  ? const Center(child: CircularProgressIndicator())
                  : FilledButton(
                      onPressed: () {
                        ref
                            .read(runtimeProvider.notifier)
                            .startFromLesson(lesson.lessonId);
                      },
                      child: const Text('Continuar aprendendo'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}