import '../api/api_client.dart';
import '../models/activity_models.dart';
import '../models/profile_models.dart';

class ProfileRepository {
  ProfileRepository(this._client);

  final ApiClient _client;

  Future<Profile> getProfile() async {
    try {
      final response = await _client.dio.get('/users/me/profile');
      return Profile.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<Profile> updateProfile(Map<String, dynamic> patch) async {
    try {
      final response = await _client.dio.patch('/users/me/profile', data: patch);
      return Profile.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<List<StatItem>> getStats() async {
    try {
      final response = await _client.dio.get('/users/me/stats');
      return (response.data as List)
          .map((e) => StatItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<List<Outfit>> getOutfits() async {
    try {
      final response = await _client.dio.get('/users/me/outfits');
      return (response.data as List)
          .map((e) => Outfit.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<TrophyCase> getTrophies() async {
    try {
      final response = await _client.dio.get('/users/me/trophies');
      return TrophyCase.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<List<TodayStat>> getTodayActivities() async {
    try {
      final response = await _client.dio.get('/activities/today');
      return (response.data as List)
          .map((e) => TodayStat.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<List<FeedItem>> getFeed({int limit = 10}) async {
    try {
      final response =
          await _client.dio.get('/feed', queryParameters: {'limit': limit});
      return (response.data as List)
          .map((e) => FeedItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }
}
