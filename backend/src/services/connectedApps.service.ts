import { prisma } from '../lib/prisma';
import { conflict, notFound } from '../lib/errors';

export interface ConnectedAppDto {
  id: string;
  name: string;
  icon: string;
  tileColor: string;
  meta: string;
  connected: boolean;
  toggleable: boolean;
}

export async function list(userId: string): Promise<ConnectedAppDto[]> {
  const [defs, states] = await Promise.all([
    prisma.connectedAppDef.findMany({ orderBy: { sortOrder: 'asc' } }),
    prisma.userConnectedApp.findMany({ where: { userId } }),
  ]);
  const stateByApp = new Map(states.map((s) => [s.appId, s.connected]));

  return defs.map((d) => {
    const connected = stateByApp.get(d.id) ?? d.defaultConnected;
    return {
      id: d.id,
      name: d.name,
      icon: d.icon,
      tileColor: d.tileColor,
      meta: connected ? d.metaConnected : d.metaDisconnected,
      connected,
      toggleable: d.toggleable,
    };
  });
}

export async function toggle(
  userId: string,
  appId: string,
): Promise<{ id: string; connected: boolean }> {
  const def = await prisma.connectedAppDef.findUnique({ where: { id: appId } });
  if (!def) throw notFound('APP_NOT_FOUND', 'Unknown connected app');
  if (!def.toggleable) {
    throw conflict('APP_NOT_TOGGLEABLE', `${def.name} is managed by the OS and cannot be toggled`);
  }

  const existing = await prisma.userConnectedApp.findUnique({
    where: { userId_appId: { userId, appId } },
  });
  const next = !(existing?.connected ?? def.defaultConnected);

  await prisma.userConnectedApp.upsert({
    where: { userId_appId: { userId, appId } },
    update: { connected: next },
    create: { userId, appId, connected: next },
  });

  return { id: appId, connected: next };
}
