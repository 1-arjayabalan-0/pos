import dotenv from 'dotenv';
import { z } from 'zod';
import { parseDbEnv } from './dbEnv';

dotenv.config({ quiet: true });

const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().positive().default(3000),

  CORS_ORIGIN: z.string().default('*'),

  JWT_SECRET: z.string().min(16, 'JWT_SECRET must be at least 16 chars'),
  JWT_EXPIRES_IN: z.string().default('1d'),
  JWT_REFRESH_SECRET: z.string().min(16, 'JWT_REFRESH_SECRET must be at least 16 chars'),
  JWT_REFRESH_EXPIRES_IN: z.string().default('7d'),

  LOG_LEVEL: z.enum(['error', 'warn', 'info', 'http', 'debug']).default('info'),

  APP_BASE_URL: z.string().min(1, 'APP_BASE_URL is required'),

  // Firebase Cloud Messaging (push notifications). Optional; leave blank until
  // a Firebase project is configured.
  FIREBASE_PROJECT_ID:   z.string().optional(),
  FIREBASE_CLIENT_EMAIL: z.string().optional(),
  // Private key from the service account JSON. Keep the literal "\n" sequences;
  // they are converted to real newlines at runtime.
  FIREBASE_PRIVATE_KEY:  z.string().optional(),
});

const parsed = envSchema.safeParse(process.env);

if (!parsed.success) {
  // eslint-disable-next-line no-console
  console.error('Invalid environment variables:', parsed.error.flatten().fieldErrors);
  process.exit(1);
}

let dbEnv;
try {
  dbEnv = parseDbEnv(process.env);
} catch (err) {
  // eslint-disable-next-line no-console
  console.error(err instanceof Error ? err.message : err);
  process.exit(1);
}

export const env = {
  ...parsed.data,
  ...dbEnv,
};
export type Env = typeof env;
