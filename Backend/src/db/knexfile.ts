import dotenv from 'dotenv';
import path from 'path';
import type { Knex } from 'knex';
import { buildKnexConnectionConfig, parseDbEnv } from '../config/dbEnv';

dotenv.config({ path: path.resolve(__dirname, '../../.env'), quiet: true });

const dbEnv = parseDbEnv(process.env);
const migrationExtension = __filename.endsWith('.ts') ? '.ts' : '.js';

const config: Record<string, Knex.Config> = {
  development: {
    client: 'mssql',
    connection: buildKnexConnectionConfig(dbEnv) as unknown as Knex.MsSqlConnectionConfig,
    pool: {
      min: 0,
      max: 10,
    },
    migrations: {
      directory: path.join(__dirname, 'migrations'),
      tableName: 'knex_migrations',
      extension: migrationExtension.slice(1),
      loadExtensions: [migrationExtension],
    },
    seeds: {
      directory: path.join(__dirname, 'seeds'),
      loadExtensions: [migrationExtension],
    },
  },
  test: {
    client: 'mssql',
    connection: buildKnexConnectionConfig(dbEnv) as unknown as Knex.MsSqlConnectionConfig,
    pool: {
      min: 0,
      max: 10,
    },
    migrations: {
      directory: path.join(__dirname, 'migrations'),
      tableName: 'knex_migrations',
      extension: migrationExtension.slice(1),
      loadExtensions: [migrationExtension],
    },
    seeds: {
      directory: path.join(__dirname, 'seeds'),
      loadExtensions: [migrationExtension],
    },
  },
  production: {
    client: 'mssql',
    connection: buildKnexConnectionConfig(dbEnv) as unknown as Knex.MsSqlConnectionConfig,
    pool: {
      min: 0,
      max: 10,
    },
    migrations: {
      directory: path.join(__dirname, 'migrations'),
      tableName: 'knex_migrations',
      extension: migrationExtension.slice(1),
      loadExtensions: [migrationExtension],
    },
    seeds: {
      directory: path.join(__dirname, 'seeds'),
      loadExtensions: [migrationExtension],
    },
  },
};

export default config;
