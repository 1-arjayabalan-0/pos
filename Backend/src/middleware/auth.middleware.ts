import { NextFunction, Request, Response } from 'express';
import { AppError } from '../utils/AppError';
import { verifyAccessToken } from '../utils/jwt';

export function authenticate(req: Request, _res: Response, next: NextFunction): void {
  const header = req.headers.authorization;
  if (!header || !header.startsWith('Bearer ')) {
    return next(AppError.unauthorized('Missing or invalid Authorization header'));
  }

  const token = header.substring(7);
  try {
    const payload = verifyAccessToken(token);
    req.user = { userid: payload.userid, username: payload.username, usertypeid: payload.usertypeid };
    next();
  } catch {
    next(AppError.unauthorized('Invalid or expired token'));
  }
}

export const authorize =
  (...allowedRoles: number[]) =>
  (req: Request, _res: Response, next: NextFunction): void => {
    if (!req.user) {
      return next(AppError.unauthorized());
    }
    const hasRole = allowedRoles.includes(req.user.usertypeid);
    if (!hasRole) {
      return next(AppError.forbidden('Insufficient permissions'));
    }
    next();
  };
