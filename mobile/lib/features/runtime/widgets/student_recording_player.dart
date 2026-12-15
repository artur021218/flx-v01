import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/audio/audio_player_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/fl_button.dart';
import '../presentation/models/temporary_recording.dart';

/// Presents a recorded student answer with playback controls.
///
/// Purely presentational: playback is delegated to [AudioPlayerService] and
/// [onDelete] / [onRecordAgain] only forward user intent to the parent — this
/// widget never touches runtime state directly.
class StudentRecordingPlayer extends StatefulWidget {
  final TemporaryRecording recording;
  final VoidCallback onDelete;
  final VoidCallback onRecordAgain;

  /// Playback engine. Injectable so widget tests can substitute a fake and
  /// avoid platform audio channels; defaults to a real [AudioPlayerService].
  final AudioPlayerService? player;

  const StudentRecordingPlayer({
    super.key,
    required this.recording,
    required this.onDelete,
    required this.onRecordAgain,
    this.player,
  });

  @override
  State<StudentRecordingPlayer> createState() => _StudentRecordingPlayerState();
}

class _StudentRecordingPlayerState extends State<StudentRecordingPlayer> {
  late final AudioPlayerService _player = widget.player ?? AudioPlayerService();

  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;

  bool _isPlaying = false;
  Duration _position = Duration.zero;

  /// Real duration reported by the loaded media. When known it drives the
  /// slider/label so the progress bar is exactly proportional to what the
  /// browser actually plays (falls back to the measured capture).
  Duration? _mediaDuration;

  @override
  void initState() {
    super.initState();
    _playerStateSub = _player.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() => _isPlaying = state.playing);
    });
    _positionSub = _player.positionStream.listen((position) {
      if (!mounted) return;
      setState(() => _position = position);
    });
    _loadRecording();
  }

  Future<void> _loadRecording() async {
    try {
      final loaded = await _player.loadFile(widget.recording.path);
      if (!mounted) return;
      setState(() => _mediaDuration = loaded);
    } catch (error, stackTrace) {
      // Audio unavailable (missing artifact / test environment). The UI stays
      // interactive and the controls simply have nothing to play — but surface
      // the failure so web/native audio defects are not silently swallowed.
      debugPrint(
        'StudentRecordingPlayer: failed to load recording '
        '"${widget.recording.path}": $error\n$stackTrace',
      );
    }
  }

  Future<void> _togglePlayback() async {
    if (_isPlaying) {
      await _player.pause();
    } else {
      await _player.resume();
    }
  }

  Future<void> _seek(Duration position) async {
    setState(() => _position = position);
    await _player.seek(position);
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _positionSub?.cancel();
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recording = widget.recording;
    // Prefer the real media duration when the loader reported a usable value
    // (> Duration.zero); otherwise fall back to the measured capture duration.
    final loaded = _mediaDuration;
    final duration = (loaded != null && loaded > Duration.zero)
        ? loaded
        : recording.duration;
    final durationLabel = _formatDuration(duration);
    final maxMs = duration.inMilliseconds.toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(Icons.graphic_eq, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Recording',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$durationLabel · ${_formatTimestamp(recording.createdAt)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  tooltip: _isPlaying ? 'Pause' : 'Play',
                  iconSize: 40,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    _isPlaying
                        ? Icons.pause_circle_filled
                        : Icons.play_circle_filled,
                    color: AppColors.primary,
                  ),
                  onPressed: _togglePlayback,
                ),
                Expanded(
                  child: Slider(
                    value: maxMs > 0
                        ? _position.inMilliseconds.toDouble().clamp(0.0, maxMs)
                        : 0.0,
                    max: maxMs > 0 ? maxMs : 1.0,
                    onChanged: maxMs > 0
                        ? (value) => _seek(
                              Duration(milliseconds: value.toInt()),
                            )
                        : null,
                  ),
                ),
                Text(
                  '${_formatDuration(_position)} / $durationLabel',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FLButton(
                  onPressed: widget.onRecordAgain,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.replay),
                      SizedBox(width: 8),
                      Text('Record Again'),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: widget.onDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds;
    final minutes = totalSeconds ~/ 60;
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String _formatTimestamp(DateTime time) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(time.day)}/${two(time.month)} '
        '${two(time.hour)}:${two(time.minute)}';
  }
}