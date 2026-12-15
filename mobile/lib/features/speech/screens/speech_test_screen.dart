import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/speech_result.dart';
import '../providers/speech_provider.dart';

class SpeechTestScreen extends ConsumerStatefulWidget {
  const SpeechTestScreen({this.compact = false, super.key});

  final bool compact;

  @override
  ConsumerState<SpeechTestScreen> createState() => _SpeechTestScreenState();
}

class _SpeechTestScreenState extends ConsumerState<SpeechTestScreen> {
  bool _recording = false;
  bool _uploading = false;
  double _amplitude = 0;
  StreamSubscription<double>? _amplitudeSubscription;

  String? _path;

  SpeechResult? _result;

  Future<void> _toggleRecording() async {
    final speech = ref.read(speechRepositoryProvider);

    // ==========================
    // FLUTTER WEB
    // ==========================
    if (kIsWeb) {
      if (!_recording) {
        try {
          await speech.startWebRecognition();

          if (!mounted) return;

          setState(() {
            _recording = true;
            _result = null;
          });
        } catch (e) {
          if (!mounted) return;

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(e.toString())));
        }

        return;
      }

      setState(() {
        _recording = false;
        _uploading = true;
      });

      try {
        final result = await speech.stopWebRecognition();

        if (!mounted) return;

        setState(() {
          _result = result;
        });
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      } finally {
        if (mounted) {
          setState(() {
            _uploading = false;
          });
        }
      }

      return;
    }

    // ==========================
    // ANDROID / IOS
    // ==========================

    if (!_recording) {
      final allowed = await speech.hasPermission();

      if (!allowed) {
        return;
      }

      await speech.startRecording('speech_test.wav');
      _amplitudeSubscription = speech
          .amplitudeStream(const Duration(milliseconds: 100))
          .listen((amplitude) {
            if (mounted) setState(() => _amplitude = amplitude);
          });

      setState(() {
        _recording = true;
      });

      return;
    }

    final path = await speech.stopRecording();
    await _amplitudeSubscription?.cancel();
    _amplitudeSubscription = null;

    setState(() {
      _recording = false;
      _amplitude = 0;
      _path = path;
      _uploading = true;
      _result = null;
    });

    if (path != null) {
      try {
        final result = await speech.transcribe(path);

        if (!mounted) return;

        setState(() {
          _result = result;
        });
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      } finally {
        if (mounted) {
          setState(() {
            _uploading = false;
          });
        }
      }
    } else {
      if (mounted) {
        setState(() {
          _uploading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _amplitudeSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.all(widget.compact ? 0 : 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.compact)
              _LiveWaveform(amplitude: _recording ? _amplitude : 0),
            if (widget.compact) const SizedBox(height: 10),
            _RecordingButton(
              recording: _recording,
              onPressed: _toggleRecording,
              compact: widget.compact,
            ),
            const SizedBox(height: 14),
            if (!widget.compact) ...[
              SelectableText(_path ?? 'No recording.'),
              const SizedBox(height: 24),
            ],
            FilledButton.icon(
              onPressed: _path == null
                  ? null
                  : () async {
                      final speech = ref.read(speechRepositoryProvider);
                      await speech.playRecording(_path!);
                    },
              icon: const Icon(Icons.play_arrow),
              label: const Text('Play Recording'),
            ),
            if (_uploading) ...[
              const SizedBox(height: 16),
              const Center(child: CircularProgressIndicator()),
            ],
            if (_result != null && !widget.compact)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Transcript',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SelectableText(_result!.text),
                      const SizedBox(height: 20),
                      Text(
                        'Confidence: '
                        '${(_result!.confidence * 100).toStringAsFixed(1)}%',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Duration: '
                        '${_result!.duration.toStringAsFixed(2)} s',
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (widget.compact) return content;

    return Scaffold(
      appBar: AppBar(title: const Text('Speech Test')),
      body: Center(child: content),
    );
  }
}

class _RecordingButton extends StatelessWidget {
  const _RecordingButton({
    required this.recording,
    required this.onPressed,
    required this.compact,
  });

  final bool recording;
  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: compact ? 46 : null,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(recording ? Icons.stop : Icons.mic),
        label: Text(recording ? 'Stop Recording' : 'Start Recording'),
        style: compact
            ? FilledButton.styleFrom(
                backgroundColor: const Color(0xFF5631DF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              )
            : null,
      ),
    );
  }
}

class _LiveWaveform extends StatelessWidget {
  const _LiveWaveform({required this.amplitude});

  final double amplitude;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(31, (index) {
          final base = 8 + ((index * 17) % 28);
          final height = base + amplitude.clamp(0.0, 1.0) * 24;
          return Container(
            width: 3,
            height: height,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF5631DF).withValues(alpha: .75),
              borderRadius: BorderRadius.circular(3),
            ),
          );
        }),
      ),
    );
  }
}
