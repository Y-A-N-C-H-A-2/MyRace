import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/app_colors.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/signup_screen.dart';
import '../features/connected_apps/connected_apps_screen.dart';
import '../features/create_race/create_race_screen.dart';
import '../features/friends/friends_screen.dart';
import '../features/home/home_screen.dart';
import '../features/leaderboards/leaderboards_screen.dart';
import '../features/podium/podium_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/race_detail/race_detail_screen.dart';
import '../features/races/races_screen.dart';
import '../features/shell/app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ref.watch(authRefreshNotifierProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final status = ref.read(authControllerProvider);
      final location = state.matchedLocation;
      final onAuthScreen = location == '/login' || location == '/signup';
      final onSplash = location == '/splash';

      switch (status) {
        case AuthStatus.unknown:
          return onSplash ? null : '/splash';
        case AuthStatus.signedOut:
          return onAuthScreen ? null : '/login';
        case AuthStatus.signedIn:
          return (onSplash || onAuthScreen) ? '/home' : null;
      }
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const _SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/races',
              builder: (context, state) => const RacesScreen(),
              routes: [
                // Pushed on top of the Races tab; the Races tab stays
                // highlighted and back returns to Races.
                GoRoute(
                  path: 'create',
                  builder: (context, state) => const CreateRaceScreen(),
                ),
                GoRoute(
                  path: ':raceId',
                  builder: (context, state) => RaceDetailScreen(
                    raceId: state.pathParameters['raceId']!,
                  ),
                  routes: [
                    GoRoute(
                      path: 'podium',
                      builder: (context, state) => PodiumScreen(
                        raceId: state.pathParameters['raceId']!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/ranks',
              builder: (context, state) => const LeaderboardsScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/friends',
              builder: (context, state) => const FriendsScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'connected-apps',
                  builder: (context, state) => const ConnectedAppsScreen(),
                ),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
});

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: AppColors.logoGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: const Text('🏁', style: TextStyle(fontSize: 32, height: 1)),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
