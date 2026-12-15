import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/learning/providers/course_provider.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';

class ContinueLearningSection extends ConsumerWidget {
  const ContinueLearningSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLesson = ref.watch(currentLessonProvider);
    final runtimeState = ref.watch(runtimeProvider);
    final isCreatingSession =
        runtimeState.status == RuntimeStatus.creatingSession;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          if (currentLesson.value != null) {
            ref
                .read(runtimeProvider.notifier)
                .startFromLesson(currentLesson.value!.lessonId);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: currentLesson.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Text(error.toString()),
            data: (lesson) => Row(
              children: [
                const Icon(
                  Icons.play_circle_fill,
                  size: 48,
                  color: Colors.purple,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lesson.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      const Row(
                        children: [Text('-'), SizedBox(width: 16), Text('-')],
                      ),
                    ],
                  ),
                ),
                if (isCreatingSession)
                  const CircularProgressIndicator()
                else
                  const Icon(Icons.arrow_forward_ios),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
