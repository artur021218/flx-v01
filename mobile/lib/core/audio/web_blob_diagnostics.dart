// Web-only diagnostic instrumentation for the UI-008A.4.2 sprint
// ("diagnose silent web playback").
//
// Exposes browser blob inspection behind one API. The implementation is
// selected at compile time:
//   - web build → `web_blob_diagnostics_web.dart` (package:web based)
//   - VM/tests  → `web_blob_diagnostics_stub.dart` (no-op)
//
// Purely observational — never throws, never mutates app state, and never
// plays audio (an earlier autoplay probe was removed: it produced an audible
// 2-3s burst of the recording every time the player screen appeared).
export 'web_blob_diagnostics_stub.dart'
    if (dart.library.js_interop) 'web_blob_diagnostics_web.dart';