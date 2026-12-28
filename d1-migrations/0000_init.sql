CREATE TABLE `app_feedback` (
	`id` text PRIMARY KEY NOT NULL,
	`user_id` text NOT NULL,
	`message` text NOT NULL,
	`created_at` integer NOT NULL,
	FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE INDEX `idx_app_feedback_user` ON `app_feedback` (`user_id`);--> statement-breakpoint
CREATE INDEX `idx_app_feedback_created_at` ON `app_feedback` (`created_at`);--> statement-breakpoint
CREATE TABLE `article_upvotes` (
	`user_id` text NOT NULL,
	`article_id` integer NOT NULL,
	`publication_id` text NOT NULL,
	`created_at` integer NOT NULL,
	PRIMARY KEY(`user_id`, `article_id`, `publication_id`),
	FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE INDEX `idx_upvotes_lookup` ON `article_upvotes` (`publication_id`,`article_id`);--> statement-breakpoint
CREATE INDEX `idx_upvotes_created_at` ON `article_upvotes` (`created_at`);--> statement-breakpoint
CREATE TABLE `bell_schedules` (
	`id` text PRIMARY KEY NOT NULL,
	`name` text NOT NULL,
	`schedule_type` text NOT NULL,
	`is_default` integer DEFAULT false,
	`periods` text NOT NULL,
	`effective_date` integer,
	`created_at` integer NOT NULL
);
--> statement-breakpoint
CREATE TABLE `beta_signups` (
	`id` text PRIMARY KEY NOT NULL,
	`name` text NOT NULL,
	`email` text NOT NULL,
	`role` text NOT NULL,
	`status` text DEFAULT 'pending' NOT NULL,
	`created_at` integer NOT NULL,
	`reviewed_at` integer
);
--> statement-breakpoint
CREATE UNIQUE INDEX `beta_signups_email_unique` ON `beta_signups` (`email`);--> statement-breakpoint
CREATE INDEX `idx_beta_signups_status` ON `beta_signups` (`status`);--> statement-breakpoint
CREATE TABLE `cached_staff_directory` (
	`id` text PRIMARY KEY NOT NULL,
	`google_id` text,
	`email` text NOT NULL,
	`display_name` text,
	`title` text,
	`department` text,
	`photo_url` text,
	`phone_number` text,
	`room_number` text,
	`cached_at` integer NOT NULL
);
--> statement-breakpoint
CREATE UNIQUE INDEX `cached_staff_directory_google_id_unique` ON `cached_staff_directory` (`google_id`);--> statement-breakpoint
CREATE UNIQUE INDEX `cached_staff_directory_email_unique` ON `cached_staff_directory` (`email`);--> statement-breakpoint
CREATE TABLE `calendar_accounts` (
	`id` text PRIMARY KEY NOT NULL,
	`user_id` text NOT NULL,
	`account_email` text NOT NULL,
	`account_name` text,
	`access_token` text NOT NULL,
	`refresh_token` text,
	`is_enabled` integer DEFAULT true NOT NULL,
	`is_primary` integer DEFAULT false NOT NULL,
	`created_at` integer NOT NULL,
	`updated_at` integer NOT NULL,
	FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE INDEX `idx_calendar_account_user` ON `calendar_accounts` (`user_id`);--> statement-breakpoint
CREATE INDEX `idx_calendar_account_user_email` ON `calendar_accounts` (`user_id`,`account_email`);--> statement-breakpoint
CREATE TABLE `calendar_preferences` (
	`id` text PRIMARY KEY NOT NULL,
	`user_id` text NOT NULL,
	`account_id` text NOT NULL,
	`calendar_id` text NOT NULL,
	`calendar_name` text NOT NULL,
	`calendar_color` text,
	`is_enabled` integer DEFAULT true NOT NULL,
	`created_at` integer NOT NULL,
	`updated_at` integer NOT NULL,
	FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON UPDATE no action ON DELETE cascade,
	FOREIGN KEY (`account_id`) REFERENCES `calendar_accounts`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE INDEX `idx_calendar_pref_user` ON `calendar_preferences` (`user_id`);--> statement-breakpoint
CREATE INDEX `idx_calendar_pref_account` ON `calendar_preferences` (`account_id`);--> statement-breakpoint
CREATE UNIQUE INDEX `unique_user_calendar` ON `calendar_preferences` (`user_id`,`account_id`,`calendar_id`);--> statement-breakpoint
CREATE TABLE `campus_locations` (
	`id` text PRIMARY KEY NOT NULL,
	`name` text NOT NULL,
	`room_number` text,
	`building` text,
	`floor` integer DEFAULT 1,
	`category` text,
	`svg_path_id` text,
	`coordinates` text,
	`description` text,
	`search_keywords` text,
	`is_accessible` integer DEFAULT true,
	`created_at` integer NOT NULL
);
--> statement-breakpoint
CREATE INDEX `idx_location_room` ON `campus_locations` (`room_number`);--> statement-breakpoint
CREATE INDEX `idx_location_building` ON `campus_locations` (`building`);--> statement-breakpoint
CREATE TABLE `comment_reports` (
	`id` text PRIMARY KEY NOT NULL,
	`reporter_id` text,
	`publication_id` text NOT NULL,
	`article_id` integer NOT NULL,
	`comment_id` integer NOT NULL,
	`comment_author_id` integer DEFAULT 0 NOT NULL,
	`comment_author_name` text NOT NULL,
	`comment_author_key` text NOT NULL,
	`comment_excerpt` text NOT NULL,
	`reason` text NOT NULL,
	`status` text DEFAULT 'open' NOT NULL,
	`created_at` integer NOT NULL,
	`resolved_at` integer,
	FOREIGN KEY (`reporter_id`) REFERENCES `users`(`id`) ON UPDATE no action ON DELETE set null
);
--> statement-breakpoint
CREATE INDEX `idx_comment_reports_status` ON `comment_reports` (`status`,`created_at`);--> statement-breakpoint
CREATE TABLE `email_verification_tokens` (
	`id` text PRIMARY KEY NOT NULL,
	`user_id` text NOT NULL,
	`token` text NOT NULL,
	`expires_at` integer NOT NULL,
	`created_at` integer NOT NULL,
	FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE UNIQUE INDEX `email_verification_tokens_token_unique` ON `email_verification_tokens` (`token`);--> statement-breakpoint
CREATE INDEX `idx_verification_token` ON `email_verification_tokens` (`token`);--> statement-breakpoint
CREATE INDEX `idx_verification_user_id` ON `email_verification_tokens` (`user_id`);--> statement-breakpoint
CREATE TABLE `manual_classes` (
	`id` text PRIMARY KEY NOT NULL,
	`user_id` text NOT NULL,
	`class_name` text NOT NULL,
	`teacher_name` text,
	`room_number` text,
	`period` integer NOT NULL,
	`day_pattern` text,
	`start_time` text,
	`end_time` text,
	`color` text,
	`notes` text,
	`created_at` integer NOT NULL,
	`updated_at` integer NOT NULL,
	FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE INDEX `idx_manual_class_user_period` ON `manual_classes` (`user_id`,`period`);--> statement-breakpoint
CREATE TABLE `notification_feed_state` (
	`publication_id` text PRIMARY KEY NOT NULL,
	`latest_article_id` integer NOT NULL,
	`latest_article_published_at` integer NOT NULL,
	`updated_at` integer NOT NULL
);
--> statement-breakpoint
CREATE TABLE `notification_preferences` (
	`id` text PRIMARY KEY NOT NULL,
	`user_id` text NOT NULL,
	`publication_id` text NOT NULL,
	`enabled` integer DEFAULT true NOT NULL,
	`category_ids` text,
	`created_at` integer NOT NULL,
	`updated_at` integer NOT NULL,
	FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE INDEX `idx_notification_prefs_user_enabled` ON `notification_preferences` (`user_id`,`enabled`);--> statement-breakpoint
CREATE UNIQUE INDEX `notification_preferences_user_id_publication_id_unique` ON `notification_preferences` (`user_id`,`publication_id`);--> statement-breakpoint
CREATE TABLE `password_reset_tokens` (
	`id` text PRIMARY KEY NOT NULL,
	`user_id` text NOT NULL,
	`token` text NOT NULL,
	`expires_at` integer NOT NULL,
	`created_at` integer NOT NULL,
	FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE UNIQUE INDEX `password_reset_tokens_token_unique` ON `password_reset_tokens` (`token`);--> statement-breakpoint
CREATE INDEX `idx_password_reset_token` ON `password_reset_tokens` (`token`);--> statement-breakpoint
CREATE INDEX `idx_password_reset_user_id` ON `password_reset_tokens` (`user_id`);--> statement-breakpoint
CREATE TABLE `publication_follows` (
	`user_id` text NOT NULL,
	`publication_id` text NOT NULL,
	`created_at` integer NOT NULL,
	PRIMARY KEY(`user_id`, `publication_id`),
	FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE INDEX `idx_follows_user` ON `publication_follows` (`user_id`);--> statement-breakpoint
CREATE TABLE `push_notification_devices` (
	`id` text PRIMARY KEY NOT NULL,
	`user_id` text NOT NULL,
	`expo_push_token` text NOT NULL,
	`platform` text,
	`created_at` integer NOT NULL,
	`updated_at` integer NOT NULL,
	`last_registered_at` integer NOT NULL,
	FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE UNIQUE INDEX `push_notification_devices_expo_push_token_unique` ON `push_notification_devices` (`expo_push_token`);--> statement-breakpoint
CREATE INDEX `idx_push_devices_user` ON `push_notification_devices` (`user_id`);--> statement-breakpoint
CREATE INDEX `idx_push_devices_token` ON `push_notification_devices` (`expo_push_token`);--> statement-breakpoint
CREATE TABLE `saved_articles` (
	`user_id` text NOT NULL,
	`article_id` integer NOT NULL,
	`article_title` text NOT NULL,
	`article_excerpt` text,
	`article_author` text,
	`article_date` text,
	`article_image_url` text,
	`saved_at` integer NOT NULL,
	PRIMARY KEY(`user_id`, `article_id`),
	FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE INDEX `idx_saved_at` ON `saved_articles` (`saved_at`);--> statement-breakpoint
CREATE TABLE `todos` (
	`id` text PRIMARY KEY NOT NULL,
	`user_id` text NOT NULL,
	`title` text NOT NULL,
	`description` text,
	`due_date` integer,
	`completed` integer DEFAULT false NOT NULL,
	`completed_at` integer,
	`priority` text DEFAULT 'medium',
	`created_at` integer NOT NULL,
	`updated_at` integer NOT NULL,
	FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE INDEX `idx_todo_user` ON `todos` (`user_id`);--> statement-breakpoint
CREATE INDEX `idx_todo_due_date` ON `todos` (`due_date`);--> statement-breakpoint
CREATE INDEX `idx_todo_user_completed` ON `todos` (`user_id`,`completed`);--> statement-breakpoint
CREATE TABLE `user_blocks` (
	`id` text PRIMARY KEY NOT NULL,
	`blocker_id` text NOT NULL,
	`publication_id` text NOT NULL,
	`blocked_author_key` text NOT NULL,
	`blocked_author_name` text NOT NULL,
	`source_comment_id` integer,
	`source_article_id` integer,
	`source_excerpt` text,
	`created_at` integer NOT NULL,
	FOREIGN KEY (`blocker_id`) REFERENCES `users`(`id`) ON UPDATE no action ON DELETE cascade
);
--> statement-breakpoint
CREATE INDEX `idx_user_blocks_blocker` ON `user_blocks` (`blocker_id`);--> statement-breakpoint
CREATE UNIQUE INDEX `user_blocks_unique` ON `user_blocks` (`blocker_id`,`publication_id`,`blocked_author_key`);--> statement-breakpoint
CREATE TABLE `users` (
	`id` text PRIMARY KEY NOT NULL,
	`google_id` text,
	`apple_id` text,
	`google_access_token` text,
	`google_refresh_token` text,
	`token_expires_at` integer,
	`password_hash` text,
	`email_verified` integer DEFAULT false NOT NULL,
	`two_factor_enabled` integer DEFAULT false NOT NULL,
	`two_factor_secret` text,
	`two_factor_backup_codes` text,
	`email` text NOT NULL,
	`display_name` text,
	`photo_url` text,
	`student_id` text,
	`weekly_digest_enabled` integer DEFAULT true NOT NULL,
	`created_at` integer NOT NULL,
	`last_login_at` integer NOT NULL,
	`suspended_at` integer
);
--> statement-breakpoint
CREATE UNIQUE INDEX `users_google_id_unique` ON `users` (`google_id`);--> statement-breakpoint
CREATE UNIQUE INDEX `users_apple_id_unique` ON `users` (`apple_id`);--> statement-breakpoint
CREATE UNIQUE INDEX `users_email_unique` ON `users` (`email`);--> statement-breakpoint
CREATE TABLE `weekly_digest_state` (
	`id` text PRIMARY KEY DEFAULT 'singleton' NOT NULL,
	`last_sent_at` integer
);
