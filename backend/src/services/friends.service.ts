import { prisma } from '../lib/prisma';
import { badRequest, notFound } from '../lib/errors';

async function friendIdsOf(userId: string): Promise<Set<string>> {
  const friendships = await prisma.friendship.findMany({
    where: { OR: [{ userId }, { friendId: userId }] },
    select: { userId: true, friendId: true },
  });
  const ids = new Set<string>();
  for (const f of friendships) {
    ids.add(f.userId === userId ? f.friendId : f.userId);
  }
  return ids;
}

export async function getGroups(userId: string) {
  const memberships = await prisma.groupMember.findMany({
    where: { userId },
    include: {
      group: {
        include: {
          members: { select: { userId: true } },
          races: {
            where: { endsAt: { gt: new Date() } },
            include: { participants: { select: { userId: true, score: true } } },
            orderBy: { createdAt: 'desc' },
          },
        },
      },
    },
    orderBy: { joinedAt: 'asc' },
  });

  const threeDaysAgo = new Date(Date.now() - 3 * 24 * 60 * 60 * 1000);

  return memberships.map(({ group }) => {
    const memberCount = group.members.length;
    const liveRaces = group.races;
    const featured = liveRaces[0];

    const memberCountLabel = featured
      ? `${memberCount} members · ${featured.name} live`
      : `${memberCount} members`;

    // Badge priority: your live rank > brand-new race > live race count.
    let badge = '';
    const raceWithYou = liveRaces.find((r) => r.participants.some((p) => p.userId === userId));
    if (raceWithYou) {
      const rank =
        [...raceWithYou.participants]
          .sort((a, b) => b.score - a.score)
          .findIndex((p) => p.userId === userId) + 1;
      badge = `you're #${rank}`;
    } else if (liveRaces.some((r) => r.createdAt >= threeDaysAgo)) {
      badge = 'new 🏁';
    } else if (liveRaces.length > 0) {
      badge = `${liveRaces.length} ${liveRaces.length === 1 ? 'race' : 'races'}`;
    }

    return {
      id: group.id,
      name: group.name,
      icon: group.icon,
      tileColor: group.tileColor,
      memberCountLabel,
      badge,
    };
  });
}

export async function getSuggested(userId: string) {
  const [friendIds, myGroups] = await Promise.all([
    friendIdsOf(userId),
    prisma.groupMember.findMany({ where: { userId }, select: { groupId: true } }),
  ]);
  const myGroupIds = myGroups.map((g) => g.groupId);

  const candidates = await prisma.user.findMany({
    where: { id: { notIn: [userId, ...friendIds] } },
    select: {
      id: true,
      name: true,
      avatarColorA: true,
      avatarColorB: true, bitmojiAvatarUrl: true,
      level: true,
      groupMemberships: {
        where: { groupId: { in: myGroupIds } },
        include: { group: { select: { name: true } } },
        take: 1,
      },
    },
    take: 25,
  });

  // Mutual-friend counts for candidates without a shared group.
  const suggestions = await Promise.all(
    candidates.map(async (c) => {
      const sharedGroup = c.groupMemberships[0]?.group.name;
      let meta: string;
      let weight: number;
      if (sharedGroup) {
        meta = `In ${sharedGroup} with you · Lv ${c.level}`;
        weight = 2;
      } else {
        const theirFriends = await friendIdsOf(c.id);
        const mutual = [...theirFriends].filter((id) => friendIds.has(id)).length;
        if (mutual > 0) {
          meta = `${mutual} mutual ${mutual === 1 ? 'friend' : 'friends'} · Lv ${c.level}`;
          weight = 1;
        } else {
          meta = `New to MyRace · Lv ${c.level}`;
          weight = 0;
        }
      }
      return {
        id: c.id,
        name: c.name,
        avatarColorA: c.avatarColorA,
        avatarColorB: c.avatarColorB,
      bitmojiAvatarUrl: c.bitmojiAvatarUrl,
        meta,
        added: false,
        weight,
      };
    }),
  );

  return suggestions
    .sort((a, b) => b.weight - a.weight)
    .slice(0, 10)
    .map(({ weight: _weight, ...rest }) => rest);
}

export async function addFriend(userId: string, targetId: string): Promise<{ added: true }> {
  if (userId === targetId) {
    throw badRequest('CANNOT_FRIEND_SELF', 'You cannot add yourself as a friend');
  }
  const target = await prisma.user.findUnique({ where: { id: targetId } });
  if (!target) throw notFound('USER_NOT_FOUND', 'User not found');

  await prisma.friendship.upsert({
    where: { userId_friendId: { userId, friendId: targetId } },
    update: {},
    create: { userId, friendId: targetId },
  });
  return { added: true };
}
