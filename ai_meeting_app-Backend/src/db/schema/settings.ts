import {
  pgTable,
  serial,
  integer,
  varchar,
  boolean,
  timestamp,
} from "drizzle-orm/pg-core";
import { users } from "./user.js";

export const userSettings = pgTable("user_settings", {
  id: serial("id").primaryKey(),
  userId: integer("user_id")
    .notNull()
    .unique()
    .references(() => users.id, { onDelete: "cascade" }),
  theme: varchar("theme", { length: 20 }).default("system").notNull(),
  language: varchar("language", { length: 30 }).default("English").notNull(),
  aiModel: varchar("ai_model", { length: 50 })
    .default("gemini-3.5-flash-lite")
    .notNull(),
  summaryStyle: varchar("summary_style", { length: 30 })
    .default("concise")
    .notNull(),
  outputFormat: varchar("output_format", { length: 30 })
    .default("structured")
    .notNull(),
  notificationsEnabled: boolean("notifications_enabled")
    .default(true)
    .notNull(),
  updatedAt: timestamp("updated_at").defaultNow().notNull(),
});

export type UserSettings = typeof userSettings.$inferSelect;
export type NewUserSettings = typeof userSettings.$inferInsert;
