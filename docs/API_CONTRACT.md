# MyRace — API contract (backend ⇄ Flutter app)

Both `/backend` and `/mobile` must conform to this contract exactly (paths, field names, enums)
so they integrate without either side guessing at the other's shape. If you need to deviate,
that's a signal to stop and reconsider rather than silently diverge.

Base URL in dev: `http://localhost:4000/api`. All non-auth endpoints require
`Authorization: Bearer <accessToken>`. All responses are JSON. Timestamps are ISO-8601 strings.
Money/points are plain integers.

## Conventions

- `avatarColorA` / `avatarColorB`: hex strings (e.g. `"#FFC98A"`, `"#FF6B35"`) — the two gradient
  stops used to render that user's blob avatar client-side (see `docs/DESIGN_SPEC.md` for the
  fixed palette used by seed users). The client renders the avatar; the backend never renders
  images.
- `bitmojiAvatarUrl`: nullable string. Present on **every** payload that carries
  `avatarColorA`/`avatarColorB` (profile, feed rows, race preview avatars, race detail rows,
  podium entries, leaderboard rows, suggested friends). When non-null it is the user's Snapchat
  Bitmoji image URL and clients render it instead of the blob; when null, render the blob from
  the two colors.
- `category` enum (races, activities, leaderboards): `"steps" | "pages" | "gym" | "mixed"`.
- `duration` enum (create race): `"3_days" | "1_week" | "2_weeks"`.
- `joinPolicy` enum (create race): `"friends" | "class" | "team" | "public"`.
- `movement` on leaderboard/race rows: signed integer; `> 0` = moved up N ranks since last
  period, `< 0` = moved down, `0` = unchanged. Client renders ▲/▼/— accordingly.
- Errors: `{ "error": { "code": "STRING_CODE", "message": "human readable" } }` with an
  appropriate 4xx/5xx status.

## Auth

```
POST /api/auth/register
  body: { email, password, name }
  200: { user: User, accessToken, refreshToken }

POST /api/auth/login
  body: { email, password }
  200: { user: User, accessToken, refreshToken }

POST /api/auth/refresh
  body: { refreshToken }
  200: { accessToken, refreshToken }

POST /api/auth/logout
  body: { refreshToken }
  204

GET /api/auth/me
  200: { user: User }
```

`User` (auth-scoped, minimal):
```ts
{ id: string, email: string, name: string }
```

Passwords hashed with bcrypt (cost ≥ 12). Access token: JWT, 15 min expiry. Refresh token:
opaque random token, stored hashed in DB, 30 day expiry, rotated on use.

## Profile

```
GET /api/users/me/profile
  200: {
    id, name, avatarColorA, avatarColorB,
    level: number, levelTitle: string,
    xp: number, xpToNext: number,        // e.g. xp=340, xpToNext=500
    xpUnlockHint: string,                // "160 XP to Level 13 — new scarf unlocks 🧣"
    streakDays: number,
    mood: "happy" | "fired" | "sleepy",
    moodBadge: string,                   // emoji
    moodLine: string,                    // "You're on a roll — 2 goals left today"
    pointsToday: number,
    totalPoints: number
  }

PATCH /api/users/me/profile
  body: subset of the above (client-editable fields only: name, mood)
  200: { ...same shape }

GET /api/users/me/stats
  200: [
    { label: "avg daily steps", val: "9.2k" },
    { label: "pages this month", val: "214" },
    { label: "gym sessions", val: "11" },
    { label: "best streak (days)", val: "21" }
  ]

GET /api/users/me/outfits
  200: [
    { id, emoji: "🧢", label: "Cap", unlocked: true },
    { id, emoji: "🧣", label: "Scarf", unlocked: false, unlockHint: "Lv 13" },
    ...
  ]

GET /api/users/me/trophies
  200: {
    summary: { gold: 2, silver: 3, bronze: 1 },
    trophies: [
      { id, emoji: "🥇", label: "Step-Off W1", unlocked: true },
      { id, emoji: "🔒", label: "Win 3 in a row", unlocked: false },
      ...
    ]
  }
```

## Today's activity (home stat rings)

```
GET /api/activities/today
  200: [
    { category: "steps", icon: "👟", value: 6842, target: 8000, unit: "steps",
      label: "of 8,000 steps", color: "#FF6B35" },
    { category: "pages", icon: "📖", value: 22, target: 30, unit: "pages",
      label: "of 30 pages", color: "#7C3AED" },
    { category: "gym", icon: "💪", value: 1, target: 1, unit: "sessions",
      label: "gym · done ✓", color: "#2FB78E" }
  ]
```
`value/target` (clamped to 1.0) drives the client's ring fill fraction.

## Friend activity feed

```
GET /api/feed?limit=10
  200: [
    { id, userId, name, avatarColorA, avatarColorB,
      text: "just logged 8,240 steps", emoji: "🔥",
      pointsLabel: "+82 pts", createdAt }
    ...
  ]
```

## Races (tournaments)

```
GET /api/races/mine
  200: [
    { id, name, category, icon, tileColor,
      groupLabel: "Steps · Dorm Floor 3",
      yourRank: 2, playerCount: 8,
      timeLeftLabel: "2d 14h", endsAt,
      previewAvatars: [ { userId, avatarColorA, avatarColorB }, ... up to 4 ]
    }
  ]

GET /api/races/open
  200: [
    { id, name, category, icon, tileColor,
      metaLabel: "Steps · CS 301 · 1 week · 14 in",
      joined: boolean
    }
  ]

POST /api/races
  body: { name, category, duration, joinPolicy }
  200: { id, name, category, ... }   // same shape as a "mine" race, rank/players reflect creator only
  409: RACE_NAME_TAKEN               // race names are unique; pick another name

POST /api/races/:id/join
  200: { joined: true }

GET /api/races/:id
  200: {
    id, name, category,
    groupLabel, playerCount, timeLeftLabel, endsAt,
    rows: [
      { rank, userId, name, avatarColorA, avatarColorB,
        score: "58,412", subtext: "9,102 today", movement: 0, isYou: false },
      ...
    ]
  }

GET /api/races/:id/podium
  200: {
    periodLabel: "DORM DASH · WEEK 3",
    podium: [
      { place: 1, userId, name, avatarColorA, avatarColorB, score, medal: "🥇" },
      { place: 2, ... , medal: "🥈" },
      { place: 3, ... , medal: "🥉" }
    ],
    bonusMedals: [
      { emoji: "📈", title: "Most Improved", who: "Tariq · +38% steps" },
      ...
    ],
    yourResultLine: "You took silver — +250 pts & a new trophy 🥈"
  }
```

`icon`/`tileColor` per category (defaults the client may also hardcode by category, backend just
needs to send *a* value consistently): steps `👟`/`#FFF1E0`, pages `📚`/`#F1E8FF`, gym `🏋️`/`#FFF3D6`,
mixed `🌀`/`#EAF7EF`.

## Leaderboards

```
GET /api/leaderboard?category=overall|steps|pages|gym
  200: [
    { rank, userId, name, avatarColorA, avatarColorB, score, movement, isYou }
  ]
```
`score` is a pre-formatted label (`"2,480 pts"`, `"58,412"`, `"412 pages"`, `"14 sessions"`) —
formatting rule (points vs raw count vs unit) depends on `category` and is decided server-side.

## Friends & groups

```
GET /api/friends/groups
  200: [
    { id, name, icon, tileColor, memberCountLabel: "14 members · Bookworm Battle live",
      badge: "you're #2" }
  ]

GET /api/friends/suggested
  200: [
    { id: userId, name, avatarColorA, avatarColorB, meta: "In CS 301 with you · Lv 9", added: false }
  ]

POST /api/friends/:userId/add
  200: { added: true }
```

## Connected apps

```
GET /api/connected-apps
  200: [
    { id: "apple_health", name: "Apple Health", icon: "❤️", tileColor: "#FDECEF",
      meta: "Steps · syncing automatically", connected: true, toggleable: false },
    { id: "google_fit", name: "Google Fit", icon: "🩵", tileColor: "#EAF3FE",
      meta: "Steps & workouts · syncing", connected: true, toggleable: false },
    { id: "strava", name: "Strava", icon: "🚴", tileColor: "#FFF1E0",
      meta: "Runs, rides & gym sessions", connected: false, toggleable: true }
  ]

POST /api/connected-apps/:id/toggle
  200: { id, connected: boolean }
```

The list also includes `{ id: "snapchat", name: "Snapchat Bitmoji", icon: "👻",
tileColor: "#FFFBD1", toggleable: false }` whose `connected` state reflects whether the user
has linked their Bitmoji. Toggling it returns `409 APP_REQUIRES_OAUTH` — connect via the
OAuth endpoints below instead.

## Snapchat Bitmoji (Snap Kit Login Kit)

Web-driven OAuth2 (no native Snap SDK). Requires `SNAP_CLIENT_ID` on the backend (from the
Snap developer portal, https://kit.snapchat.com). With only a **public** client ID the backend
runs PKCE (S256 challenge, verifier kept server-side encrypted inside the state JWT); if
`SNAP_CLIENT_SECRET` is also set it uses the confidential-client exchange instead. When
`SNAP_CLIENT_ID` is unset every endpoint here returns `503 SNAPCHAT_NOT_CONFIGURED` and
clients keep blob avatars.

```
GET /api/integrations/snapchat/authorize-url
  200: { url, state }
  // Open `url` in the system browser. `state` is a short-lived JWT bound to the
  // requesting user. Snapchat redirects to SNAP_REDIRECT_URI
  // (default myrace://snapchat-callback) with ?code=…&state=….

POST /api/integrations/snapchat/connect
  body: { code, state }
  200: { connected: true, bitmojiAvatarUrl }
  // Backend verifies state, exchanges the code (client secret stays server-side),
  // fetches the Bitmoji from Snap's /v1/me, persists it on the user.
  // 400 INVALID_STATE · 502 SNAPCHAT_TOKEN_EXCHANGE_FAILED · 502 BITMOJI_UNAVAILABLE

DELETE /api/integrations/snapchat
  200: { connected: false }   // unlink; avatar falls back to the blob
```

## Seed data

Seed the database with one primary demo account (email `maya@myrace.app` / password
`Password123!`) plus the full cast from the design (Sarah, Leo, Dev, Priya, Tariq, Emma, Jonas,
Zoe, Ana, Omar) so every screen above returns realistic, non-empty data out of the box —
mirror the sample values already listed in `project/MyRace.dc.html` (races: Dorm Dash, Bookworm
Battle, Office Olympics, Finals Week Step-Off, 5AM Club, Page Turners United, Marketing
Move-More; groups: CS 301 Study Group, Dorm Floor 3, Acme Marketing) and `docs/DESIGN_SPEC.md`
for the exact avatar colors per person. Provide a `npm run seed` script that is idempotent
(safe to re-run).
