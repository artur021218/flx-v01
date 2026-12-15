/// Non-web no-op so [AudioPlayerService] stays VM/test-safe.
class WebBlobDiagnostics {
  const WebBlobDiagnostics();

  /// Fetches [blobUrl] and logs Blob MIME/size + WAV header + PCM16 amplitude.
  Future<void> inspect(String blobUrl) async {}
}