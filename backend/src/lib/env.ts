import dotenv from 'dotenv';

dotenv.config();

function required(name: string): string {
  const value = process.env[name];
  if (!value) {
    throw new Error(`Missing required environment variable: ${name}`);
  }
  return value;
}

export const env = {
  databaseUrl: required('DATABASE_URL'),
  jwtAccessSecret: required('JWT_ACCESS_SECRET'),
  jwtRefreshSecret: required('JWT_REFRESH_SECRET'),
  port: Number(process.env.PORT ?? 4000),
  nodeEnv: process.env.NODE_ENV ?? 'development',

  // Snap Kit (Login Kit / Bitmoji). Optional: when unset, the Snapchat
  // integration endpoints respond 503 SNAPCHAT_NOT_CONFIGURED and clients
  // fall back to blob avatars.
  snapClientId: process.env.SNAP_CLIENT_ID ?? '',
  snapClientSecret: process.env.SNAP_CLIENT_SECRET ?? '',
  snapRedirectUri: process.env.SNAP_REDIRECT_URI ?? 'myrace://snapchat-callback',
};
