import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';

/// Renders the REAL student transcript stored in [RuntimeState.transcript].
///
/// The transcript is populated by the notifier after `POST /speech/transcribe`
/// (see `RuntimeNotifier.stopRecording`). When the current topic has no
/// transcript yet, the card shows only the section title — no fabricated text.
class InteractiveTranscript extends ConsumerWidget {
  const InteractiveTranscript({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transcript = ref.watch(
      runtimeProvider.select((s) => s.transcript),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Transcript',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (transcript != null && transcript.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                transcript,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}