// Web-only recording loudness normalization for the UI-008A.4.2 fix.
//
// The web implementation fetches the recorded WAV blob, boosts its PCM gain in
// memory and re-exposes it as a fresh Object URL; the stub is a no-op on
// native platforms. Selected via conditional import on dart.library.js_interop.
export 'web_recording_normalizer_stub.dart'
    if (dart.library.js_interop) 'web_recording_normalizer_web.dart';