import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';

/// Mic/stop button plus status label for the student recording flow.
///
/// While [RuntimeStatus.recording], a discreet `mm:ss` elapsed counter is shown
/// below "Recording...". The elapsed value is always read from the notifier's
/// Stopwatch ([RuntimeNotifier.recordingElapsed]) — the single source of truth
/// for capture duration — and this widget only runs a 1s Timer as a *render
/// ticker* so the label refreshes ~once per second. The ticker is cancelled on
/// dispose and whenever the recording lifecycle ends, so it never leaks.
class RecordingArea extends ConsumerStatefulWidget {
  const RecordingArea({super.key});

  @override
  ConsumerState<RecordingArea> createState() => _RecordingAreaState();
}

class _RecordingAreaState extends ConsumerState<RecordingArea> {
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(runtimeProvider);
    final isRecording = state.status == RuntimeStatus.recording;

    // Keep the render ticker alive only while the real recording state is on.
    _syncTicker(isRecording);

    return Column(
      children: [
        FloatingActionButton.large(
          onPressed: () {
            if (isRecording) {
              ref.read(runtimeProvider.notifier).stopRecording();
            } else {
              ref.read(runtimeProvider.notifier).startRecording();
            }
          },
          child: Icon(
            isRecording ? Icons.stop : Icons.mic,
            size: 40,
          ),
        ),
        const SizedBox(height: 16),
        Text(isRecording ? 'Recording...' : 'Tap to speak'),
        if (isRecording) ...[
          const SizedBox(height: 4),
          Text(
            _formatElapsed(ref.read(runtimeProvider.notifier).recordingElapsed),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ],
    );
  }

  void _syncTicker(bool isRecording) {
    if (isRecording) {
      _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        // Never keep ticking past the recording lifecycle.
        if (ref.read(runtimeProvider).status != RuntimeStatus.recording) {
          _ticker?.cancel();
          _ticker = null;
          return;
        }
        setState(() {});
      });
    } else if (_ticker != null) {
      _ticker!.cancel();
      _ticker = null;
    }
  }

  /// Formats the recorded elapsed time as `mm:ss` (e.g. `00:00`, `00:03`).
  static String _formatElapsed(Duration elapsed) {
    final minutes = elapsed.inMinutes.toString().padLeft(2, '0');
    final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}