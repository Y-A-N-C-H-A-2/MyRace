/**
 * Idempotent seed for the MyRace demo dataset (safe to re-run: everything is
 * upserted on stable natural keys; feed events are replaced wholesale).
 *
 * Demo login: maya@myrace.app / Password123!
 */
import { Category, JoinPolicy, Mood, PrismaClient, RaceDuration } from '@prisma/client';
import bcrypt from 'bcrypt';

const prisma = new PrismaClient();

const HOUR = 60 * 60 * 1000;
const DAY = 24 * HOUR;

function utcToday(): Date {
  const now = new Date();
  return new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()));
}

const TODAY = utcToday();
const NOW = new Date();

// ---------------------------------------------------------------------------
// Cast (exact avatar color pairs from docs/DESIGN_SPEC.md)
// ---------------------------------------------------------------------------

interface SeedUser {
  key: string;
  name: string;
  colors: [string, string];
  level: number;
  levelTitle: string;
  xp: number;
  xpToNext: number;
  streakDays: number;
  bestStreakDays: number;
  mood: Mood;
  totalPoints: number;
  /** Today's [steps, pages, gym] — drives rings, feed, movement */
  todayValues: [number, number, number];
  /** Base daily steps for history generation */
  stepsBase: number;
  /** Base daily pages */
  pagesBase: number;
  /** Roughly every Nth day is a gym day */
  gymEvery: number;
}

const USERS: SeedUser[] = [
  { key: 'maya',  name: 'Maya',  colors: ['#FFC98A', '#FF6B35'], level: 12, levelTitle: 'Trailblazer', xp: 340, xpToNext: 500, streakDays: 14, bestStreakDays: 21, mood: 'happy',  totalPoints: 2391, todayValues: [6842, 22, 1], stepsBase: 9200, pagesBase: 28, gymEvery: 3 },
  { key: 'sarah', name: 'Sarah', colors: ['#C4A5FF', '#7C3AED'], level: 13, levelTitle: 'Pacesetter',  xp: 120, xpToNext: 550, streakDays: 9,  bestStreakDays: 17, mood: 'fired',  totalPoints: 2480, todayValues: [8240, 12, 0], stepsBase: 8400, pagesBase: 20, gymEvery: 4 },
  { key: 'leo',   name: 'Leo',   colors: ['#FFE29A', '#FFB627'], level: 11, levelTitle: 'Roadrunner',  xp: 410, xpToNext: 480, streakDays: 4,  bestStreakDays: 12, mood: 'happy',  totalPoints: 2177, todayValues: [9102, 5, 0],  stepsBase: 8900, pagesBase: 8,  gymEvery: 5 },
  { key: 'dev',   name: 'Dev',   colors: ['#FFA8C5', '#F43F72'], level: 10, levelTitle: 'Bookworm',    xp: 200, xpToNext: 450, streakDays: 11, bestStreakDays: 15, mood: 'happy',  totalPoints: 2044, todayValues: [3200, 34, 0], stepsBase: 4200, pagesBase: 30, gymEvery: 6 },
  { key: 'priya', name: 'Priya', colors: ['#B9E8D8', '#2FB78E'], level: 10, levelTitle: 'Iron Will',   xp: 90,  xpToNext: 450, streakDays: 8,  bestStreakDays: 19, mood: 'fired',  totalPoints: 1932, todayValues: [4100, 8, 1],  stepsBase: 5100, pagesBase: 10, gymEvery: 2 },
  { key: 'tariq', name: 'Tariq', colors: ['#FFB49A', '#F04E23'], level: 8,  levelTitle: 'Charger',     xp: 260, xpToNext: 400, streakDays: 6,  bestStreakDays: 9,  mood: 'happy',  totalPoints: 1210, todayValues: [7420, 0, 1],  stepsBase: 6600, pagesBase: 4,  gymEvery: 3 },
  { key: 'emma',  name: 'Emma',  colors: ['#E4C9FF', '#A855F7'], level: 9,  levelTitle: 'Page Mage',   xp: 150, xpToNext: 420, streakDays: 3,  bestStreakDays: 11, mood: 'sleepy', totalPoints: 1720, todayValues: [6220, 18, 0], stepsBase: 6800, pagesBase: 24, gymEvery: 5 },
  { key: 'jonas', name: 'Jonas', colors: ['#FFD9A0', '#F59E0B'], level: 9,  levelTitle: 'Steady Eddy', xp: 310, xpToNext: 420, streakDays: 7,  bestStreakDays: 14, mood: 'happy',  totalPoints: 1544, todayValues: [4875, 15, 1], stepsBase: 5900, pagesBase: 16, gymEvery: 2 },
  { key: 'zoe',   name: 'Zoe',   colors: ['#FFC3B0', '#FB7185'], level: 8,  levelTitle: 'Comeback Kid', xp: 40, xpToNext: 400, streakDays: 21, bestStreakDays: 21, mood: 'fired',  totalPoints: 1381, todayValues: [0, 26, 0],   stepsBase: 4700, pagesBase: 22, gymEvery: 4 },
  { key: 'ana',   name: 'Ana',   colors: ['#C9E4FF', '#5B8DEF'], level: 9,  levelTitle: 'Study Buddy', xp: 180, xpToNext: 420, streakDays: 5,  bestStreakDays: 8,  mood: 'happy',  totalPoints: 980,  todayValues: [5100, 20, 0], stepsBase: 5300, pagesBase: 21, gymEvery: 5 },
  { key: 'omar',  name: 'Omar',  colors: ['#D8F0B2', '#84CC16'], level: 15, levelTitle: 'Marathoner',  xp: 60,  xpToNext: 600, streakDays: 12, bestStreakDays: 23, mood: 'fired',  totalPoints: 2650, todayValues: [8800, 10, 1], stepsBase: 8100, pagesBase: 12, gymEvery: 2 },
];

// Everyone except Ana & Omar is already friends with Maya (those two are the
// "Suggested" section: Ana shares CS 301, Omar has mutual friends).
const MAYA_FRIENDS = ['sarah', 'leo', 'dev', 'priya', 'tariq', 'emma', 'jonas', 'zoe'];
// Omar's friends overlap Maya's circle -> "3 mutual friends" suggestion meta.
const OMAR_FRIENDS = ['priya', 'jonas', 'zoe'];

// ---------------------------------------------------------------------------
// Groups & races
// ---------------------------------------------------------------------------

const GROUPS: Array<{ name: string; icon: string; tileColor: string; members: string[] }> = [
  { name: 'CS 301 Study Group', icon: '📚', tileColor: '#F1E8FF', members: ['maya', 'dev', 'emma', 'jonas', 'sarah', 'ana'] },
  { name: 'Dorm Floor 3',       icon: '🛏️', tileColor: '#FFF1E0', members: ['maya', 'leo', 'sarah', 'tariq', 'zoe', 'priya', 'emma', 'jonas'] },
  { name: 'Acme Marketing',     icon: '💼', tileColor: '#EAF7EF', members: ['maya', 'priya', 'jonas', 'zoe', 'omar'] },
];

interface SeedRace {
  name: string;
  category: Category;
  duration: RaceDuration;
  joinPolicy: JoinPolicy;
  icon: string;
  group?: string;
  startAt: Date;
  endsAt: Date;
  /** [userKey, score, previousRank] */
  participants: Array<[string, number, number | null]>;
}

const RACES: SeedRace[] = [
  {
    // Live leaderboard sample screen: Leo just passed Maya.
    name: 'Dorm Dash',
    category: 'steps',
    duration: 'one_week',
    joinPolicy: 'friends',
    icon: '🏃',
    group: 'Dorm Floor 3',
    startAt: new Date(NOW.getTime() - 16 * DAY), // week 3
    endsAt: new Date(NOW.getTime() + 2 * DAY + 14 * HOUR),
    participants: [
      ['leo', 58412, 2],
      ['maya', 57880, 1],
      ['sarah', 54102, 3],
      ['tariq', 49377, 6],
      ['emma', 47910, 4],
      ['jonas', 41205, 5],
      ['priya', 38640, 7],
      ['zoe', 33118, 8],
    ],
  },
  {
    name: 'Bookworm Battle',
    category: 'pages',
    duration: 'two_weeks',
    joinPolicy: 'friends',
    icon: '📚',
    group: 'CS 301 Study Group',
    startAt: new Date(NOW.getTime() - 9 * DAY),
    endsAt: new Date(NOW.getTime() + 5 * DAY),
    participants: [
      ['dev', 412, 1],
      ['emma', 380, 3],
      ['sarah', 350, 2],
      ['maya', 320, 5],
      ['jonas', 255, 4],
      ['ana', 210, 6],
    ],
  },
  {
    name: 'Office Olympics',
    category: 'mixed',
    duration: 'one_week',
    joinPolicy: 'friends',
    icon: '🏋️',
    group: 'Acme Marketing',
    startAt: new Date(NOW.getTime() - 6 * DAY),
    endsAt: new Date(NOW.getTime() + 1 * DAY + 3 * HOUR),
    participants: [
      ['priya', 980, 1],
      ['omar', 940, 3],
      ['jonas', 890, 2],
      ['maya', 720, 4],
      ['zoe', 610, 5],
    ],
  },
  {
    name: 'Finals Week Step-Off',
    category: 'steps',
    duration: 'one_week',
    joinPolicy: 'class',
    icon: '👟',
    group: 'CS 301 Study Group',
    startAt: new Date(NOW.getTime() - 1 * DAY),
    endsAt: new Date(NOW.getTime() + 6 * DAY),
    participants: [
      ['dev', 11204, null],
      ['emma', 9876, null],
      ['sarah', 9540, null],
      ['jonas', 8112, null],
      ['ana', 7450, null],
    ],
  },
  {
    name: '5AM Club',
    category: 'gym',
    duration: 'two_weeks',
    joinPolicy: 'public',
    icon: '⏰',
    startAt: new Date(NOW.getTime() - 4 * DAY),
    endsAt: new Date(NOW.getTime() + 10 * DAY),
    participants: [
      ['priya', 4, 1],
      ['omar', 4, 2],
      ['jonas', 3, 3],
      ['tariq', 2, 4],
    ],
  },
  {
    name: 'Page Turners United',
    category: 'pages',
    duration: 'one_week',
    joinPolicy: 'public',
    icon: '📖',
    startAt: new Date(NOW.getTime() - 3 * DAY),
    endsAt: new Date(NOW.getTime() + 4 * DAY),
    participants: [
      ['dev', 122, 1],
      ['emma', 96, 2],
      ['ana', 74, 3],
      ['zoe', 71, 4],
    ],
  },
  {
    name: 'Marketing Move-More',
    category: 'mixed',
    duration: 'three_days',
    joinPolicy: 'team',
    icon: '🌀',
    group: 'Acme Marketing',
    startAt: new Date(NOW.getTime() - 12 * HOUR),
    endsAt: new Date(NOW.getTime() + 3 * DAY),
    participants: [
      ['omar', 240, null],
      ['priya', 210, null],
      ['jonas', 180, null],
      ['zoe', 120, null],
    ],
  },
];

// ---------------------------------------------------------------------------
// Catalogs
// ---------------------------------------------------------------------------

const OUTFITS: Array<{ label: string; emoji: string; unlockHint?: string; unlockLevel?: number; sortOrder: number }> = [
  { label: 'Cap', emoji: '🧢', sortOrder: 1 },
  { label: 'Bow', emoji: '🎀', sortOrder: 2 },
  { label: 'Shades', emoji: '🕶️', sortOrder: 3 },
  { label: 'Scarf', emoji: '🧣', unlockHint: 'Lv 13', unlockLevel: 13, sortOrder: 4 },
  { label: 'Crown', emoji: '👑', unlockHint: '3× gold', sortOrder: 5 },
];
const MAYA_OUTFITS = ['Cap', 'Bow', 'Shades'];

const TROPHIES: Array<{ label: string; emoji: string; kind: 'gold' | 'silver' | 'bronze' | 'special'; tileColor: string; sortOrder: number }> = [
  { label: 'Step-Off W1', emoji: '🥇', kind: 'gold', tileColor: '#FFF3D6', sortOrder: 1 },
  { label: 'Page Sprint', emoji: '🥇', kind: 'gold', tileColor: '#FFF3D6', sortOrder: 2 },
  { label: 'Dorm Dash W3', emoji: '🥈', kind: 'silver', tileColor: '#F1EFF4', sortOrder: 3 },
  { label: 'Gym Gauntlet', emoji: '🥈', kind: 'silver', tileColor: '#F1EFF4', sortOrder: 4 },
  { label: 'Bookworm W2', emoji: '🥈', kind: 'silver', tileColor: '#F1EFF4', sortOrder: 5 },
  { label: 'Office Olympics', emoji: '🥉', kind: 'bronze', tileColor: '#F8E8DC', sortOrder: 6 },
  { label: 'Longest Streak', emoji: '🔥', kind: 'special', tileColor: '#FFF1E0', sortOrder: 7 },
  { label: 'Consistency', emoji: '👑', kind: 'special', tileColor: '#F1E8FF', sortOrder: 8 },
  { label: 'Win 3 in a row', emoji: '🏆', kind: 'special', tileColor: '#F4EDE2', sortOrder: 9 },
];
// summary -> 🥇 2 · 🥈 3 · 🥉 1, plus two specials; 'Win 3 in a row' stays locked.
const MAYA_TROPHIES = [
  'Step-Off W1', 'Page Sprint', 'Dorm Dash W3', 'Gym Gauntlet', 'Bookworm W2',
  'Office Olympics', 'Longest Streak', 'Consistency',
];

const CONNECTED_APPS = [
  {
    id: 'apple_health', name: 'Apple Health', icon: '❤️', tileColor: '#FDECEF',
    metaConnected: 'Steps · syncing automatically', metaDisconnected: 'Not connected',
    toggleable: false, defaultConnected: true, sortOrder: 1,
  },
  {
    id: 'google_fit', name: 'Google Fit', icon: '🩵', tileColor: '#EAF3FE',
    metaConnected: 'Steps & workouts · syncing', metaDisconnected: 'Not connected',
    toggleable: false, defaultConnected: true, sortOrder: 2,
  },
  {
    id: 'strava', name: 'Strava', icon: '🚴', tileColor: '#FFF1E0',
    metaConnected: 'Runs & rides · syncing', metaDisconnected: 'Runs, rides & gym sessions',
    toggleable: true, defaultConnected: false, sortOrder: 3,
  },
  {
    // Connection state is derived from User.bitmojiAvatarUrl (OAuth flow),
    // not from UserConnectedApp — see connectedApps.service.
    id: 'snapchat', name: 'Snapchat Bitmoji', icon: '👻', tileColor: '#FFFBD1',
    metaConnected: 'Your Bitmoji is your avatar', metaDisconnected: 'Use your Bitmoji as your avatar',
    toggleable: false, defaultConnected: false, sortOrder: 4,
  },
];

// Feed sample content ("Friends right now" on Home).
const FEED: Array<{ user: string; text: string; emoji: string; pointsLabel: string; minutesAgo: number }> = [
  { user: 'sarah', text: 'just logged 8,240 steps', emoji: '🔥', pointsLabel: '+82 pts', minutesAgo: 2 },
  { user: 'dev', text: 'finished Atomic Habits — 34 pages', emoji: '📖', pointsLabel: '+40 pts', minutesAgo: 18 },
  { user: 'priya', text: 'crushed a gym session', emoji: '💪', pointsLabel: '+50 pts', minutesAgo: 60 },
  { user: 'leo', text: 'passed you in Dorm Dash — now #1', emoji: '😱', pointsLabel: 'race update', minutesAgo: 120 },
  { user: 'zoe', text: 'hit a 21-day streak', emoji: '🎉', pointsLabel: '+100 pts bonus', minutesAgo: 180 },
];

// ---------------------------------------------------------------------------

/** Deterministic pseudo-random int in [0, mod) so re-seeding is stable. */
function det(seedA: number, seedB: number, mod: number): number {
  const x = Math.abs(Math.sin(seedA * 12.9898 + seedB * 78.233) * 43758.5453);
  return Math.floor((x - Math.floor(x)) * mod);
}

function activityPoints(category: Category, value: number): number {
  switch (category) {
    case 'steps':
      return Math.round(value / 100);
    case 'pages':
      return value * 2;
    case 'gym':
      return value * 20;
    default:
      return value;
  }
}

async function main(): Promise<void> {
  console.log('Seeding MyRace demo data...');

  const passwordHash = await bcrypt.hash('Password123!', 12);

  // --- Users ---------------------------------------------------------------
  const userIds = new Map<string, string>();
  for (const u of USERS) {
    const email = `${u.key}@myrace.app`;
    const data = {
      name: u.name,
      avatarColorA: u.colors[0],
      avatarColorB: u.colors[1],
      level: u.level,
      levelTitle: u.levelTitle,
      xp: u.xp,
      xpToNext: u.xpToNext,
      streakDays: u.streakDays,
      bestStreakDays: u.bestStreakDays,
      mood: u.mood,
      totalPoints: u.totalPoints,
    };
    const user = await prisma.user.upsert({
      where: { email },
      update: data,
      create: { email, passwordHash, ...data },
    });
    userIds.set(u.key, user.id);
  }
  const id = (key: string): string => {
    const v = userIds.get(key);
    if (!v) throw new Error(`Unknown seed user: ${key}`);
    return v;
  };

  // --- Friendships ---------------------------------------------------------
  const friendPairs: Array<[string, string]> = [
    ...MAYA_FRIENDS.map((f): [string, string] => ['maya', f]),
    ...OMAR_FRIENDS.map((f): [string, string] => ['omar', f]),
    ['sarah', 'leo'],
    ['dev', 'emma'],
    ['priya', 'jonas'],
  ];
  for (const [a, b] of friendPairs) {
    await prisma.friendship.upsert({
      where: { userId_friendId: { userId: id(a), friendId: id(b) } },
      update: {},
      create: { userId: id(a), friendId: id(b) },
    });
  }

  // --- Groups --------------------------------------------------------------
  const groupIds = new Map<string, string>();
  for (const g of GROUPS) {
    const group = await prisma.group.upsert({
      where: { name: g.name },
      update: { icon: g.icon, tileColor: g.tileColor },
      create: { name: g.name, icon: g.icon, tileColor: g.tileColor },
    });
    groupIds.set(g.name, group.id);
    for (const member of g.members) {
      await prisma.groupMember.upsert({
        where: { groupId_userId: { groupId: group.id, userId: id(member) } },
        update: {},
        create: { groupId: group.id, userId: id(member) },
      });
    }
  }

  // --- Races + participants ------------------------------------------------
  for (const r of RACES) {
    const race = await prisma.race.upsert({
      where: { name: r.name },
      update: {
        category: r.category,
        duration: r.duration,
        joinPolicy: r.joinPolicy,
        icon: r.icon,
        groupId: r.group ? groupIds.get(r.group) : null,
        startAt: r.startAt,
        endsAt: r.endsAt,
      },
      create: {
        name: r.name,
        category: r.category,
        duration: r.duration,
        joinPolicy: r.joinPolicy,
        icon: r.icon,
        groupId: r.group ? groupIds.get(r.group) : null,
        createdById: id(r.participants[0]![0]),
        startAt: r.startAt,
        endsAt: r.endsAt,
      },
    });
    for (const [key, score, previousRank] of r.participants) {
      await prisma.raceParticipant.upsert({
        where: { raceId_userId: { raceId: race.id, userId: id(key) } },
        update: { score, previousRank },
        create: { raceId: race.id, userId: id(key), score, previousRank },
      });
    }
  }

  // --- Daily activity (last 14 days incl. today) ----------------------------
  const HISTORY_DAYS = 14;
  for (let ui = 0; ui < USERS.length; ui++) {
    const u = USERS[ui]!;
    for (let back = 0; back < HISTORY_DAYS; back++) {
      const date = new Date(TODAY.getTime() - back * DAY);
      let steps: number;
      let pages: number;
      let gym: number;
      if (back === 0) {
        [steps, pages, gym] = u.todayValues;
      } else {
        steps = Math.max(0, u.stepsBase + det(ui + 1, back, 3600) - 1800);
        pages = Math.max(0, u.pagesBase + det(ui + 7, back, 16) - 8);
        gym = back % u.gymEvery === 0 ? 1 : 0;
      }
      const entries: Array<[Category, number]> = [
        ['steps', steps],
        ['pages', pages],
        ['gym', gym],
      ];
      for (const [category, value] of entries) {
        if (value === 0 && category !== 'steps') continue; // sparse rows read realistically
        await prisma.dailyActivity.upsert({
          where: { userId_date_category: { userId: id(u.key), date, category } },
          update: { value, points: activityPoints(category, value) },
          create: {
            userId: id(u.key),
            date,
            category,
            value,
            points: activityPoints(category, value),
          },
        });
      }
    }
  }

  // --- Feed events (replace wholesale; no natural key) -----------------------
  await prisma.feedEvent.deleteMany({ where: { userId: { in: [...userIds.values()] } } });
  await prisma.feedEvent.createMany({
    data: FEED.map((f) => ({
      userId: id(f.user),
      text: f.text,
      emoji: f.emoji,
      pointsLabel: f.pointsLabel,
      createdAt: new Date(NOW.getTime() - f.minutesAgo * 60 * 1000),
    })),
  });

  // --- Outfits ---------------------------------------------------------------
  const outfitIds = new Map<string, string>();
  for (const o of OUTFITS) {
    const outfit = await prisma.outfit.upsert({
      where: { label: o.label },
      update: {
        emoji: o.emoji,
        unlockHint: o.unlockHint ?? null,
        unlockLevel: o.unlockLevel ?? null,
        sortOrder: o.sortOrder,
      },
      create: {
        label: o.label,
        emoji: o.emoji,
        unlockHint: o.unlockHint ?? null,
        unlockLevel: o.unlockLevel ?? null,
        sortOrder: o.sortOrder,
      },
    });
    outfitIds.set(o.label, outfit.id);
  }
  for (const label of MAYA_OUTFITS) {
    await prisma.userOutfit.upsert({
      where: { userId_outfitId: { userId: id('maya'), outfitId: outfitIds.get(label)! } },
      update: {},
      create: { userId: id('maya'), outfitId: outfitIds.get(label)! },
    });
  }

  // --- Trophies ---------------------------------------------------------------
  const trophyIds = new Map<string, string>();
  for (const t of TROPHIES) {
    const trophy = await prisma.trophy.upsert({
      where: { label: t.label },
      update: { emoji: t.emoji, kind: t.kind, tileColor: t.tileColor, sortOrder: t.sortOrder },
      create: { label: t.label, emoji: t.emoji, kind: t.kind, tileColor: t.tileColor, sortOrder: t.sortOrder },
    });
    trophyIds.set(t.label, trophy.id);
  }
  for (const label of MAYA_TROPHIES) {
    await prisma.userTrophy.upsert({
      where: { userId_trophyId: { userId: id('maya'), trophyId: trophyIds.get(label)! } },
      update: {},
      create: { userId: id('maya'), trophyId: trophyIds.get(label)! },
    });
  }

  // --- Connected apps ----------------------------------------------------------
  for (const app of CONNECTED_APPS) {
    await prisma.connectedAppDef.upsert({
      where: { id: app.id },
      update: app,
      create: app,
    });
  }
  // Maya's explicit state mirrors the design: health apps on, Strava off.
  for (const [appId, connected] of [
    ['apple_health', true],
    ['google_fit', true],
    ['strava', false],
  ] as Array<[string, boolean]>) {
    await prisma.userConnectedApp.upsert({
      where: { userId_appId: { userId: id('maya'), appId } },
      update: { connected },
      create: { userId: id('maya'), appId, connected },
    });
  }

  console.log(
    `Seeded ${USERS.length} users, ${GROUPS.length} groups, ${RACES.length} races, ` +
      `${FEED.length} feed events, ${OUTFITS.length} outfits, ${TROPHIES.length} trophies.`,
  );
  console.log('Demo login: maya@myrace.app / Password123!');
}

main()
  .catch((err) => {
    console.error(err);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
