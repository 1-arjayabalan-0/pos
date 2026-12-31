import { buildKnexConnectionConfig, parseDbEnv } from './dbEnv';

const validEnv = {
  DB_HOST: 'localhost',
  DB_PORT: '1433',
  DB_USER: 'pos_app',
  DB_PASS: 'test-password',
  DB_NAME: 'POS',
  DB_ENCRYPT: 'true',
  DB_TRUST_SERVER_CERT: 'true',
};

describe('parseDbEnv', () => {
  it('parses SQL Server connection settings', () => {
    expect(parseDbEnv(validEnv)).toEqual({
      DB_HOST: 'localhost',
      DB_PORT: 1433,
      DB_USER: 'pos_app',
      DB_PASS: 'test-password',
      DB_NAME: 'POS',
      DB_ENCRYPT: true,
      DB_TRUST_SERVER_CERT: true,
    });
  });

  it('defaults host, port, and TLS flags', () => {
    expect(parseDbEnv({ DB_USER: 'pos_app', DB_PASS: 'test-password', DB_NAME: 'POS' })).toEqual({
      DB_HOST: 'localhost',
      DB_PORT: 1433,
      DB_USER: 'pos_app',
      DB_PASS: 'test-password',
      DB_NAME: 'POS',
      DB_ENCRYPT: true,
      DB_TRUST_SERVER_CERT: true,
    });
  });

  it('parses false TLS flags as false', () => {
    const parsed = parseDbEnv({
      ...validEnv,
      DB_ENCRYPT: 'false',
      DB_TRUST_SERVER_CERT: 'false',
    });

    expect(parsed.DB_ENCRYPT).toBe(false);
    expect(parsed.DB_TRUST_SERVER_CERT).toBe(false);
  });

  it('throws when credentials or database are missing', () => {
    expect(() =>
      parseDbEnv({ DB_HOST: 'localhost', DB_PORT: '1433', DB_NAME: 'POS' }),
    ).toThrow(/DB_USER/);
  });
});

describe('buildKnexConnectionConfig', () => {
  it('builds a tedious SQL Server connection object', () => {
    expect(buildKnexConnectionConfig(parseDbEnv(validEnv))).toEqual({
      server: 'localhost',
      port: 1433,
      database: 'POS',
      user: 'pos_app',
      password: 'test-password',
      options: {
        encrypt: true,
        trustServerCertificate: true,
        enableArithAbort: true,
      },
    });
  });
});
