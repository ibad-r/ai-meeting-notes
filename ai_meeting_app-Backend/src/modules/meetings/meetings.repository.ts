import { and, asc, desc, eq, inArray } from "drizzle-orm";
import { db } from "../../config/db.js";
import {
  actionItems,
  aiGenerationLogs,
  meetings,
  type ActionItem,
  type Meeting,
} from "../../db/schema/index.js";

export interface MeetingWithTasks extends Meeting {
  actionItems: ActionItem[];
}

export const findMeetingsByUser = async (
  userId: number,
): Promise<MeetingWithTasks[]> => {
  const rows = await db
    .select()
    .from(meetings)
    .where(eq(meetings.userId, userId))
    .orderBy(desc(meetings.createdAt));

  if (rows.length === 0) return [];

  const meetingIds = rows.map((m) => m.id);
  const items = await db
    .select()
    .from(actionItems)
    .where(inArray(actionItems.meetingId, meetingIds))
    .orderBy(asc(actionItems.sortOrder), asc(actionItems.id));

  const tasksByMeeting = new Map<number, ActionItem[]>();
  for (const item of items) {
    const list = tasksByMeeting.get(item.meetingId) ?? [];
    list.push(item);
    tasksByMeeting.set(item.meetingId, list);
  }

  return rows.map((m) => ({
    ...m,
    actionItems: tasksByMeeting.get(m.id) ?? [],
  }));
};

export const findMeetingByIdForUser = async (
  meetingId: number,
  userId: number,
): Promise<MeetingWithTasks | null> => {
  const rows = await db
    .select()
    .from(meetings)
    .where(and(eq(meetings.id, meetingId), eq(meetings.userId, userId)))
    .limit(1);

  const meeting = rows[0];
  if (!meeting) return null;

  const items = await db
    .select()
    .from(actionItems)
    .where(eq(actionItems.meetingId, meeting.id))
    .orderBy(asc(actionItems.sortOrder), asc(actionItems.id));

  return { ...meeting, actionItems: items };
};

export const insertMeeting = async (input: {
  userId: number;
  title: string;
  meetingDate: string;
  meetingTime: string | null;
  duration: string | null;
  participants: string[];
  rawNotes: string;
}): Promise<MeetingWithTasks> => {
  const inserted = await db
    .insert(meetings)
    .values({
      userId: input.userId,
      title: input.title,
      meetingDate: input.meetingDate,
      meetingTime: input.meetingTime,
      duration: input.duration,
      participants: input.participants,
      rawNotes: input.rawNotes,
      hasAi: false,
      status: "draft",
    })
    .returning();

  return { ...inserted[0]!, actionItems: [] };
};

export const updateMeetingById = async (
  meetingId: number,
  userId: number,
  patch: Record<string, unknown>,
): Promise<Meeting | null> => {
  const updated = await db
    .update(meetings)
    .set({ ...patch, updatedAt: new Date() })
    .where(and(eq(meetings.id, meetingId), eq(meetings.userId, userId)))
    .returning();

  return updated[0] ?? null;
};

export const deleteMeetingById = async (
  meetingId: number,
  userId: number,
): Promise<boolean> => {
  const deleted = await db
    .delete(meetings)
    .where(and(eq(meetings.id, meetingId), eq(meetings.userId, userId)))
    .returning({ id: meetings.id });

  return deleted.length > 0;
};

export const replaceActionItems = async (
  meetingId: number,
  items: Array<{ text: string; owner: string }>,
): Promise<ActionItem[]> => {
  await db.delete(actionItems).where(eq(actionItems.meetingId, meetingId));

  if (items.length === 0) return [];

  return db
    .insert(actionItems)
    .values(
      items.map((item, index) => ({
        meetingId,
        text: item.text,
        owner: item.owner || "Unassigned",
        isDone: false,
        sortOrder: index,
      })),
    )
    .returning();
};

export const updateActionItemById = async (
  meetingId: number,
  taskId: number,
  patch: { isDone?: boolean | undefined; text?: string | undefined; owner?: string | undefined },
): Promise<ActionItem | null> => {
  const updateObj: Record<string, unknown> = { updatedAt: new Date() };
  if (patch.isDone !== undefined) updateObj.isDone = patch.isDone;
  if (patch.text !== undefined) updateObj.text = patch.text;
  if (patch.owner !== undefined) updateObj.owner = patch.owner;

  const updated = await db
    .update(actionItems)
    .set(updateObj)
    .where(and(eq(actionItems.id, taskId), eq(actionItems.meetingId, meetingId)))
    .returning();

  return updated[0] ?? null;
};

export const insertAiGenerationLog = async (input: {
  meetingId: number;
  userId: number;
  modelUsed: string;
  promptTokens: number | null;
  completionTokens: number | null;
  latencyMs: number;
  status: "success" | "failed";
  errorMessage?: string | null;
}) => {
  await db.insert(aiGenerationLogs).values({
    meetingId: input.meetingId,
    userId: input.userId,
    modelUsed: input.modelUsed,
    promptTokens: input.promptTokens,
    completionTokens: input.completionTokens,
    latencyMs: input.latencyMs,
    status: input.status,
    errorMessage: input.errorMessage ?? null,
  });
};
