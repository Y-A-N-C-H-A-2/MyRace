# MyRace backend

TypeScript REST API for the MyRace social fitness app (Express + Prisma + PostgreSQL).
Implements `docs/API_CONTRACT.md` exactly — base URL in dev is `http://localhost:4000/api`.

## Prerequisites

- Node.js >= 20
- Docker (for the Postgres container)

## Getting started

```bash
cd backend
cp .env.example .env         # defaults match docker-compose.yml
docker compose up -d         # starts postgres:16 on localhost:5432
npm install
npx prisma migrate dev       # creates the schema (also runs the seed on first migrate)
npm run seed                 # idempotent demo data — safe to re-run
npm run dev                  # tsx watch mode on port 4000
```

Demo account: **maya@myrace.app** / **Password123!** (plus Sarah, Leo, Dev, Priya,
Tariq, Emma, Jonas, Zoe, Ana, Omar — all `<name>@myrace.app` with the same password).

Quick smoke test:

```bash
TOKEN=$(curl -s localhost:4000/api/auth/login \
  -H 'content-type: application/json' \
  -d '{"email":"maya@myrace.app","password":"Password123!"}' | jq -r .accessToken)
curl -s localhost:4000/api/races/mine -H "Authorization: Bearer $TOKEN" | jq
```

## Scripts

| Script | What it does |
|---|---|
| `npm run dev` | dev server with reload (`tsx watch`) |
| `npm run build` | compile to `dist/` |
| `npm start` | run compiled server |
| `npm run prisma:migrate` | `prisma migrate dev` |
| `npm run seed` | idempotent demo seed |
| `npm run lint` | ESLint over `src/` |

## Endpoints

All non-auth routes require `Authorization: Bearer <accessToken>`.
Errors are `{ "error": { "code", "message" } }`.

- `POST /api/auth/register` · `POST /api/auth/login` · `POST /api/auth/refresh` · `POST /api/auth/logout` · `GET /api/auth/me`
- `GET|PATCH /api/users/me/profile` · `GET /api/users/me/stats` · `GET /api/users/me/outfits` · `GET /api/users/me/trophies`
- `GET /api/activities/today` — home stat rings
- `GET /api/feed?limit=10` — friend activity feed
- `GET /api/races/mine` · `GET /api/races/open` · `POST /api/races` · `POST /api/races/:id/join` · `GET /api/races/:id` · `GET /api/races/:id/podium`
- `GET /api/leaderboard?category=overall|steps|pages|gym`
- `GET /api/friends/groups` · `GET /api/friends/suggested` · `POST /api/friends/:userId/add`
- `GET /api/connected-apps` · `POST /api/connected-apps/:id/toggle`

## Snapchat Bitmoji (optional)

Users can link their Snapchat account so their real Bitmoji replaces the blob avatar
everywhere. This uses Snap Kit's **Login Kit** OAuth2 flow, driven entirely web-side —
the client secret never leaves this backend.

Setup:

1. Create an app at the Snap developer portal (https://kit.snapchat.com), enable
   **Login Kit** with the Bitmoji avatar scope, and register the redirect URI
   `myrace://snapchat-callback` (must match `SNAP_REDIRECT_URI`).
2. Put the credentials in `.env`. Two options:

   **Public client + PKCE (simplest — no secret):**
   ```
   SNAP_CLIENT_ID=your-public-oauth2-client-id
   SNAP_REDIRECT_URI=myrace://snapchat-callback
   ```
   When `SNAP_CLIENT_SECRET` is unset the server automatically runs the PKCE flow:
   S256 `code_challenge` on the authorize URL, and the `code_verifier` (carried
   AES-256-GCM-encrypted inside the state JWT) at token exchange.

   **Confidential client (server-managed secret):**
   ```
   SNAP_CLIENT_ID=your-confidential-client-id
   SNAP_CLIENT_SECRET=your-client-secret
   SNAP_REDIRECT_URI=myrace://snapchat-callback
   ```

3. Restart the server. `GET /api/integrations/snapchat/authorize-url` now returns a real
   authorize URL; the mobile app takes it from there.

When `SNAP_CLIENT_ID` is unset the endpoints return `503 SNAPCHAT_NOT_CONFIGURED` and every
client falls back to blob avatars — the rest of the API is unaffected. Snap's endpoints
(`accounts.snapchat.com/accounts/oauth2/*`, `kit.api.snapchat.com/v1/me`) are current as of
this writing; verify against Snap's docs if the flow ever starts failing.

## Auth model

- Access token: JWT (HS256), 15 min expiry, `JWT_ACCESS_SECRET`.
- Refresh token: opaque 384-bit random value, stored HMAC-SHA256-hashed,
  30-day expiry, rotated on every `/auth/refresh` (old token revoked).
- Passwords: bcrypt, cost 12.
