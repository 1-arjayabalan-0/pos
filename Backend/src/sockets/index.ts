import { Server as HttpServer } from 'http';
import { Server as SocketServer, Socket } from 'socket.io';
import { env } from '../config/env';
import { logger } from '../config/logger';
import { verifyAccessToken } from '../utils/jwt';
import { registerIo, userRoom } from './emitter';

export function initSockets(httpServer: HttpServer): SocketServer {
  const io = new SocketServer(httpServer, {
    cors: { origin: env.CORS_ORIGIN, credentials: true },
  });

  // Expose io to services so they can emit realtime notifications.
  registerIo(io);

  io.use((socket: Socket, next) => {
    const token = socket.handshake.auth?.token as string | undefined;
    if (!token) {
      return next(new Error('Authentication token required'));
    }
    try {
      const payload = verifyAccessToken(token);
      (socket.data as { user: typeof payload }).user = payload;
      next();
    } catch {
      next(new Error('Invalid or expired token'));
    }
  });

  io.on('connection', (socket) => {
    const user = (socket.data as { user?: { userid?: number; email?: string } }).user;
    logger.info(`Socket connected: ${socket.id} (user=${user?.email ?? user?.userid ?? 'unknown'})`);

    // Join a per-user room so services can target this user with emitToUser().
    if (user?.userid !== undefined) {
      socket.join(userRoom(user.userid));
    }

    socket.on('disconnect', (reason) => {
      logger.info(`Socket disconnected: ${socket.id} (${reason})`);
    });
  });

  return io;
}
