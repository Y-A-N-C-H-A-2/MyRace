import '../api/api_client.dart';
import '../models/friends_models.dart';

class FriendsRepository {
  FriendsRepository(this._client);

  final ApiClient _client;

  Future<List<FriendGroup>> getGroups() async {
    try {
      final response = await _client.dio.get('/friends/groups');
      return (response.data as List)
          .map((e) => FriendGroup.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<List<SuggestedFriend>> getSuggested() async {
    try {
      final response = await _client.dio.get('/friends/suggested');
      return (response.data as List)
          .map((e) => SuggestedFriend.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }

  Future<void> addFriend(String userId) async {
    try {
      await _client.dio.post('/friends/$userId/add');
    } catch (e) {
      throw ApiClient.toApiException(e);
    }
  }
}
