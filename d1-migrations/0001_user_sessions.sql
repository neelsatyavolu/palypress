-- Express sessions (server/sessionStore.ts). Not part of the Drizzle schema.
-- `expire` is milliseconds since the epoch.
CREATE TABLE IF NOT EXISTS `user_sessions` (
	`sid` text PRIMARY KEY NOT NULL,
	`sess` text NOT NULL,
	`expire` integer NOT NULL
);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS `IDX_user_sessions_expire` ON `user_sessions` (`expire`);
