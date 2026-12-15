import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/features/runtime/providers/runtime_provider.dart';
import 'package:mobile/features/runtime/widgets/ai_feedback_card.dart';
import 'package:mobile/features/runtime/widgets/bottom_action_cta.dart';
import 'package:mobile/features/runtime/widgets/header_section.dart';
import 'package:mobile/features/runtime/widgets/interactive_transcript.dart';
import 'package:mobile/features/runtime/widgets/recording_area.dart';
import 'package:mobile/features/runtime/widgets/student_recording_player.dart';
import 'package:mobile/features/runtime/widgets/teacher_prompt_card.dart';
import 'package:mobile/features/runtime/presentation/models/temporary_recording.dart';

class LessonRuntimeScreen extends ConsumerStatefulWidget {
  final String sessionId;

  const LessonRuntimeScreen({super.key, required this.sessionId});

  @override
  ConsumerState<LessonRuntimeScreen> createState() =>
      _LessonRuntimeScreenState();
}

class _LessonRuntimeScreenState extends ConsumerState<LessonRuntimeScreen> {
  /// Presentation-only recording state. Built from [RecordingCompleted]
  /// events fired by the notifier — never injected into [RuntimeState].
  TemporaryRecording? _recording;
  StreamSubscription<RecordingCompleted>? _recordingCompletedSub;
  String? _assessmentNavigationSessionId;

  @override
  void initState() {
    super.initState();
    // Construct a TemporaryRecording within the presentation layer whenever a
    // recording completes. RuntimeState stays free of audio paths.
    _recordingCompletedSub = ref
        .read(runtimeProvider.notifier)
        .recordingCompleted
        .listen((event) {
          if (!mounted) return;
          setState(() {
            _recording = TemporaryRecording(
              path: event.path,
              duration: event.duration,
              createdAt: DateTime.now(),
            );
          });
        });
    Future.microtask(
      () => ref.read(runtimeProvider.notifier).loadSession(widget.sessionId),
    );
  }

  @override
  void dispose() {
    unawaited(_recordingCompletedSub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(runtimeProvider);

    // H3: Assessment is entered only after H2's authoritative backend status.
    // Re-emitted completion state for this session must not navigate twice.
    ref.listen<RuntimeState>(runtimeProvider, (previous, next) {
      final sessionId = next.sessionId;
      if (previous?.status == RuntimeStatus.activityCompleted ||
          next.status != RuntimeStatus.activityCompleted ||
          sessionId == null ||
          _assessmentNavigationSessionId == sessionId) {
        return;
      }

      _assessmentNavigationSessionId = sessionId;
      context.go('/assessment/$sessionId');
    });

    return Scaffold(
      appBar: AppBar(title: const Text('FlyLang')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const HeaderSection(),
            const SizedBox(height: 24),
            const TeacherPromptCard(),
            const SizedBox(height: 24),
            if (state.status == RuntimeStatus.waitingStudent ||
                state.status == RuntimeStatus.recording)
              const RecordingArea(),
            if (state.status == RuntimeStatus.topicFinished) ...[
              if (_recording != null) ...[
                StudentRecordingPlayer(
                  // Key by artifact so a NEW recording remounts the player
                  // (reloads the new blob instead of keeping a stale source).
                  key: ValueKey('recording-${_recording!.path}'),
                  recording: _recording!,
                  onRecordAgain: () {
                    // Discard the local recording and return to the ready
                    // state — the student taps GRAVAR explicitly to start the
                    // new capture (no auto-recording).
                    setState(() => _recording = null);
                    ref.read(runtimeProvider.notifier).resetRecordingFlow();
                  },
                  onDelete: () {
                    // Clear the local recording, restore the recording UI.
                    setState(() => _recording = null);
                    ref.read(runtimeProvider.notifier).deleteRecording();
                  },
                ),
                const SizedBox(height: 24),
              ],
              const AiFeedbackCard(),
              const SizedBox(height: 24),
              const InteractiveTranscript(),
            ],
            const Spacer(),
            const BottomActionCta(),
          ],
        ),
      ),
    );
  }
}
