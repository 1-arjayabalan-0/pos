import knex, { Knex } from 'knex';
import { env } from './env';
import { buildKnexConnectionConfig } from './dbEnv';
import { logger } from './logger';

export const db = knex({
  client: 'mssql',
  connection: buildKnexConnectionConfig(env) as unknown as Knex.MsSqlConnectionConfig,
  pool: {
    min: 0,
    max: 10,
  },
});

export async function connectDatabase(): Promise<void> {
  try {
    await db.raw('SELECT 1 AS ok');
    logger.info('Database connected');
  } catch (err) {
    logger.error('Database connection failed', err);
    process.exit(1);
  }
}

export async function disconnectDatabase(): Promise<void> {
  await db.destroy();
  logger.info('Database disconnected');
}
