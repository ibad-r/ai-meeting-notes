import {
  pgTable,
  serial,
  integer,
  varchar,
  text,
  boolean,
  jsonb,
  timestamp,
} from "drizzle-orm/pg-core";
import { users } from "./user.js";

export const meetings = pgTable("meetings", {
  id: serial("id").primaryKey(),
  userId: integer("user_id")
    .notNull()
    .references(() => users.id, { onDelete: "cascade" }),
  title: varchar("title", { length: 255 }).notNull(),
  meetingDate: varchar("meeting_date", { length: 32 }).notNull(),
  meetingTime: varchar("meeting_time", { length: 32 }),
  duration: varchar("duration", { length: 40 }),
  participants: jsonb("participants").$type<string[]>().default([]).notNull(),
  rawNotes: text("raw_notes").notNull(),
  aiSummary: text("ai_summary"),
  keyPoints: jsonb("key_points").$type<string[]>().default([]).notNull(),
  deadlines: jsonb("deadlines").$type<string[]>().default([]).notNull(),
  hasAi: boolean("has_ai").default(false).notNull(),
  status: varchar("status", { length: 20 }).default("draft").notNull(),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at").defaultNow().notNull(),
});

export type Meeting = typeof meetings.$inferSelect;
export type NewMeeting = typeof meetings.$inferInsert;
