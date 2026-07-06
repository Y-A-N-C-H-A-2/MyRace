import '../api/api_client.dart';
import '../models/connected_app_model.dart';

class ConnectedAppsRepository {
  ConnectedAppsRepository(this._client);

  final ApiClient _client;

  Future<List<ConnectedApp>> getApps() async {
    try {
      final response = await _client.dio.get('/connected-apps');
      return (response.data as List)
          .map((e) => ConnectedApp.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  /// Toggles an integration; returns the new connected state.
  Future<bool> toggle(String appId) async {
    try {
      final response = await _client.dio.post('/connected-apps/$appId/toggle');
      final data = response.data as Map<String, dynamic>;
      return data['connected'] as bool;
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }
}
