import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';

enum AuthStatus { unknown, signedIn, signedOut }

/// Global auth state. The router redirects based on this, and data providers
/// watch [authGateProvider] so that everything refetches for a new session.
class AuthController extends Notifier<AuthStatus> {
  @override
  AuthStatus build() {
    _restoreSession();
    return AuthStatus.unknown;
  }

  Future<void> _restoreSession() async {
    final repo = ref.read(authRepositoryProvider);
    final hasSession = await repo.hasStoredSession();
    if (!hasSession) {
      state = AuthStatus.signedOut;
      return;
    }
    try {
      // Validates the stored tokens (the interceptor silently refreshes an
      // expired access token using the refresh token).
      await repo.me();
      state = AuthStatus.signedIn;
    } catch (_) {
      state = AuthStatus.signedOut;
    }
  }

  Future<void> login({required String email, required String password}) async {
    await ref.read(authRepositoryProvider).login(email: email, password: password);
    state = AuthStatus.signedIn;
  }

  Future<void> register({
    required String email,
    required String password,
    required String name,
  }) async {
    await ref
        .read(authRepositoryProvider)
        .register(email: email, password: password, name: name);
    state = AuthStatus.signedIn;
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = AuthStatus.signedOut;
  }

  void onSessionExpired() {
    if (state == AuthStatus.signedIn) {
      state = AuthStatus.signedOut;
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthStatus>(AuthController.new);

/// Bumped every time the user signs in, so per-session data providers rebuild
/// (they `ref.watch` this). Signed-out state also invalidates them, which is
/// harmless — they won't be listened to while on the auth screens.
final authGateProvider = Provider<AuthStatus>((ref) {
  return ref.watch(authControllerProvider);
});

/// A [ChangeNotifier] adapter so GoRouter can refresh on auth changes.
class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier(Ref ref) {
    ref.listen<AuthStatus>(authControllerProvider, (_, _) => notifyListeners());
  }
}

final authRefreshNotifierProvider =
    Provider<AuthRefreshNotifier>((ref) => AuthRefreshNotifier(ref));
