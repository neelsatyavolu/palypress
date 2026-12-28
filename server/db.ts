import { drizzle, type DrizzleD1Database } from "drizzle-orm/d1";
import * as schema from "@shared/schema";

type Database = DrizzleD1Database<typeof schema>;
type D1Binding = Parameters<typeof drizzle>[0];

// The D1 binding only exists inside the Worker's handlers, so the Worker
// passes it in (see server/worker.ts) and every query goes through `db`.
let binding: D1Binding | null = null;
let instance: Database | null = null;

export function setDatabase(nextBinding: D1Binding): void {
  if (nextBinding === binding) return;
  binding = nextBinding;
  instance = drizzle(nextBinding, { schema });
}

function getDatabase(): Database {
  if (!instance) {
    throw new Error("D1 binding DB is not configured");
  }
  return instance;
}

export const db = new Proxy({} as Database, {
  get(_target, property) {
    const database = getDatabase();
    const value = Reflect.get(database, property);
    return typeof value === "function" ? value.bind(database) : value;
  },
});
