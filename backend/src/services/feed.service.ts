import { prisma } from '../lib/prisma';

export interface FeedItemDto {
  id: string;
  userId: string;
  name: string;
  avatarColorA: string;
  avatarColorB: string;
  bitmojiAvatarUrl: string | null;
  text: string;
  emoji: string;
  pointsLabel: string;
  createdAt: string;
}

/** Returns the friend-activity feed: latest events from the user's friends. */
export async function getFeed(userId: string, limit: number): Promise<FeedItemDto[]> {
  // Friendship rows are stored one-directional; treat them as mutual.
  const friendships = await prisma.friendship.findMany({
    where: { OR: [{ userId }, { friendId: userId }] },
    select: { userId: true, friendId: true },
  });
  const friendIds = new Set<string>();
  for (const f of friendships) {
    friendIds.add(f.userId === userId ? f.friendId : f.userId);
  }
  if (friendIds.size === 0) return [];

  const events = await prisma.feedEvent.findMany({
    where: { userId: { in: [...friendIds] } },
    include: { user: { select: { name: true, avatarColorA: true, avatarColorB: true, bitmojiAvatarUrl: true } } },
    orderBy: { createdAt: 'desc' },
    take: limit,
  });

  return events.map((e) => ({
    id: e.id,
    userId: e.userId,
    name: e.user.name,
    avatarColorA: e.user.avatarColorA,
    avatarColorB: e.user.avatarColorB,
      bitmojiAvatarUrl: e.user.bitmojiAvatarUrl,
    text: e.text,
    emoji: e.emoji,
    pointsLabel: e.pointsLabel,
    createdAt: e.createdAt.toISOString(),
  }));
}
