import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/features/auth/auth_controller.dart';
import 'package:mobile/features/auth/login_screen.dart';
import 'package:mobile/main.dart';
import 'package:mobile/router/app_router.dart';

/// Auth stub that skips session restoration and reports a fixed status.
class _FakeAuthController extends AuthController {
  _FakeAuthController(this.status);

  final AuthStatus status;

  @override
  AuthStatus build() => status;
}

void main() {
  testWidgets('signed-out users are redirected to the login screen',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider
              .overrideWith(() => _FakeAuthController(AuthStatus.signedOut)),
        ],
        child: const MyRaceApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  test('router exposes all tab and pushed routes', () {
    final container = ProviderContainer(overrides: [
      authControllerProvider
          .overrideWith(() => _FakeAuthController(AuthStatus.signedIn)),
    ]);
    addTearDown(container.dispose);

    final router = container.read(appRouterProvider);
    final paths = <String>[];
    void collect(List<RouteBase> routes, String prefix) {
      for (final route in routes) {
        var next = prefix;
        if (route is GoRoute) {
          next = route.path.startsWith('/')
              ? route.path
              : '$prefix/${route.path}';
          paths.add(next);
        }
        collect(route.routes, next);
      }
    }

    collect(router.configuration.routes, '');

    expect(paths, containsAll(<String>[
      '/login',
      '/signup',
      '/home',
      '/races',
      '/races/create',
      '/races/:raceId',
      '/races/:raceId/podium',
      '/ranks',
      '/friends',
      '/profile',
      '/profile/connected-apps',
    ]));
  });
}
