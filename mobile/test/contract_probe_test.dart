// One-off integration probe run manually against the live local backend.
// Not part of the normal suite (needs the backend on localhost:4000):
//   flutter test test/contract_probe_test.dart --dart-define=RUN_CONTRACT_PROBE=true
@Skip('manual integration probe; requires the local backend')
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/models/activity_models.dart';
import 'package:mobile/data/models/auth_models.dart';
import 'package:mobile/data/models/connected_app_model.dart';
import 'package:mobile/data/models/friends_models.dart';
import 'package:mobile/data/models/leaderboard_models.dart';
import 'package:mobile/data/models/profile_models.dart';
import 'package:mobile/data/models/race_models.dart';

void main() {
  test('every endpoint parses through the model layer', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:4000/api'));

    final loginRes = await dio.post('/auth/login', data: {
      'email': 'maya@myrace.app',
      'password': 'Password123!',
    });
    final auth = AuthResult.fromJson(loginRes.data as Map<String, dynamic>);
    expect(auth.user.name, 'Maya');
    dio.options.headers['Authorization'] = 'Bearer ${auth.accessToken}';

    Future<dynamic> get(String path, [Map<String, dynamic>? query]) async =>
        (await dio.get(path, queryParameters: query)).data;

    final profile =
        Profile.fromJson(await get('/users/me/profile') as Map<String, dynamic>);
    expect(profile.name, isNotEmpty);

    final stats = (await get('/users/me/stats') as List)
        .map((e) => StatItem.fromJson(e as Map<String, dynamic>))
        .toList();
    expect(stats, isNotEmpty);

    final outfits = (await get('/users/me/outfits') as List)
        .map((e) => Outfit.fromJson(e as Map<String, dynamic>))
        .toList();
    expect(outfits, isNotEmpty);

    final trophies =
        TrophyCase.fromJson(await get('/users/me/trophies') as Map<String, dynamic>);
    expect(trophies.trophies, isNotEmpty);

    final today = (await get('/activities/today') as List)
        .map((e) => TodayStat.fromJson(e as Map<String, dynamic>))
        .toList();
    expect(today, hasLength(3));

    final feed = (await get('/feed', {'limit': 10}) as List)
        .map((e) => FeedItem.fromJson(e as Map<String, dynamic>))
        .toList();
    expect(feed, isNotEmpty);

    final mine = (await get('/races/mine') as List)
        .map((e) => MyRace.fromJson(e as Map<String, dynamic>))
        .toList();
    expect(mine, isNotEmpty);

    final open = (await get('/races/open') as List)
        .map((e) => OpenRace.fromJson(e as Map<String, dynamic>))
        .toList();
    expect(open, isNotEmpty);

    final detail = RaceDetail.fromJson(
        await get('/races/${mine.first.id}') as Map<String, dynamic>);
    expect(detail.rows, isNotEmpty);

    final podium = PodiumResult.fromJson(
        await get('/races/${mine.first.id}/podium') as Map<String, dynamic>);
    expect(podium.podium, hasLength(3));

    for (final category in LeaderboardCategory.values) {
      final rows = (await get('/leaderboard', {'category': category.wireValue})
              as List)
          .map((e) => LeaderboardRow.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(rows, isNotEmpty, reason: category.wireValue);
    }

    final groups = (await get('/friends/groups') as List)
        .map((e) => FriendGroup.fromJson(e as Map<String, dynamic>))
        .toList();
    expect(groups, isNotEmpty);

    final suggested = (await get('/friends/suggested') as List)
        .map((e) => SuggestedFriend.fromJson(e as Map<String, dynamic>))
        .toList();
    expect(suggested, isNotEmpty);

    final apps = (await get('/connected-apps') as List)
        .map((e) => ConnectedApp.fromJson(e as Map<String, dynamic>))
        .toList();
    // Apple Health, Google Fit, Strava + Snapchat Bitmoji.
    expect(apps, hasLength(4));
    expect(apps.map((a) => a.id), contains('snapchat'));
  });
}
