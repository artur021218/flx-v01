import 'dart:typed_data';

class RecordedAudio {
  const RecordedAudio({
    required this.bytes,
    required this.mimeType,
    required this.duration,
    this.localPath,
  });

  final Uint8List bytes;

  final String mimeType;

  final Duration duration;

  final String? localPath;

  bool get hasLocalFile => localPath != null;
}
