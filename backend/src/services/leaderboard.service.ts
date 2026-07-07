import { Category } from '@prisma/client';
import { prisma } from '../lib/prisma';
import { badRequest } from '../lib/errors';
import { daysAgo, scoreLabel, today } from '../lib/format';

export type LeaderboardCategory = 'overall' | 'steps' | 'pages' | 'gym';

// Rolling window per category: steps race weekly, pages/gym are monthly-scale.
const WINDOW_DAYS: Record<'steps' | 'pages' | 'gym', number> = {
  steps: 7,
  pages: 30,
  gym: 30,
};

export interface LeaderboardRowDto {
  rank: number;
  userId: string;
  name: string;
  avatarColorA: string;
  avatarColorB: string;
  bitmojiAvatarUrl: string | null;
  score: string;
  movement: number;
  isYou: boolean;
}

export function parseCategory(raw: unknown): LeaderboardCategory {
  const value = typeof raw === 'string' && raw.length > 0 ? raw : 'overall';
  if (value === 'overall' || value === 'steps' || value === 'pages' || value === 'gym') {
    return value;
  }
  throw badRequest('INVALID_CATEGORY', 'category must be one of overall|steps|pages|gym');
}

async function circleUserIds(userId: string): Promise<string[]> {
  const friendships = await prisma.friendship.findMany({
    where: { OR: [{ userId }, { friendId: userId }] },
    select: { userId: true, friendId: true },
  });
  const ids = new Set<string>([userId]);
  for (const f of friendships) {
    ids.add(f.userId === userId ? f.friendId : f.userId);
  }
  return [...ids];
}

function rankOf(totals: Map<string, number>, ids: string[]): Map<string, number> {
  const sorted = [...ids].sort((a, b) => (totals.get(b) ?? 0) - (totals.get(a) ?? 0));
  return new Map(sorted.map((id, i) => [id, i + 1]));
}

/**
 * Social leaderboard over the user's friend circle.
 *
 * Scores: `overall` = lifetime points; activity categories = 30-day totals of
 * DailyActivity. Movement = rank now vs rank with today's contribution
 * removed, i.e. how many places today's activity moved each person.
 */
export async function getLeaderboard(
  userId: string,
  category: LeaderboardCategory,
): Promise<LeaderboardRowDto[]> {
  const ids = await circleUserIds(userId);
  const users = await prisma.user.findMany({
    where: { id: { in: ids } },
    select: { id: true, name: true, avatarColorA: true, avatarColorB: true, bitmojiAvatarUrl: true, totalPoints: true },
  });

  const activityCategory: Category | null = category === 'overall' ? null : category;

  const windowDays = category === 'overall' ? 1 : WINDOW_DAYS[category];
  const rows = await prisma.dailyActivity.findMany({
    where: {
      userId: { in: ids },
      date: { gte: daysAgo(windowDays) },
      ...(activityCategory ? { category: activityCategory } : {}),
    },
    select: { userId: true, date: true, value: true, points: true },
  });

  const startOfToday = today();
  const totals = new Map<string, number>();
  const totalsExclToday = new Map<string, number>();

  if (category === 'overall') {
    for (const u of users) {
      totals.set(u.id, u.totalPoints);
      totalsExclToday.set(u.id, u.totalPoints);
    }
    // Remove today's earned points to get yesterday's standings.
    for (const r of rows) {
      if (r.date.getTime() >= startOfToday.getTime()) {
        totalsExclToday.set(r.userId, (totalsExclToday.get(r.userId) ?? 0) - r.points);
      }
    }
  } else {
    for (const r of rows) {
      totals.set(r.userId, (totals.get(r.userId) ?? 0) + r.value);
      if (r.date.getTime() < startOfToday.getTime()) {
        totalsExclToday.set(r.userId, (totalsExclToday.get(r.userId) ?? 0) + r.value);
      }
    }
  }

  const userIds = users.map((u) => u.id);
  const currentRanks = rankOf(totals, userIds);
  const previousRanks = rankOf(totalsExclToday, userIds);

  const byId = new Map(users.map((u) => [u.id, u]));

  return [...currentRanks.entries()]
    .sort((a, b) => a[1] - b[1])
    .map(([id, rank]) => {
      const u = byId.get(id)!;
      return {
        rank,
        userId: id,
        name: u.name,
        avatarColorA: u.avatarColorA,
        avatarColorB: u.avatarColorB,
      bitmojiAvatarUrl: u.bitmojiAvatarUrl,
        score: scoreLabel(category === 'overall' ? 'overall' : category, totals.get(id) ?? 0),
        movement: (previousRanks.get(id) ?? rank) - rank,
        isYou: id === userId,
      };
    });
}
