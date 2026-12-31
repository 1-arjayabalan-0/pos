import { z } from 'zod';

function booleanFlag(defaultValue: boolean) {
  return z.preprocess((value) => {
    if (value === undefined || value === null || value === '') return defaultValue;
    if (typeof value === 'boolean') return value;
    if (typeof value === 'string') {
      const normalized = value.trim().toLowerCase();
      if (['true', '1', 'yes', 'on'].includes(normalized)) return true;
      if (['false', '0', 'no', 'off'].includes(normalized)) return false;
    }
    return value;
  }, z.boolean());
}

const dbEnvSchema = z.object({
  DB_HOST: z.string().min(1, 'DB_HOST is required').default('localhost'),
  DB_PORT: z.coerce.number().int().positive('DB_PORT must be a positive integer').default(1433),
  DB_USER: z.string().min(1, 'DB_USER is required'),
  DB_PASS: z.string().min(1, 'DB_PASS is required'),
  DB_NAME: z.string().min(1, 'DB_NAME is required'),
  DB_ENCRYPT: booleanFlag(true),
  DB_TRUST_SERVER_CERT: booleanFlag(true),
});

export type DbEnv = z.infer<typeof dbEnvSchema>;

export interface MsSqlConnectionConfig {
  server: string;
  port: number;
  database: string;
  user: string;
  password: string;
  options: {
    encrypt: boolean;
    trustServerCertificate: boolean;
    enableArithAbort: boolean;
  };
}

export function parseDbEnv(source: NodeJS.ProcessEnv = process.env): DbEnv {
  const parsed = dbEnvSchema.safeParse(source);
  if (!parsed.success) {
    const details = Object.entries(parsed.error.flatten().fieldErrors)
      .map(([field, errors]) => `${field}: ${(errors ?? []).join(', ')}`)
      .join('; ');
    throw new Error(`Invalid database environment variables: ${details}`);
  }
  return parsed.data;
}

export function buildKnexConnectionConfig(dbEnv: DbEnv): MsSqlConnectionConfig {
  return {
    server: dbEnv.DB_HOST,
    port: dbEnv.DB_PORT,
    database: dbEnv.DB_NAME,
    user: dbEnv.DB_USER,
    password: dbEnv.DB_PASS,
    options: {
      encrypt: dbEnv.DB_ENCRYPT,
      trustServerCertificate: dbEnv.DB_TRUST_SERVER_CERT,
      enableArithAbort: true,
    },
  };
}
