import { Category, RaceDuration, JoinPolicy, Mood } from '@prisma/client';

/** 58412 -> "58,412" */
export function formatNumber(n: number): string {
  return n.toLocaleString('en-US');
}

/** 9243 -> "9.2k", 214 -> "214" */
export function formatCompact(n: number): string {
  if (n >= 1000) {
    const k = n / 1000;
    return `${k >= 100 ? Math.round(k) : Math.round(k * 10) / 10}k`;
  }
  return String(n);
}

/** "2d 14h" / "5d" / "3h" / "ended" */
export function timeLeftLabel(endsAt: Date, now = new Date()): string {
  const ms = endsAt.getTime() - now.getTime();
  if (ms <= 0) return 'ended';
  const hours = Math.floor(ms / 3_600_000);
  const days = Math.floor(hours / 24);
  const remHours = hours % 24;
  if (days > 0 && remHours > 0) return `${days}d ${remHours}h`;
  if (days > 0) return `${days}d`;
  if (hours > 0) return `${hours}h`;
  return `${Math.max(1, Math.floor(ms / 60_000))}m`;
}

// ---------------------------------------------------------------------------
// Category presentation (contract: steps 👟/#FFF1E0, pages 📚/#F1E8FF,
// gym 🏋️/#FFF3D6, mixed 🌀/#EAF7EF)
// ---------------------------------------------------------------------------

export const CATEGORY_META: Record<
  Category,
  { icon: string; tileColor: string; label: string; ringIcon: string; ringColor: string; unit: string }
> = {
  steps: { icon: '👟', tileColor: '#FFF1E0', label: 'Steps', ringIcon: '👟', ringColor: '#FF6B35', unit: 'steps' },
  pages: { icon: '📚', tileColor: '#F1E8FF', label: 'Pages', ringIcon: '📖', ringColor: '#7C3AED', unit: 'pages' },
  gym: { icon: '🏋️', tileColor: '#FFF3D6', label: 'Gym', ringIcon: '💪', ringColor: '#2FB78E', unit: 'sessions' },
  mixed: { icon: '🌀', tileColor: '#EAF7EF', label: 'Mixed', ringIcon: '🌀', ringColor: '#2FB78E', unit: 'pts' },
};

/** Pre-formatted leaderboard/race score label, per contract formatting rules. */
export function scoreLabel(category: 'overall' | Category, value: number): string {
  switch (category) {
    case 'overall':
      return `${formatNumber(value)} pts`;
    case 'pages':
      return `${formatNumber(value)} pages`;
    case 'gym':
      return `${formatNumber(value)} ${value === 1 ? 'session' : 'sessions'}`;
    case 'mixed':
      return `${formatNumber(value)} pts`;
    case 'steps':
    default:
      return formatNumber(value);
  }
}

// ---------------------------------------------------------------------------
// Enum <-> wire conversions (Prisma enum names are not valid identifiers for
// values like "3_days", so the schema maps them; convert at the boundary)
// ---------------------------------------------------------------------------

const DURATION_TO_WIRE: Record<RaceDuration, '3_days' | '1_week' | '2_weeks'> = {
  three_days: '3_days',
  one_week: '1_week',
  two_weeks: '2_weeks',
};

const WIRE_TO_DURATION: Record<string, RaceDuration> = {
  '3_days': 'three_days',
  '1_week': 'one_week',
  '2_weeks': 'two_weeks',
};

export function durationToWire(d: RaceDuration): '3_days' | '1_week' | '2_weeks' {
  return DURATION_TO_WIRE[d];
}

export function durationFromWire(wire: string): RaceDuration | undefined {
  return WIRE_TO_DURATION[wire];
}

export const DURATION_LABEL: Record<RaceDuration, string> = {
  three_days: '3 days',
  one_week: '1 week',
  two_weeks: '2 weeks',
};

export const DURATION_DAYS: Record<RaceDuration, number> = {
  three_days: 3,
  one_week: 7,
  two_weeks: 14,
};

export const JOIN_POLICY_LABEL: Record<JoinPolicy, string> = {
  friends: 'Friends',
  class: 'Class',
  team: 'Team',
  public: 'Public',
};

// ---------------------------------------------------------------------------
// Mood presentation (badge emoji + home-screen line)
// ---------------------------------------------------------------------------

export const MOOD_META: Record<Mood, { badge: string; line: string }> = {
  happy: { badge: '⭐', line: "You're on a roll — 2 goals left today" },
  fired: { badge: '🔥', line: 'Blazing! Longest streak on your floor' },
  sleepy: { badge: '💤', line: 'Ease in — a short walk counts too' },
};

/** Start of the local calendar day, used as the DailyActivity date key. */
export function today(): Date {
  const now = new Date();
  return new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()));
}

export function daysAgo(n: number, from = today()): Date {
  return new Date(from.getTime() - n * 24 * 60 * 60 * 1000);
}
