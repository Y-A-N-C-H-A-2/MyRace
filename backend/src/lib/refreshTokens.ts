import crypto from 'crypto';
import { env } from './env';

export const REFRESH_TOKEN_TTL_DAYS = 30;

/** Generates a new opaque refresh token (returned to the client verbatim). */
export function generateRefreshToken(): string {
  return crypto.randomBytes(48).toString('base64url');
}

/**
 * Refresh tokens are opaque and stored hashed. An HMAC keyed with the refresh
 * secret means a leaked DB dump alone cannot forge or reuse tokens.
 */
export function hashRefreshToken(token: string): string {
  return crypto.createHmac('sha256', env.jwtRefreshSecret).update(token).digest('hex');
}

export function refreshTokenExpiry(from = new Date()): Date {
  return new Date(from.getTime() + REFRESH_TOKEN_TTL_DAYS * 24 * 60 * 60 * 1000);
}
