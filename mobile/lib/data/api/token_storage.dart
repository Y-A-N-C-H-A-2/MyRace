import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wraps flutter_secure_storage for the two auth tokens.
class TokenStorage {
  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _accessKey = 'myrace_access_token';
  static const _refreshKey = 'myrace_refresh_token';

  Future<String?> readAccessToken() => _read(_accessKey);
  Future<String?> readRefreshToken() => _read(_refreshKey);

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      // Missing platform plugin (tests) or corrupted keystore entry —
      // treat as "no session" rather than crashing.
      return null;
    }
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _accessKey, value: accessToken);
    await _storage.write(key: _refreshKey, value: refreshToken);
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _accessKey);
      await _storage.delete(key: _refreshKey);
    } catch (_) {
      // Ignore — clearing a session that can't be read back is a no-op.
    }
  }

  Future<bool> hasSession() async {
    final token = await readRefreshToken();
    return token != null && token.isNotEmpty;
  }
}
