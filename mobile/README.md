# MyRace — mobile app (Flutter)

The Flutter client for **MyRace** 🏁, a playful social fitness / habit-competition app
(Duolingo × BeReal × Strava). Implements all nine screens from `../docs/DESIGN_SPEC.md`
against the REST API defined in `../docs/API_CONTRACT.md` (served by `../backend`).

## Prerequisites

- **Flutter SDK** ≥ 3.32 (stable channel) with Dart ≥ 3.8 — https://docs.flutter.dev/get-started/install
- **iOS**: Xcode + CocoaPods (macOS only)
- **Android**: Android Studio / Android SDK (API 21+), an emulator or device
- The **MyRace backend** running locally: see `../backend` (defaults to `http://localhost:4000`).
  It seeds a demo account: `maya@myrace.app` / `Password123!`.

## Setup

```bash
cd mobile
flutter pub get
```

## Pointing the app at your local backend

The API base URL is resolved in `lib/core/env.dart`:

| Where you run the app        | Default base URL                 |
|------------------------------|----------------------------------|
| Android emulator             | `http://10.0.2.2:4000/api` (the emulator's alias for the host's localhost) |
| iOS simulator / desktop / web| `http://localhost:4000/api`      |

Override it for any target (e.g. a physical device on your LAN) with a build-time
constant:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.23:4000/api
```

Note: the dev backend is plain HTTP. This repo's Android manifest sets
`android:usesCleartextTraffic="true"` and the iOS Info.plist sets
`NSAllowsLocalNetworking` so the app can talk to the local dev server out of the box.
Lock these back down (and use HTTPS) before shipping a production build.

## Running

```bash
# Android (start an emulator first, or plug in a device)
flutter run -d android

# iOS (macOS; start a simulator or plug in a device)
cd ios && pod install && cd ..   # first run only, if prompted
flutter run -d ios
```

Sign in with the seeded demo account (`maya@myrace.app` / `Password123!`) or create a
new account from the signup screen.

## Snapchat Bitmoji avatars

When a user links Snapchat, their real **Bitmoji** replaces the blob mascot on every screen
(feed, races, leaderboards, podium, profile). Linking happens from **Profile → "Use your
Bitmoji"** or **Connected apps → Snapchat Bitmoji**: the app opens Snapchat's OAuth page in
the browser, Snapchat redirects back to the `myrace://snapchat-callback` deep link (registered
in `AndroidManifest.xml` and `Info.plist`), and the backend finishes the exchange.

This requires the backend to be configured with Snap Kit credentials — see
`../backend/README.md` ("Snapchat Bitmoji"). Without them the Connect button surfaces the
server's `SNAPCHAT_NOT_CONFIGURED` message and everyone keeps their blob avatar. Unlinking
(Profile → Unlink) reverts to the blob instantly.

## Tests & analysis

```bash
flutter analyze   # should report no issues
flutter test      # BlobAvatar + router smoke tests
```

## Project layout

```
lib/
  core/        theme, color/typography tokens, avatar palette, enums, env config
  data/
    models/    plain Dart models mirroring API_CONTRACT.md response shapes
    api/       Dio ApiClient (bearer + 401-refresh-retry interceptor), secure token storage
    repositories/  one repository per API section (auth, profile, races, leaderboard, friends, connected apps)
    providers.dart Riverpod providers (FutureProvider / AsyncNotifier per screen data source)
  features/    one folder per screen (home, races, create_race, race_detail, podium,
               leaderboards, friends, profile, connected_apps, auth, shell)
  widgets/     shared components (BlobAvatar, StatRing, PillTab, RaceCard, RankedRow,
               PrimaryButton/GradientCtaButton, animations, common tiles)
  router/      go_router config: StatefulShellRoute with 5 tab branches; Create race /
               Race detail / Podium push on the Races branch, Connected apps on Profile
```

## Design notes

- **Blob avatars** are rendered client-side by `BlobAvatar` from each user's two
  gradient colors (`avatarColorA`/`avatarColorB` in every API payload) — no images.
- **Responsive**: below 600 dp the app uses the bottom tab bar; at ≥ 600 dp the tabs
  become a persistent left nav rail and Home switches to a dashboard layout; at
  ≥ 1000 dp Home adds the always-visible "Friends right now" column.
- **Auth**: JWT access token (15 min) + rotating refresh token (30 d) stored in
  `flutter_secure_storage`; the Dio interceptor transparently refreshes on 401 and
  retries the original request once. On app start a stored session skips login.

