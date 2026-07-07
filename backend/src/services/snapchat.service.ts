import crypto from 'crypto';
import jwt from 'jsonwebtoken';
import { env } from '../lib/env';
import { prisma } from '../lib/prisma';
import { AppError, badRequest } from '../lib/errors';

/**
 * Snapchat Bitmoji via Snap Kit's Login Kit OAuth2 flow, driven web-side so it
 * needs no native Snap SDK:
 *
 *  1. App asks GET /integrations/snapchat/authorize-url and opens the returned
 *     URL in the system browser. `state` is a short-lived JWT bound to the user.
 *  2. Snapchat redirects to SNAP_REDIRECT_URI (a myrace:// deep link) with
 *     ?code=…&state=….
 *  3. App posts { code, state } to /integrations/snapchat/connect; we verify
 *     state, exchange the code, fetch the Bitmoji avatar from /v1/me, and
 *     persist it.
 *
 * Two client types are supported, keyed off SNAP_CLIENT_SECRET:
 *  - **Public client + PKCE** (secret unset): we generate the code_verifier,
 *    send its S256 challenge on the authorize URL, and present the verifier at
 *    exchange. The verifier rides inside the state JWT AES-256-GCM-encrypted —
 *    state transits the browser redirect, so it must not be readable there;
 *    only this server can decrypt it, and /connect additionally requires the
 *    user's own bearer token, so an app that intercepts the redirect can do
 *    nothing with it.
 *  - **Confidential client** (secret set): classic Basic-auth code exchange.
 *
 * Endpoints per https://developers.snap.com/snap-kit/login-kit (verify against
 * current docs when registering the app in the Snap developer portal).
 */
const SNAP_AUTHORIZE_URL = 'https://accounts.snapchat.com/accounts/oauth2/auth';
const SNAP_TOKEN_URL = 'https://accounts.snapchat.com/accounts/oauth2/token';
const SNAP_ME_URL = 'https://kit.api.snapchat.com/v1/me';
const SNAP_BITMOJI_SCOPE = 'https://auth.snapchat.com/oauth2/api/user.bitmoji.avatar';

const STATE_TTL = '10m';
const STATE_AUDIENCE = 'snapchat-oauth-state';

function assertConfigured(): void {
  if (!env.snapClientId) {
    throw new AppError(
      503,
      'SNAPCHAT_NOT_CONFIGURED',
      'Snapchat integration is not configured on this server. ' +
        'Set SNAP_CLIENT_ID (see backend/README.md).',
    );
  }
}

const usePkce = (): boolean => !env.snapClientSecret;

// ── code_verifier encryption (AES-256-GCM, key derived from the JWT secret) ──

const verifierKey = (): Buffer =>
  crypto.createHash('sha256').update(`snap-verifier:${env.jwtAccessSecret}`).digest();

function encryptVerifier(verifier: string): string {
  const iv = crypto.randomBytes(12);
  const cipher = crypto.createCipheriv('aes-256-gcm', verifierKey(), iv);
  const enc = Buffer.concat([cipher.update(verifier, 'utf8'), cipher.final()]);
  return Buffer.concat([iv, cipher.getAuthTag(), enc]).toString('base64url');
}

function decryptVerifier(blob: string): string {
  const raw = Buffer.from(blob, 'base64url');
  const decipher = crypto.createDecipheriv('aes-256-gcm', verifierKey(), raw.subarray(0, 12));
  decipher.setAuthTag(raw.subarray(12, 28));
  return Buffer.concat([decipher.update(raw.subarray(28)), decipher.final()]).toString('utf8');
}

// ── flow ─────────────────────────────────────────────────────────────────────

export function getAuthorizeUrl(userId: string): { url: string; state: string } {
  assertConfigured();

  const claims: Record<string, string> = {};
  const url = new URL(SNAP_AUTHORIZE_URL);
  url.searchParams.set('client_id', env.snapClientId);
  url.searchParams.set('redirect_uri', env.snapRedirectUri);
  url.searchParams.set('response_type', 'code');
  url.searchParams.set('scope', SNAP_BITMOJI_SCOPE);

  if (usePkce()) {
    const verifier = crypto.randomBytes(32).toString('base64url'); // 43 chars
    const challenge = crypto.createHash('sha256').update(verifier).digest('base64url');
    url.searchParams.set('code_challenge', challenge);
    url.searchParams.set('code_challenge_method', 'S256');
    claims.v = encryptVerifier(verifier);
  }

  const state = jwt.sign(claims, env.jwtAccessSecret, {
    subject: userId,
    audience: STATE_AUDIENCE,
    expiresIn: STATE_TTL,
  });
  url.searchParams.set('state', state);
  return { url: url.toString(), state };
}

/** Validates the state belongs to this user; returns the PKCE verifier if present. */
function verifyState(state: string, userId: string): string | null {
  try {
    const decoded = jwt.verify(state, env.jwtAccessSecret, { audience: STATE_AUDIENCE });
    if (typeof decoded === 'string' || decoded.sub !== userId) {
      throw badRequest('INVALID_STATE', 'OAuth state does not belong to this user');
    }
    return typeof decoded.v === 'string' ? decryptVerifier(decoded.v) : null;
  } catch (err) {
    if (err instanceof AppError) throw err;
    throw badRequest('INVALID_STATE', 'OAuth state is invalid or expired — restart the connect flow');
  }
}

interface SnapTokenResponse {
  access_token?: string;
}

interface SnapMeResponse {
  data?: { me?: { externalId?: string; bitmoji?: { avatar?: string } } };
}

async function exchangeCode(code: string, verifier: string | null): Promise<string> {
  const params = new URLSearchParams({
    grant_type: 'authorization_code',
    code,
    redirect_uri: env.snapRedirectUri,
  });
  const headers: Record<string, string> = {
    'Content-Type': 'application/x-www-form-urlencoded',
  };

  if (verifier) {
    // Public client (PKCE): prove possession of the verifier instead of a secret.
    params.set('client_id', env.snapClientId);
    params.set('code_verifier', verifier);
  } else {
    const basic = Buffer.from(`${env.snapClientId}:${env.snapClientSecret}`).toString('base64');
    headers.Authorization = `Basic ${basic}`;
  }

  const res = await fetch(SNAP_TOKEN_URL, { method: 'POST', headers, body: params });
  const body = (await res.json().catch(() => ({}))) as SnapTokenResponse;
  if (!res.ok || !body.access_token) {
    throw new AppError(
      502,
      'SNAPCHAT_TOKEN_EXCHANGE_FAILED',
      `Snapchat rejected the authorization code (HTTP ${res.status})`,
    );
  }
  return body.access_token;
}

async function fetchBitmoji(
  accessToken: string,
): Promise<{ externalId: string | null; avatarUrl: string }> {
  const res = await fetch(SNAP_ME_URL, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ query: '{me{externalId bitmoji{avatar}}}' }),
  });
  const body = (await res.json().catch(() => ({}))) as SnapMeResponse;
  const me = body.data?.me;
  if (!res.ok || !me?.bitmoji?.avatar) {
    throw new AppError(
      502,
      'BITMOJI_UNAVAILABLE',
      'Could not fetch a Bitmoji for this Snapchat account — make sure it has a Bitmoji linked',
    );
  }
  return { externalId: me.externalId ?? null, avatarUrl: me.bitmoji.avatar };
}

export async function connect(
  userId: string,
  code: string,
  state: string,
): Promise<{ connected: true; bitmojiAvatarUrl: string }> {
  assertConfigured();
  const verifier = verifyState(state, userId);
  const accessToken = await exchangeCode(code, verifier);
  const { externalId, avatarUrl } = await fetchBitmoji(accessToken);

  await prisma.user.update({
    where: { id: userId },
    data: { bitmojiAvatarUrl: avatarUrl, snapExternalId: externalId },
  });
  return { connected: true, bitmojiAvatarUrl: avatarUrl };
}

export async function disconnect(userId: string): Promise<{ connected: false }> {
  await prisma.user.update({
    where: { id: userId },
    data: { bitmojiAvatarUrl: null, snapExternalId: null },
  });
  return { connected: false };
}

export async function isConnected(userId: string): Promise<boolean> {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    select: { bitmojiAvatarUrl: true },
  });
  return !!user?.bitmojiAvatarUrl;
}
