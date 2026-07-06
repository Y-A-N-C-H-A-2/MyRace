import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// API base URL configuration.
///
/// Defaults:
/// - Android emulator: `http://10.0.2.2:4000/api` (10.0.2.2 is the emulator's
///   alias for the host machine's localhost).
/// - iOS simulator / desktop / web: `http://localhost:4000/api`.
///
/// Override at build/run time with:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.23:4000/api
/// (useful for a physical device on the same LAN as your dev machine).
class Env {
  Env._();

  static const _override = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_override.isNotEmpty) return _override;
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:4000/api';
    }
    return 'http://localhost:4000/api';
  }
}
