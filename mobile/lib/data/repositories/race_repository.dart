import '../../core/constants.dart';
import '../api/api_client.dart';
import '../models/race_models.dart';

class RaceRepository {
  RaceRepository(this._client);

  final ApiClient _client;

  Future<List<MyRace>> getMyRaces() async {
    try {
      final response = await _client.dio.get('/races/mine');
      return (response.data as List)
          .map((e) => MyRace.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<List<OpenRace>> getOpenRaces() async {
    try {
      final response = await _client.dio.get('/races/open');
      return (response.data as List)
          .map((e) => OpenRace.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  /// Creates a race and returns the new race's id.
  Future<String> createRace({
    required String name,
    required RaceCategory category,
    required RaceDuration duration,
    required JoinPolicy joinPolicy,
  }) async {
    try {
      final response = await _client.dio.post('/races', data: {
        'name': name,
        'category': category.wireValue,
        'duration': duration.wireValue,
        'joinPolicy': joinPolicy.wireValue,
      });
      final data = response.data as Map<String, dynamic>;
      return data['id'] as String;
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<void> joinRace(String raceId) async {
    try {
      await _client.dio.post('/races/$raceId/join');
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<RaceDetail> getRaceDetail(String raceId) async {
    try {
      final response = await _client.dio.get('/races/$raceId');
      return RaceDetail.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<PodiumResult> getPodium(String raceId) async {
    try {
      final response = await _client.dio.get('/races/$raceId/podium');
      return PodiumResult.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }
}
