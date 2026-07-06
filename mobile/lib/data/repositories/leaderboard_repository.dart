import '../api/api_client.dart';
import '../models/leaderboard_models.dart';

class LeaderboardRepository {
  LeaderboardRepository(this._client);

  final ApiClient _client;

  Future<List<LeaderboardRow>> getLeaderboard(LeaderboardCategory category) async {
    try {
      final response = await _client.dio.get(
        '/leaderboard',
        queryParameters: {'category': category.wireValue},
      );
      return (response.data as List)
          .map((e) => LeaderboardRow.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }
}
