import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// Resolves the backend base URL for the current platform.
///
/// Override at build time with:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080/api/v1
class AppConfig {
  AppConfig._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_override.isNotEmpty) return _override;
    // The Android emulator reaches the host machine via 10.0.2.2.
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:8080/api/v1';
    }
    return 'http://localhost:8080/api/v1';
  }
}
