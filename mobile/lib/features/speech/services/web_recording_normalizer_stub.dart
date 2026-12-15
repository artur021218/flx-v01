/// Non-web no-op: recordings are not loudness-normalized on native platforms.
class WebRecordingNormalizer {
  const WebRecordingNormalizer();

  Future<String> normalize(String blobUrl) async => blobUrl;
}