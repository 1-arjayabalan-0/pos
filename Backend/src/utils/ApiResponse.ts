import { Response } from 'express';
import { StatusCodes } from 'http-status-codes';

export interface ApiResponseBody<T> {
  success: boolean;
  message: string;
  data?: T;
  errors?: unknown;
}

export class ApiResponse {
  static ok<T>(res: Response, data: T, message = 'OK'): Response<ApiResponseBody<T>> {
    return res.status(StatusCodes.OK).json({ success: true, message, data });
  }

  static created<T>(res: Response, data: T, message = 'Created'): Response<ApiResponseBody<T>> {
    return res.status(StatusCodes.CREATED).json({ success: true, message, data });
  }

  static noContent(res: Response): Response {
    return res.status(StatusCodes.NO_CONTENT).send();
  }

  static error(
    res: Response,
    statusCode: number,
    message: string,
    errors?: unknown,
  ): Response<ApiResponseBody<null>> {
    return res.status(statusCode).json({ success: false, message, errors });
  }
}
