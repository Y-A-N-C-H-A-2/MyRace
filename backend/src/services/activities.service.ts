import { Category } from '@prisma/client';
import { prisma } from '../lib/prisma';
import { notFound } from '../lib/errors';
import { CATEGORY_META, formatNumber, today } from '../lib/format';

export interface TodayRingDto {
  category: Category;
  icon: string;
  value: number;
  target: number;
  unit: string;
  label: string;
  color: string;
}

const RING_CATEGORIES: Category[] = ['steps', 'pages', 'gym'];

export async function getToday(userId: string): Promise<TodayRingDto[]> {
  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user) throw notFound('USER_NOT_FOUND', 'User not found');

  const rows = await prisma.dailyActivity.findMany({
    where: { userId, date: today(), category: { in: RING_CATEGORIES } },
  });
  const byCategory = new Map(rows.map((r) => [r.category, r.value]));

  const targets: Record<'steps' | 'pages' | 'gym', number> = {
    steps: user.stepsTarget,
    pages: user.pagesTarget,
    gym: user.gymTarget,
  };

  return RING_CATEGORIES.map((category) => {
    const meta = CATEGORY_META[category];
    const value = byCategory.get(category) ?? 0;
    const target = targets[category as 'steps' | 'pages' | 'gym'];
    const done = value >= target;
    const label =
      category === 'gym'
        ? done
          ? 'gym · done ✓'
          : `of ${target} ${target === 1 ? 'session' : 'sessions'}`
        : `of ${formatNumber(target)} ${meta.unit}`;

    return {
      category,
      icon: meta.ringIcon,
      value,
      target,
      unit: meta.unit,
      label,
      color: meta.ringColor,
    };
  });
}
