import { prisma } from '../lib/prisma';
import { hashPassword, verifyPassword } from '../lib/password';
import { signAccessToken } from '../lib/jwt';
import {
  generateRefreshToken,
  hashRefreshToken,
  refreshTokenExpiry,
} from '../lib/refreshTokens';
import { badRequest, conflict, unauthorized } from '../lib/errors';

// New sign-ups get a random blob-avatar palette from the design's fixed set.
const AVATAR_PALETTE: Array<[string, string]> = [
  ['#FFC98A', '#FF6B35'],
  ['#C4A5FF', '#7C3AED'],
  ['#FFE29A', '#FFB627'],
  ['#FFA8C5', '#F43F72'],
  ['#B9E8D8', '#2FB78E'],
  ['#FFB49A', '#F04E23'],
  ['#E4C9FF', '#A855F7'],
  ['#FFD9A0', '#F59E0B'],
  ['#FFC3B0', '#FB7185'],
  ['#C9E4FF', '#5B8DEF'],
  ['#D8F0B2', '#84CC16'],
];

export interface AuthUser {
  id: string;
  email: string;
  name: string;
}

interface AuthResult {
  user: AuthUser;
  accessToken: string;
  refreshToken: string;
}

async function issueTokens(userId: string): Promise<{ accessToken: string; refreshToken: string }> {
  const refreshToken = generateRefreshToken();
  await prisma.refreshToken.create({
    data: {
      userId,
      tokenHash: hashRefreshToken(refreshToken),
      expiresAt: refreshTokenExpiry(),
    },
  });
  return { accessToken: signAccessToken(userId), refreshToken };
}

export async function register(email: string, password: string, name: string): Promise<AuthResult> {
  const normalizedEmail = email.trim().toLowerCase();
  const existing = await prisma.user.findUnique({ where: { email: normalizedEmail } });
  if (existing) {
    throw conflict('EMAIL_TAKEN', 'An account with this email already exists');
  }

  const [avatarColorA, avatarColorB] =
    AVATAR_PALETTE[Math.floor(Math.random() * AVATAR_PALETTE.length)] ?? AVATAR_PALETTE[0]!;

  const user = await prisma.user.create({
    data: {
      email: normalizedEmail,
      passwordHash: await hashPassword(password),
      name: name.trim(),
      avatarColorA,
      avatarColorB,
    },
  });

  const tokens = await issueTokens(user.id);
  return { user: { id: user.id, email: user.email, name: user.name }, ...tokens };
}

export async function login(email: string, password: string): Promise<AuthResult> {
  const user = await prisma.user.findUnique({ where: { email: email.trim().toLowerCase() } });
  if (!user || !(await verifyPassword(password, user.passwordHash))) {
    throw unauthorized('Invalid email or password');
  }
  const tokens = await issueTokens(user.id);
  return { user: { id: user.id, email: user.email, name: user.name }, ...tokens };
}

/** Rotates the refresh token: the presented token is revoked and replaced. */
export async function refresh(presentedToken: string): Promise<{ accessToken: string; refreshToken: string }> {
  const tokenHash = hashRefreshToken(presentedToken);
  const stored = await prisma.refreshToken.findUnique({ where: { tokenHash } });

  if (!stored || stored.revokedAt || stored.expiresAt < new Date()) {
    throw unauthorized('Invalid or expired refresh token');
  }

  const newToken = generateRefreshToken();
  await prisma.$transaction([
    prisma.refreshToken.update({
      where: { id: stored.id },
      data: { revokedAt: new Date() },
    }),
    prisma.refreshToken.create({
      data: {
        userId: stored.userId,
        tokenHash: hashRefreshToken(newToken),
        expiresAt: refreshTokenExpiry(),
      },
    }),
  ]);

  return { accessToken: signAccessToken(stored.userId), refreshToken: newToken };
}

export async function logout(presentedToken: string): Promise<void> {
  if (!presentedToken) {
    throw badRequest('MISSING_REFRESH_TOKEN', 'refreshToken is required');
  }
  // Idempotent: revoking an unknown/already-revoked token is a no-op.
  await prisma.refreshToken.updateMany({
    where: { tokenHash: hashRefreshToken(presentedToken), revokedAt: null },
    data: { revokedAt: new Date() },
  });
}

export async function getAuthUser(userId: string): Promise<AuthUser> {
  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user) {
    throw unauthorized('User no longer exists');
  }
  return { id: user.id, email: user.email, name: user.name };
}
