import { App, initializeApp, cert } from 'firebase-admin/app';
import { getMessaging } from 'firebase-admin/messaging';
import { env } from './env';
import { logger } from './logger';

// ── Firebase Admin (FCM push) — lazy, optional ───────────────────────────────
// Push is an OPTIONAL delivery channel. When the FIREBASE_* env vars are not
// configured (e.g. no Firebase project yet), every push call becomes a no-op so
// the rest of the notification pipeline (DB row + Socket.IO) keeps working.

let app: App | null = null;
let initTried = false;

function getApp(): App | null {
  if (initTried) return app;
  initTried = true;

  const { FIREBASE_PROJECT_ID, FIREBASE_CLIENT_EMAIL, FIREBASE_PRIVATE_KEY } = env;
  if (!FIREBASE_PROJECT_ID || !FIREBASE_CLIENT_EMAIL || !FIREBASE_PRIVATE_KEY) {
    logger.info('Firebase not configured — push notifications disabled (DB + socket delivery still active)');
    return null;
  }

  try {
    app = initializeApp({
      credential: cert({
        projectId:   FIREBASE_PROJECT_ID,
        clientEmail: FIREBASE_CLIENT_EMAIL,
        // env stores the key with literal "\n"; restore real newlines.
        privateKey:  FIREBASE_PRIVATE_KEY.replace(/\\n/g, '\n'),
      }),
    });
    logger.info('Firebase Admin initialised — push notifications enabled');
  } catch (err) {
    logger.error('Firebase Admin initialisation failed — push notifications disabled', err);
    app = null;
  }
  return app;
}

export function isPushEnabled(): boolean {
  return getApp() !== null;
}

export interface PushPayload {
  title: string;
  body:  string;
  data?: Record<string, string>;
}

/**
 * Best-effort multicast push to a set of device tokens. Never throws.
 * Returns the list of tokens that are invalid/unregistered so the caller can
 * prune them. When Firebase is not configured this resolves to an empty list.
 */
export async function sendPush(tokens: string[], payload: PushPayload): Promise<string[]> {
  const fbApp = getApp();
  if (!fbApp || tokens.length === 0) return [];

  try {
    const res = await getMessaging(fbApp).sendEachForMulticast({
      tokens,
      notification: { title: payload.title, body: payload.body },
      data:         payload.data ?? {},
    });

    const invalid: string[] = [];
    res.responses.forEach((r, i) => {
      if (!r.success) {
        const code = r.error?.code ?? '';
        if (
          code === 'messaging/invalid-registration-token' ||
          code === 'messaging/registration-token-not-registered'
        ) {
          invalid.push(tokens[i]);
        } else {
          logger.warn(`FCM push failed for a token: ${code}`);
        }
      }
    });
    return invalid;
  } catch (err) {
    logger.error('FCM multicast push failed', err);
    return [];
  }
}
