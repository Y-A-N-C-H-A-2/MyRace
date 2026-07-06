import { env } from './lib/env';
import { createApp } from './app';
import { prisma } from './lib/prisma';

const app = createApp();

const server = app.listen(env.port, () => {
  console.log(`MyRace API listening on http://localhost:${env.port} (env: ${env.nodeEnv})`);
});

async function shutdown(signal: string): Promise<void> {
  console.log(`${signal} received — shutting down`);
  server.close();
  await prisma.$disconnect();
  process.exit(0);
}

process.on('SIGINT', () => void shutdown('SIGINT'));
process.on('SIGTERM', () => void shutdown('SIGTERM'));
