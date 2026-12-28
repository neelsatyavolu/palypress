import { defineConfig } from "drizzle-kit";

// Generates SQL migrations for Cloudflare D1. Apply them with
// `npm run db:migrate` (wrangler d1 migrations apply).
export default defineConfig({
  out: "./d1-migrations",
  schema: "./shared/schema.ts",
  dialect: "sqlite",
});
