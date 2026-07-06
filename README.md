# MyRace 🏁

A playful social fitness & habit-competition app — friends, classmates, and coworkers
compete in "races" across everyday healthy habits (steps 👟, book pages 📖, gym sessions 💪,
or mixed 🌀), earn points and medals, climb leaderboards, and cheer each other on through a
live activity feed. Think **Duolingo × BeReal × Strava**.

Built from a [Claude Design](https://claude.ai/design) mockup — the original interactive
prototype and chat transcript live in [`design/`](design/).

## Repository layout

| Path | What it is |
|---|---|
| [`mobile/`](mobile/) | **Flutter app** (iOS + Android) — all 9 screens, responsive tablet layout, real auth flow. See its README for setup. |
| [`backend/`](backend/) | **REST API** — Node 22 · Express · TypeScript · Prisma · PostgreSQL, with JWT auth + refresh-token rotation and seeded demo data. See its README for setup. |
| [`docs/`](docs/) | [`DESIGN_SPEC.md`](docs/DESIGN_SPEC.md) — the design distilled into an implementation spec (colors, typography, avatar construction, every screen). [`API_CONTRACT.md`](docs/API_CONTRACT.md) — the REST contract both halves are built against. |
| [`design/`](design/) | The original Claude Design handoff bundle (HTML prototype + chat transcript), kept for reference. |

## Quick start

**1. Backend** (requires Docker + Node 22):

```bash
cd backend
cp .env.example .env
docker compose up -d          # Postgres 16
npm install
npx prisma migrate dev        # create schema
npm run seed                  # demo data (idempotent)
npm run dev                   # API on http://localhost:4000
```

**2. Mobile** (requires Flutter ≥ 3.32):

```bash
cd mobile
flutter pub get
flutter run                   # pick an emulator/device
```

**3. Log in** with the seeded demo account: `maya@myrace.app` / `Password123!`
(or sign up — registration works too).

The app defaults to `http://10.0.2.2:4000` (Android emulator) / `http://localhost:4000`
(iOS simulator); override with `--dart-define=API_BASE_URL=…` — details in
[`mobile/README.md`](mobile/README.md).

## Screens

Home dashboard (avatar, XP, streak, stat rings, friends feed) · Races (mine / browse open) ·
Create race · Live race leaderboard · Podium & bonus medals (with confetti 🎉) ·
Leaderboards (overall / per category) · Friends & groups · Profile (outfits, trophy case,
stats) · Connected apps (Apple Health / Google Fit / Strava).
