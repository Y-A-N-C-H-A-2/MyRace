import { Category, JoinPolicy, Prisma, RaceDuration } from '@prisma/client';
import { prisma } from '../lib/prisma';
import { conflict, notFound } from '../lib/errors';
import {
  CATEGORY_META,
  DURATION_DAYS,
  DURATION_LABEL,
  JOIN_POLICY_LABEL,
  formatNumber,
  scoreLabel,
  timeLeftLabel,
  today,
} from '../lib/format';

type RaceWithRelations = Prisma.RaceGetPayload<{
  include: {
    group: true;
    participants: {
      include: { user: { select: { id: true; name: true; avatarColorA: true; avatarColorB: true, bitmojiAvatarUrl: true; streakDays: true } } };
    };
  };
}>;

const raceInclude = {
  group: true,
  participants: {
    include: {
      user: { select: { id: true, name: true, avatarColorA: true, avatarColorB: true, bitmojiAvatarUrl: true, streakDays: true } },
    },
  },
} satisfies Prisma.RaceInclude;

interface RankedParticipant {
  rank: number;
  movement: number;
  userId: string;
  name: string;
  avatarColorA: string;
  avatarColorB: string;
  bitmojiAvatarUrl: string | null;
  score: number;
  streakDays: number;
  previousRank: number | null;
}

/** Sorts participants by score and derives rank + signed movement. */
function rankParticipants(race: RaceWithRelations): RankedParticipant[] {
  const sorted = [...race.participants].sort(
    (a, b) => b.score - a.score || a.joinedAt.getTime() - b.joinedAt.getTime(),
  );
  return sorted.map((p, i) => {
    const rank = i + 1;
    return {
      rank,
      movement: p.previousRank == null ? 0 : p.previousRank - rank,
      userId: p.user.id,
      name: p.user.name,
      avatarColorA: p.user.avatarColorA,
      avatarColorB: p.user.avatarColorB,
      bitmojiAvatarUrl: p.user.bitmojiAvatarUrl,
      score: p.score,
      streakDays: p.user.streakDays,
      previousRank: p.previousRank,
    };
  });
}

function isUniqueViolation(err: unknown): boolean {
  return err instanceof Prisma.PrismaClientKnownRequestError && err.code === 'P2002';
}

function raceIcon(race: { icon: string | null; category: Category }): string {
  return race.icon ?? CATEGORY_META[race.category].icon;
}

function groupLabel(race: RaceWithRelations): string {
  const scope = race.group?.name ?? JOIN_POLICY_LABEL[race.joinPolicy];
  return `${CATEGORY_META[race.category].label} · ${scope}`;
}

function toMineDto(race: RaceWithRelations, userId: string) {
  const ranked = rankParticipants(race);
  const yourRank = ranked.find((r) => r.userId === userId)?.rank ?? 0;
  return {
    id: race.id,
    name: race.name,
    category: race.category,
    icon: raceIcon(race),
    tileColor: CATEGORY_META[race.category].tileColor,
    groupLabel: groupLabel(race),
    yourRank,
    playerCount: ranked.length,
    timeLeftLabel: timeLeftLabel(race.endsAt),
    endsAt: race.endsAt.toISOString(),
    previewAvatars: ranked.slice(0, 4).map((r) => ({
      userId: r.userId,
      avatarColorA: r.avatarColorA,
      avatarColorB: r.avatarColorB,
      bitmojiAvatarUrl: r.bitmojiAvatarUrl,
    })),
  };
}

export async function getMine(userId: string) {
  const races = await prisma.race.findMany({
    where: {
      endsAt: { gt: new Date() },
      participants: { some: { userId } },
    },
    include: raceInclude,
    orderBy: { endsAt: 'asc' },
  });
  return races.map((race) => toMineDto(race, userId));
}

export async function getOpen(userId: string) {
  // Open = browsable by anyone who isn't in the creator's friend circle:
  // class / team / public races that are still running.
  const races = await prisma.race.findMany({
    where: {
      endsAt: { gt: new Date() },
      joinPolicy: { in: ['class', 'team', 'public'] },
    },
    include: raceInclude,
    orderBy: { createdAt: 'desc' },
  });

  return races.map((race) => {
    const scope = race.group?.name ?? JOIN_POLICY_LABEL[race.joinPolicy];
    const count = race.participants.length;
    return {
      id: race.id,
      name: race.name,
      category: race.category,
      icon: raceIcon(race),
      tileColor: CATEGORY_META[race.category].tileColor,
      metaLabel: `${CATEGORY_META[race.category].label} · ${scope} · ${DURATION_LABEL[race.duration]} · ${count} in`,
      joined: race.participants.some((p) => p.userId === userId),
    };
  });
}

export async function create(
  userId: string,
  input: { name: string; category: Category; duration: RaceDuration; joinPolicy: JoinPolicy },
) {
  const now = new Date();
  const endsAt = new Date(now.getTime() + DURATION_DAYS[input.duration] * 24 * 60 * 60 * 1000);

  try {
    const race = await prisma.race.create({
      data: {
        name: input.name,
        category: input.category,
        duration: input.duration,
        joinPolicy: input.joinPolicy,
        createdById: userId,
        startAt: now,
        endsAt,
        participants: { create: { userId } },
      },
      include: raceInclude,
    });
    return toMineDto(race, userId);
  } catch (err) {
    if (isUniqueViolation(err)) {
      throw conflict('RACE_NAME_TAKEN', 'A race with this name already exists — pick another name');
    }
    throw err;
  }
}

export async function join(userId: string, raceId: string): Promise<{ joined: true }> {
  const race = await prisma.race.findUnique({ where: { id: raceId }, include: { group: true } });
  if (!race) throw notFound('RACE_NOT_FOUND', 'Race not found');
  if (race.endsAt <= new Date()) {
    throw conflict('RACE_ENDED', 'This race has already finished');
  }

  const existing = await prisma.raceParticipant.findUnique({
    where: { raceId_userId: { raceId, userId } },
  });
  if (!existing) {
    try {
      await prisma.$transaction([
        prisma.raceParticipant.create({ data: { raceId, userId } }),
        prisma.feedEvent.create({
          data: {
            userId,
            text: `joined ${race.name}`,
            emoji: '🏁',
            pointsLabel: 'race update',
          },
        }),
      ]);
    } catch (err) {
      // A concurrent request already created the participant row — same outcome.
      if (!isUniqueViolation(err)) throw err;
    }
  }
  return { joined: true };
}

export async function getDetail(userId: string, raceId: string) {
  const race = await prisma.race.findUnique({ where: { id: raceId }, include: raceInclude });
  if (!race) throw notFound('RACE_NOT_FOUND', 'Race not found');

  const ranked = rankParticipants(race);

  // Today's raw activity per participant (drives the subtext line).
  const todaysRows = await prisma.dailyActivity.findMany({
    where: {
      userId: { in: ranked.map((r) => r.userId) },
      date: today(),
      ...(race.category === 'mixed' ? {} : { category: race.category }),
    },
  });
  const todayByUser = new Map<string, number>();
  for (const row of todaysRows) {
    const v = race.category === 'mixed' ? row.points : row.value;
    todayByUser.set(row.userId, (todayByUser.get(row.userId) ?? 0) + v);
  }

  const unit = race.category === 'mixed' ? 'pts today' : 'today';

  const rows = ranked.map((r) => {
    const isYou = r.userId === userId;
    let subtext: string;
    if (isYou && r.rank > 1) {
      const ahead = ranked[r.rank - 2]!;
      subtext = `so close — ${formatNumber(ahead.score - r.score)} behind!`;
    } else if (isYou && r.rank === 1) {
      subtext = 'in the lead 🏆';
    } else {
      const todayValue = todayByUser.get(r.userId) ?? 0;
      if (todayValue > 0) {
        subtext = `${formatNumber(todayValue)} ${unit}`;
      } else if (r.streakDays >= 5) {
        subtext = `on a ${r.streakDays}-day streak 🔥`;
      } else {
        subtext = 'rest day 😴';
      }
    }
    return {
      rank: r.rank,
      userId: r.userId,
      name: r.name,
      avatarColorA: r.avatarColorA,
      avatarColorB: r.avatarColorB,
      bitmojiAvatarUrl: r.bitmojiAvatarUrl,
      score: scoreLabel(race.category, r.score),
      subtext,
      movement: r.movement,
      isYou,
    };
  });

  return {
    id: race.id,
    name: race.name,
    category: race.category,
    groupLabel: groupLabel(race),
    playerCount: ranked.length,
    timeLeftLabel: timeLeftLabel(race.endsAt),
    endsAt: race.endsAt.toISOString(),
    rows,
  };
}

function ordinal(n: number): string {
  const rem10 = n % 10;
  const rem100 = n % 100;
  if (rem10 === 1 && rem100 !== 11) return `${n}st`;
  if (rem10 === 2 && rem100 !== 12) return `${n}nd`;
  if (rem10 === 3 && rem100 !== 13) return `${n}rd`;
  return `${n}th`;
}

export async function getPodium(userId: string, raceId: string) {
  const race = await prisma.race.findUnique({ where: { id: raceId }, include: raceInclude });
  if (!race) throw notFound('RACE_NOT_FOUND', 'Race not found');

  const ranked = rankParticipants(race);
  const medals = ['🥇', '🥈', '🥉'] as const;

  const weekNumber = Math.max(
    1,
    Math.ceil((Date.now() - race.startAt.getTime()) / (7 * 24 * 60 * 60 * 1000)),
  );

  const podium = ranked.slice(0, 3).map((r, i) => ({
    place: i + 1,
    userId: r.userId,
    name: r.name,
    avatarColorA: r.avatarColorA,
    avatarColorB: r.avatarColorB,
      bitmojiAvatarUrl: r.bitmojiAvatarUrl,
    score: scoreLabel(race.category, r.score),
    medal: medals[i]!,
  }));

  const youSuffix = (id: string, name: string) => (id === userId ? `${name} (you)` : name);
  const catLabel =
    race.category === 'mixed' ? 'pts' : CATEGORY_META[race.category].unit;

  // --- Bonus medals, computed from real activity/rank data -----------------

  // Most Improved: biggest % increase of the last 3 days vs the 3 days before.
  const participantIds = ranked.map((r) => r.userId);
  const recentRows = await prisma.dailyActivity.findMany({
    where: {
      userId: { in: participantIds },
      date: { gte: new Date(today().getTime() - 6 * 24 * 60 * 60 * 1000) },
      ...(race.category === 'mixed' ? {} : { category: race.category }),
    },
  });
  const cutoff = new Date(today().getTime() - 3 * 24 * 60 * 60 * 1000);
  const recent = new Map<string, number>();
  const prior = new Map<string, number>();
  for (const row of recentRows) {
    const v = race.category === 'mixed' ? row.points : row.value;
    const bucket = row.date >= cutoff ? recent : prior;
    bucket.set(row.userId, (bucket.get(row.userId) ?? 0) + v);
  }
  let mostImproved: { name: string; pct: number } | null = null;
  for (const r of ranked) {
    const before = prior.get(r.userId) ?? 0;
    const after = recent.get(r.userId) ?? 0;
    if (before > 0 && after > before) {
      const pct = Math.round(((after - before) / before) * 100);
      if (!mostImproved || pct > mostImproved.pct) {
        mostImproved = { name: youSuffix(r.userId, r.name), pct };
      }
    }
  }

  // Longest Streak: highest current streak among participants.
  const longestStreak = [...ranked].sort((a, b) => b.streakDays - a.streakDays)[0];

  // Comeback: biggest climb in ranks since the previous snapshot.
  const comeback = [...ranked]
    .filter((r) => r.movement > 0)
    .sort((a, b) => b.movement - a.movement)[0];

  // Consistency: most active days out of the last 7.
  const weekRows = await prisma.dailyActivity.groupBy({
    by: ['userId'],
    where: {
      userId: { in: participantIds },
      date: { gte: new Date(today().getTime() - 6 * 24 * 60 * 60 * 1000) },
      value: { gt: 0 },
      ...(race.category === 'mixed' ? {} : { category: race.category }),
    },
    _count: { _all: true },
  });
  const activeDays = new Map(weekRows.map((w) => [w.userId, w._count._all]));
  const consistency = [...ranked].sort(
    (a, b) => (activeDays.get(b.userId) ?? 0) - (activeDays.get(a.userId) ?? 0),
  )[0];

  const bonusMedals: Array<{ emoji: string; title: string; who: string }> = [];
  if (mostImproved) {
    bonusMedals.push({
      emoji: '📈',
      title: 'Most Improved',
      who: `${mostImproved.name} · +${mostImproved.pct}% ${catLabel}`,
    });
  }
  if (longestStreak && longestStreak.streakDays > 0) {
    bonusMedals.push({
      emoji: '🔥',
      title: 'Longest Streak',
      who: `${youSuffix(longestStreak.userId, longestStreak.name)} · ${longestStreak.streakDays} days`,
    });
  }
  if (comeback) {
    const from =
      comeback.previousRank === ranked.length ? 'last' : ordinal(comeback.previousRank ?? 0);
    bonusMedals.push({
      emoji: '🎯',
      title: 'Comeback',
      who: `${youSuffix(comeback.userId, comeback.name)} · ${from} → ${ordinal(comeback.rank)}`,
    });
  }
  if (consistency && (activeDays.get(consistency.userId) ?? 0) > 0) {
    bonusMedals.push({
      emoji: '👑',
      title: 'Consistency King',
      who: `${youSuffix(consistency.userId, consistency.name)} · ${activeDays.get(consistency.userId)}/7 days`,
    });
  }

  // --- Your result line ----------------------------------------------------
  const you = ranked.find((r) => r.userId === userId);
  let yourResultLine: string;
  if (!you) {
    yourResultLine = 'Race recap — see how your friends did!';
  } else if (you.rank === 1) {
    yourResultLine = 'You took gold — +500 pts & a new trophy 🥇';
  } else if (you.rank === 2) {
    yourResultLine = 'You took silver — +250 pts & a new trophy 🥈';
  } else if (you.rank === 3) {
    yourResultLine = 'You took bronze — +100 pts & a new trophy 🥉';
  } else {
    yourResultLine = `You finished ${ordinal(you.rank)} of ${ranked.length} — keep pushing! 💪`;
  }

  return {
    periodLabel: `${race.name.toUpperCase()} · WEEK ${weekNumber}`,
    podium,
    bonusMedals,
    yourResultLine,
  };
}
