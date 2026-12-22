import dotenv from 'dotenv';
import { z } from 'zod';

dotenv.config();

const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().positive().default(3000),

  CORS_ORIGIN: z.string().default('*'),

  DATABASE_URL: z.string().min(1, 'DATABASE_URL is required'),

  JWT_SECRET: z.string().min(16, 'JWT_SECRET must be at least 16 chars'),
  JWT_EXPIRES_IN: z.string().default('1d'),
  JWT_REFRESH_SECRET: z.string().min(16, 'JWT_REFRESH_SECRET must be at least 16 chars'),
  JWT_REFRESH_EXPIRES_IN: z.string().default('7d'),

  LOG_LEVEL: z.enum(['error', 'warn', 'info', 'http', 'debug']).default('info'),

  APP_BASE_URL: z.string().min(1, 'APP_BASE_URL is required'),

  // Frontend login page that driver email-verification redirects to
  LOGIN_URL: z.string().min(1).default('https://admin-staging.restoreindia.net/login'),

  MAIL_HOST:     z.string().min(1, 'MAIL_HOST is required'),
  MAIL_PORT:     z.coerce.number().int().positive().default(587),
  MAIL_SECURE:   z.coerce.boolean().default(false),
  MAIL_USER:     z.string().min(1, 'MAIL_USER is required'),
  MAIL_PASSWORD: z.string().min(1, 'MAIL_PASSWORD is required'),
  MAIL_FROM:     z.string().min(1, 'MAIL_FROM is required'),

  // Firebase Cloud Messaging (push notifications). All optional — when absent,
  // push delivery is skipped and notifications are still written to the DB and
  // pushed over Socket.IO. Fill these in once you create a Firebase project.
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

export const env = parsed.data;
export type Env = typeof env;
