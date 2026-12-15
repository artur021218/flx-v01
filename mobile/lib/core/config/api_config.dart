import 'package:flutter/foundation.dart'
    show kDebugMode, TargetPlatform, defaultTargetPlatform, kIsWeb;

class ApiConfig {
  ApiConfig._();

  /// Platform-aware backend URL.
  ///
  /// - Flutter Web / Windows desktop → http://localhost:3000
  /// - Android EMULADOR (release)    → http://10.0.2.2:3000  (loopback alias)
  /// - Android DEBUG (físico via `adb reverse`) → http://localhost:3000
  /// - Fallback (iOS sim, Linux, …)  → http://localhost:3000
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:3000';
    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return 'http://localhost:3000';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Debug: em aparelho físico, o dispositivo enxerga o host do PC em
      // `localhost:3000` através do `adb reverse tcp:3000 tcp:3000` já
      // validado (o alias 10.0.2.2 só existe no emulador). Em release,
      // mantém 10.0.2.2 (emulador) — a URL de produção não é alterada.
      if (kDebugMode) return 'http://localhost:3000';
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
