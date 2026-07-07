import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api/api_client.dart';
import 'models/activity_models.dart';
import 'models/connected_app_model.dart';
import 'models/friends_models.dart';
import 'models/leaderboard_models.dart';
import 'models/profile_models.dart';
import 'models/race_models.dart';
import 'repositories/auth_repository.dart';
import 'repositories/connected_apps_repository.dart';
import 'repositories/snapchat_repository.dart';
import 'repositories/friends_repository.dart';
import 'repositories/leaderboard_repository.dart';
import 'repositories/profile_repository.dart';
import 'repositories/race_repository.dart';
import '../features/auth/auth_controller.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    onSessionExpired: () {
      // A refresh failed mid-flight: drop back to the signed-out state so the
      // router redirects to login.
      ref.read(authControllerProvider.notifier).onSessionExpired();
    },
  );
});

final authRepositoryProvider =
    Provider<AuthRepository>((ref) => AuthRepository(ref.watch(apiClientProvider)));
final profileRepositoryProvider =
    Provider<ProfileRepository>((ref) => ProfileRepository(ref.watch(apiClientProvider)));
final raceRepositoryProvider =
    Provider<RaceRepository>((ref) => RaceRepository(ref.watch(apiClientProvider)));
final leaderboardRepositoryProvider = Provider<LeaderboardRepository>(
    (ref) => LeaderboardRepository(ref.watch(apiClientProvider)));
final friendsRepositoryProvider =
    Provider<FriendsRepository>((ref) => FriendsRepository(ref.watch(apiClientProvider)));
final connectedAppsRepositoryProvider = Provider<ConnectedAppsRepository>(
    (ref) => ConnectedAppsRepository(ref.watch(apiClientProvider)));
final snapchatRepositoryProvider =
    Provider<SnapchatRepository>((ref) => SnapchatRepository(ref.watch(apiClientProvider)));

// ── Profile / Home ──────────────────────────────────────────────────────────

final profileProvider = FutureProvider<Profile>((ref) {
  ref.watch(authGateProvider);
  return ref.watch(profileRepositoryProvider).getProfile();
});

final todayStatsProvider = FutureProvider<List<TodayStat>>((ref) {
  ref.watch(authGateProvider);
  return ref.watch(profileRepositoryProvider).getTodayActivities();
});

final feedProvider = FutureProvider<List<FeedItem>>((ref) {
  ref.watch(authGateProvider);
  return ref.watch(profileRepositoryProvider).getFeed(limit: 10);
});

final personalStatsProvider = FutureProvider<List<StatItem>>((ref) {
  ref.watch(authGateProvider);
  return ref.watch(profileRepositoryProvider).getStats();
});

final outfitsProvider = FutureProvider<List<Outfit>>((ref) {
  ref.watch(authGateProvider);
  return ref.watch(profileRepositoryProvider).getOutfits();
});

final trophiesProvider = FutureProvider<TrophyCase>((ref) {
  ref.watch(authGateProvider);
  return ref.watch(profileRepositoryProvider).getTrophies();
});

// ── Races ───────────────────────────────────────────────────────────────────

final myRacesProvider = FutureProvider<List<MyRace>>((ref) {
  ref.watch(authGateProvider);
  return ref.watch(raceRepositoryProvider).getMyRaces();
});

/// Open races with local "Joined" state layered on top via [OpenRacesNotifier].
final openRacesProvider =
    AsyncNotifierProvider<OpenRacesNotifier, List<OpenRace>>(OpenRacesNotifier.new);

class OpenRacesNotifier extends AsyncNotifier<List<OpenRace>> {
  @override
  Future<List<OpenRace>> build() {
    ref.watch(authGateProvider);
    return ref.watch(raceRepositoryProvider).getOpenRaces();
  }

  Future<void> join(String raceId) async {
    final current = state.valueOrNull;
    if (current == null) return;
    // Optimistic update.
    state = AsyncData([
      for (final race in current)
        race.id == raceId ? race.copyWith(joined: true) : race,
    ]);
    try {
      await ref.read(raceRepositoryProvider).joinRace(raceId);
      ref.invalidate(myRacesProvider);
    } catch (_) {
      // Roll back on failure.
      state = AsyncData(current);
      rethrow;
    }
  }
}

final raceDetailProvider =
    FutureProvider.family<RaceDetail, String>((ref, raceId) {
  ref.watch(authGateProvider);
  return ref.watch(raceRepositoryProvider).getRaceDetail(raceId);
});

final podiumProvider = FutureProvider.family<PodiumResult, String>((ref, raceId) {
  ref.watch(authGateProvider);
  return ref.watch(raceRepositoryProvider).getPodium(raceId);
});

// ── Leaderboards ────────────────────────────────────────────────────────────

final leaderboardProvider =
    FutureProvider.family<List<LeaderboardRow>, LeaderboardCategory>((ref, category) {
  ref.watch(authGateProvider);
  return ref.watch(leaderboardRepositoryProvider).getLeaderboard(category);
});

// ── Friends ─────────────────────────────────────────────────────────────────

final friendGroupsProvider = FutureProvider<List<FriendGroup>>((ref) {
  ref.watch(authGateProvider);
  return ref.watch(friendsRepositoryProvider).getGroups();
});

final suggestedFriendsProvider =
    AsyncNotifierProvider<SuggestedFriendsNotifier, List<SuggestedFriend>>(
        SuggestedFriendsNotifier.new);

class SuggestedFriendsNotifier extends AsyncNotifier<List<SuggestedFriend>> {
  @override
  Future<List<SuggestedFriend>> build() {
    ref.watch(authGateProvider);
    return ref.watch(friendsRepositoryProvider).getSuggested();
  }

  Future<void> add(String userId) async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData([
      for (final friend in current)
        friend.id == userId ? friend.copyWith(added: true) : friend,
    ]);
    try {
      await ref.read(friendsRepositoryProvider).addFriend(userId);
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
  }
}

// ── Connected apps ──────────────────────────────────────────────────────────

final connectedAppsProvider =
    AsyncNotifierProvider<ConnectedAppsNotifier, List<ConnectedApp>>(
        ConnectedAppsNotifier.new);

class ConnectedAppsNotifier extends AsyncNotifier<List<ConnectedApp>> {
  @override
  Future<List<ConnectedApp>> build() {
    ref.watch(authGateProvider);
    return ref.watch(connectedAppsRepositoryProvider).getApps();
  }

  Future<void> toggle(String appId) async {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData([
      for (final app in current)
        app.id == appId ? app.copyWith(connected: !app.connected) : app,
    ]);
    try {
      final connected =
          await ref.read(connectedAppsRepositoryProvider).toggle(appId);
      final latest = state.valueOrNull;
      if (latest != null) {
        state = AsyncData([
          for (final app in latest)
            app.id == appId ? app.copyWith(connected: connected) : app,
        ]);
      }
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
  }
}


// ── Snapchat Bitmoji ────────────────────────────────────────────────────────

/// Runs the full Snapchat OAuth flow, then refreshes everything that renders
/// avatars so the new Bitmoji shows up immediately.
final snapchatConnectControllerProvider =
    AsyncNotifierProvider<SnapchatConnectController, void>(
        SnapchatConnectController.new);

class SnapchatConnectController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> connect() async {
    state = const AsyncLoading();
    try {
      await ref.read(snapchatRepositoryProvider).connect();
      _refreshAvatarConsumers();
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> disconnect() async {
    state = const AsyncLoading();
    try {
      await ref.read(snapchatRepositoryProvider).disconnect();
      _refreshAvatarConsumers();
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  void _refreshAvatarConsumers() {
    ref.invalidate(profileProvider);
    ref.invalidate(connectedAppsProvider);
    ref.invalidate(feedProvider);
  }
}
