import session from "express-session";
import { sql } from "drizzle-orm";
import { db } from "./db";

// Sessions live in the user_sessions table (created by the D1 migrations).
// `expire` is stored as milliseconds since the epoch.
const ONE_DAY_MS = 24 * 60 * 60 * 1000;

type Callback<T = unknown> = (err?: unknown, value?: T) => void;

function expiresAt(sess: session.SessionData): number {
  const expires = sess.cookie?.expires;
  if (expires) return new Date(expires).getTime();
  const maxAge = sess.cookie?.maxAge;
  return Date.now() + (typeof maxAge === "number" ? maxAge : ONE_DAY_MS);
}

function run<T>(work: () => Promise<T>, callback?: Callback<T>): void {
  work().then(
    (value) => callback?.(null, value),
    (error) => callback?.(error),
  );
}

export class D1SessionStore extends session.Store {
  get(sid: string, callback: Callback<session.SessionData | null>): void {
    run(async () => {
      const row = await db.get<{ sess: string }>(
        sql`SELECT sess FROM user_sessions WHERE sid = ${sid} AND expire >= ${Date.now()}`,
      );
      return row ? (JSON.parse(row.sess) as session.SessionData) : null;
    }, callback);
  }

  set(sid: string, sess: session.SessionData, callback?: Callback): void {
    run(async () => {
      await db.run(
        sql`INSERT INTO user_sessions (sid, sess, expire)
            VALUES (${sid}, ${JSON.stringify(sess)}, ${expiresAt(sess)})
            ON CONFLICT (sid) DO UPDATE
            SET sess = excluded.sess, expire = excluded.expire`,
      );
    }, callback);
  }

  destroy(sid: string, callback?: Callback): void {
    run(async () => {
      await db.run(sql`DELETE FROM user_sessions WHERE sid = ${sid}`);
    }, callback);
  }

  touch(sid: string, sess: session.SessionData, callback?: Callback): void {
    run(async () => {
      await db.run(
        sql`UPDATE user_sessions SET expire = ${expiresAt(sess)} WHERE sid = ${sid}`,
      );
    }, callback);
  }
}

export async function pruneExpiredSessions(): Promise<void> {
  await db.run(sql`DELETE FROM user_sessions WHERE expire < ${Date.now()}`);
}
