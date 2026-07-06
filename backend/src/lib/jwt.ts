import jwt from 'jsonwebtoken';
import { env } from './env';
import { unauthorized } from './errors';

const ACCESS_TOKEN_TTL = '15m';

export interface AccessTokenPayload {
  sub: string; // user id
}

export function signAccessToken(userId: string): string {
  return jwt.sign({}, env.jwtAccessSecret, {
    subject: userId,
    expiresIn: ACCESS_TOKEN_TTL,
  });
}

export function verifyAccessToken(token: string): AccessTokenPayload {
  try {
    const decoded = jwt.verify(token, env.jwtAccessSecret);
    if (typeof decoded === 'string' || typeof decoded.sub !== 'string') {
      throw unauthorized('Invalid access token');
    }
    return { sub: decoded.sub };
  } catch (err) {
    if (err instanceof jwt.TokenExpiredError) {
      throw unauthorized('Access token expired');
    }
    throw unauthorized('Invalid access token');
  }
}
