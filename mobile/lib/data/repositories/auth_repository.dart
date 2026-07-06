import '../api/api_client.dart';
import '../models/auth_models.dart';

class AuthRepository {
  AuthRepository(this._client);

  final ApiClient _client;

  Future<AuthResult> login({required String email, required String password}) async {
    try {
      final response = await _client.dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      final result = AuthResult.fromJson(response.data as Map<String, dynamic>);
      await _client.tokenStorage.saveTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );
      return result;
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<AuthResult> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _client.dio.post('/auth/register', data: {
        'email': email,
        'password': password,
        'name': name,
      });
      final result = AuthResult.fromJson(response.data as Map<String, dynamic>);
      await _client.tokenStorage.saveTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );
      return result;
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<void> logout() async {
    final refreshToken = await _client.tokenStorage.readRefreshToken();
    try {
      if (refreshToken != null) {
        await _client.dio.post('/auth/logout', data: {'refreshToken': refreshToken});
      }
    } catch (_) {
      // Best-effort server-side revoke; always clear locally.
    } finally {
      await _client.tokenStorage.clear();
    }
  }

  Future<AuthUser> me() async {
    try {
      final response = await _client.dio.get('/auth/me');
      final data = response.data as Map<String, dynamic>;
      return AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<bool> hasStoredSession() => _client.tokenStorage.hasSession();
}
