import { Mood, User } from '@prisma/client';
import { prisma } from '../lib/prisma';
import { notFound } from '../lib/errors';
import { MOOD_META, daysAgo, formatCompact, today } from '../lib/format';

export interface ProfileDto {
  id: string;
  name: string;
  avatarColorA: string;
  avatarColorB: string;
  bitmojiAvatarUrl: string | null;
  level: number;
  levelTitle: string;
  xp: number;
  xpToNext: number;
  xpUnlockHint: string;
  streakDays: number;
  mood: Mood;
  moodBadge: string;
  moodLine: string;
  pointsToday: number;
  totalPoints: number;
}

async function getUserOrThrow(userId: string): Promise<User> {
  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user) throw notFound('USER_NOT_FOUND', 'User not found');
  return user;
}

async function pointsToday(userId: string): Promise<number> {
  const agg = await prisma.dailyActivity.aggregate({
    where: { userId, date: today() },
    _sum: { points: true },
  });
  return agg._sum.points ?? 0;
}

async function xpUnlockHint(user: User): Promise<string> {
  const remaining = Math.max(0, user.xpToNext - user.xp);
  const nextLevel = user.level + 1;
  const nextUnlock = await prisma.outfit.findFirst({
    where: { unlockLevel: nextLevel },
    orderBy: { sortOrder: 'asc' },
  });
  if (nextUnlock) {
    return `${remaining} XP to Level ${nextLevel} — new ${nextUnlock.label.toLowerCase()} unlocks ${nextUnlock.emoji}`;
  }
  return `${remaining} XP to Level ${nextLevel}`;
}

async function toProfileDto(user: User): Promise<ProfileDto> {
  const mood = MOOD_META[user.mood];
  return {
    id: user.id,
    name: user.name,
    avatarColorA: user.avatarColorA,
    avatarColorB: user.avatarColorB,
      bitmojiAvatarUrl: user.bitmojiAvatarUrl,
    level: user.level,
    levelTitle: user.levelTitle,
    xp: user.xp,
    xpToNext: user.xpToNext,
    xpUnlockHint: await xpUnlockHint(user),
    streakDays: user.streakDays,
    mood: user.mood,
    moodBadge: mood.badge,
    moodLine: mood.line,
    pointsToday: await pointsToday(user.id),
    totalPoints: user.totalPoints,
  };
}

export async function getProfile(userId: string): Promise<ProfileDto> {
  return toProfileDto(await getUserOrThrow(userId));
}

export async function updateProfile(
  userId: string,
  patch: { name?: string; mood?: Mood },
): Promise<ProfileDto> {
  await getUserOrThrow(userId);
  const user = await prisma.user.update({
    where: { id: userId },
    data: {
      ...(patch.name !== undefined ? { name: patch.name } : {}),
      ...(patch.mood !== undefined ? { mood: patch.mood } : {}),
    },
  });
  return toProfileDto(user);
}

export async function getStats(userId: string): Promise<Array<{ label: string; val: string }>> {
  const user = await getUserOrThrow(userId);
  const now = new Date();
  const monthStart = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), 1));

  const [stepDays, pagesMonth, gymMonth] = await Promise.all([
    prisma.dailyActivity.findMany({
      where: { userId, category: 'steps', date: { gte: daysAgo(30) } },
      select: { value: true },
    }),
    prisma.dailyActivity.aggregate({
      where: { userId, category: 'pages', date: { gte: monthStart } },
      _sum: { value: true },
    }),
    prisma.dailyActivity.aggregate({
      where: { userId, category: 'gym', date: { gte: daysAgo(30) } },
      _sum: { value: true },
    }),
  ]);

  const avgSteps =
    stepDays.length > 0
      ? Math.round(stepDays.reduce((sum, d) => sum + d.value, 0) / stepDays.length)
      : 0;

  return [
    { label: 'avg daily steps', val: formatCompact(avgSteps) },
    { label: 'pages this month', val: String(pagesMonth._sum.value ?? 0) },
    { label: 'gym sessions', val: String(gymMonth._sum.value ?? 0) },
    { label: 'best streak (days)', val: String(user.bestStreakDays) },
  ];
}

export async function getOutfits(userId: string): Promise<
  Array<{ id: string; emoji: string; label: string; unlocked: boolean; unlockHint?: string }>
> {
  const [catalog, owned] = await Promise.all([
    prisma.outfit.findMany({ orderBy: { sortOrder: 'asc' } }),
    prisma.userOutfit.findMany({ where: { userId }, select: { outfitId: true } }),
  ]);
  const ownedIds = new Set(owned.map((o) => o.outfitId));

  return catalog.map((o) => {
    const unlocked = ownedIds.has(o.id);
    return {
      id: o.id,
      emoji: o.emoji,
      label: o.label,
      unlocked,
      ...(!unlocked && o.unlockHint ? { unlockHint: o.unlockHint } : {}),
    };
  });
}

export async function getTrophies(userId: string): Promise<{
  summary: { gold: number; silver: number; bronze: number };
  trophies: Array<{ id: string; emoji: string; label: string; unlocked: boolean }>;
}> {
  const [catalog, earned] = await Promise.all([
    prisma.trophy.findMany({ orderBy: { sortOrder: 'asc' } }),
    prisma.userTrophy.findMany({ where: { userId }, include: { trophy: true } }),
  ]);
  const earnedIds = new Set(earned.map((e) => e.trophyId));

  const summary = { gold: 0, silver: 0, bronze: 0 };
  for (const e of earned) {
    if (e.trophy.kind === 'gold') summary.gold += 1;
    else if (e.trophy.kind === 'silver') summary.silver += 1;
    else if (e.trophy.kind === 'bronze') summary.bronze += 1;
  }

  return {
    summary,
    trophies: catalog.map((t) => {
      const unlocked = earnedIds.has(t.id);
      return {
        id: t.id,
        emoji: unlocked ? t.emoji : '🔒',
        label: t.label,
        unlocked,
      };
    }),
  };
}
