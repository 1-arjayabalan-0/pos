import { StatusCodes } from 'http-status-codes';

export class AppError extends Error {
  public readonly statusCode: number;
  public readonly isOperational: boolean;
  public readonly errors?: unknown;

  constructor(message: string, statusCode: number = StatusCodes.INTERNAL_SERVER_ERROR, errors?: unknown) {
    super(message);
    this.statusCode = statusCode;
    this.isOperational = true;
    this.errors = errors;
    Object.setPrototypeOf(this, AppError.prototype);
    Error.captureStackTrace?.(this, this.constructor);
  }

  static badRequest(message = 'Bad Request', errors?: unknown): AppError {
    return new AppError(message, StatusCodes.BAD_REQUEST, errors);
  }

  static unauthorized(message = 'Unauthorized'): AppError {
    return new AppError(message, StatusCodes.UNAUTHORIZED);
  }

  static forbidden(message = 'Forbidden'): AppError {
    return new AppError(message, StatusCodes.FORBIDDEN);
  }

  static notFound(message = 'Not Found'): AppError {
    return new AppError(message, StatusCodes.NOT_FOUND);
  }

  static conflict(message = 'Conflict'): AppError {
    return new AppError(message, StatusCodes.CONFLICT);
  }
}
