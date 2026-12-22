import { Server as SocketServer } from 'socket.io';
import { logger } from '../config/logger';

// ── Socket.IO emit bridge ────────────────────────────────────────────────────
// Holds a reference to the live io server so non-socket code (services) can push
// realtime events to a specific user without importing the http server.
// Each authenticated client joins the room `user:<userid>` (see sockets/index.ts).

let io: SocketServer | null = null;

export function registerIo(server: SocketServer): void {
  io = server;
}

export function userRoom(userid: number | bigint): string {
  return `user:${userid.toString()}`;
}

/** Best-effort realtime emit to one user's devices. Never throws. */
export function emitToUser(userid: number | bigint, event: string, payload: unknown): void {
  if (!io) return;
  try {
    io.to(userRoom(userid)).emit(event, payload);
  } catch (err) {
    logger.error('Socket emit failed', err);
  }
}
