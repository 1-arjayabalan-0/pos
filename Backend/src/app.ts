import express, { Application, Request, Response } from 'express';
import path from 'path';
import cors from 'cors';
import helmet from 'helmet';
import compression from 'compression';
import morgan from 'morgan';
import { env } from './config/env';
import { httpLogStream } from './config/logger';
import v1Router from './routes/v1';
import { errorHandler, notFoundHandler } from './middleware/error.middleware';

export function buildApp(): Application {
  const app = express();

  app.disable('x-powered-by');
  app.set('json replacer', (_: string, value: unknown) =>
  typeof value === 'bigint' ? Number(value) : value,
);
  app.use(helmet());
  app.use(cors({ origin: env.CORS_ORIGIN, credentials: true }));
  app.use(compression());
  // Wrap json parser so an empty body with Content-Type: application/json
  // (common in Postman GET requests) doesn't throw a 500
  app.use((req, res, next) => {
    express.json({ limit: '1mb' })(req, res, (err: any) => {
      if (err?.type === 'entity.parse.failed') return next();
      next(err);
    });
  });
  app.use(express.urlencoded({ extended: true }));
  app.use(morgan('combined', { stream: httpLogStream }));

  app.get('/', (_req: Request, res: Response) => {
    res.json({ success: true, message: 'RestoreIndiaService API running', version: 'v1' });
  });

  app.use('/api/v1', v1Router);

  // Serve uploaded images/documents as static files
  // Access via: http://localhost:PORT/uploads/listings/filename.jpg
  // Override helmet's same-origin CORP so browsers on other ports can load images
  app.use('/uploads', (_req, res, next) => {
    res.setHeader('Cross-Origin-Resource-Policy', 'cross-origin');
    next();
  }, express.static(path.join(process.cwd(), 'uploads')));

  app.use(notFoundHandler);
  app.use(errorHandler);

  return app;
}
