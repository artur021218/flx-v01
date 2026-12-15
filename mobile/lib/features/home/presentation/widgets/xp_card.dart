import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/progress/providers/progress_provider.dart';

class XpCard extends ConsumerWidget {
  const XpCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.star, color: theme.colorScheme.secondary, size: 48),
            const SizedBox(width: 16),
            progress.status == ProgressStatus.loading
                ? const CircularProgressIndicator()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        progress.status == ProgressStatus.loaded
                            ? '${progress.xp} XP'
                            : '-',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        progress.status == ProgressStatus.loaded
                            ? 'Nível: ${progress.level}'
                            : 'Nível: -',
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}
