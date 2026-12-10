import { AppError } from "../../utils/AppError.js";
import { analyzeMeetingNotesWithGemini } from "../ai/ai.service.js";
import { getSettingsForUser } from "../settings/settings.service.js";
import {
  deleteMeetingById,
  findMeetingByIdForUser,
  findMeetingsByUser,
  insertAiGenerationLog,
  insertMeeting,
  replaceActionItems,
  updateActionItemById,
  updateMeetingById,
  type MeetingWithTasks,
} from "./meetings.repository.js";
import type {
  CreateMeetingDto,
  UpdateMeetingDto,
  UpdateTaskDto,
} from "./meetings.validation.js";

export interface ListMeetingsFilter {
  search?: string | undefined;
  filter?: "all" | "ai" | "pending" | undefined;
  sort?: "date" | "title" | undefined;
}

export const listMeetingsForUser = async (
  userId: number,
  options: ListMeetingsFilter = {},
): Promise<MeetingWithTasks[]> => {
  const all = await findMeetingsByUser(userId);
  const query = options.search?.trim().toLowerCase() ?? "";
  const filter = options.filter ?? "all";
  const sort = options.sort ?? "date";

  const filtered = all.filter((m) => {
    const matchesSearch =
      !query ||
      m.title.toLowerCase().includes(query) ||
      (m.aiSummary ?? "").toLowerCase().includes(query) ||
      m.rawNotes.toLowerCase().includes(query);

    const matchesFilter =
      filter === "all" ||
      (filter === "ai" && m.hasAi) ||
      (filter === "pending" && m.actionItems.some((t) => !t.isDone));

    return matchesSearch && matchesFilter;
  });

  if (sort === "title") {
    filtered.sort((a, b) => a.title.localeCompare(b.title));
  }

  return filtered;
};

export const getDashboardStatsForUser = async (userId: number) => {
  const all = await findMeetingsByUser(userId);
  const now = new Date();
  const sevenDaysAgo = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000);

  const totalMeetings = all.length;
  const aiSummaries = all.filter((m) => m.hasAi).length;
  const pendingTasks = all.reduce(
    (sum, m) => sum + m.actionItems.filter((t) => !t.isDone).length,
    0,
  );
  const thisWeek = all.filter((m) => m.createdAt >= sevenDaysAgo).length;

  return {
    totalMeetings,
    aiSummaries,
    pendingTasks,
    thisWeek,
  };
};

export const getMeetingDetailForUser = async (
  userId: number,
  meetingId: number,
): Promise<MeetingWithTasks> => {
  const meeting = await findMeetingByIdForUser(meetingId, userId);
  if (!meeting) {
    throw new AppError("Meeting not found", 404, "MEETING_NOT_FOUND");
  }
  return meeting;
};

export const createMeetingForUser = async (
  userId: number,
  dto: CreateMeetingDto,
): Promise<MeetingWithTasks> => {
  return insertMeeting({
    userId,
    title: dto.title,
    meetingDate: dto.meetingDate,
    meetingTime: dto.meetingTime ?? null,
    duration: dto.duration ?? null,
    participants: dto.participants,
    rawNotes: dto.rawNotes,
  });
};

export const updateMeetingForUser = async (
  userId: number,
  meetingId: number,
  dto: UpdateMeetingDto,
): Promise<MeetingWithTasks> => {
  const patch: Record<string, unknown> = {};
  if (dto.title !== undefined) patch.title = dto.title;
  if (dto.meetingDate !== undefined) patch.meetingDate = dto.meetingDate;
  if (dto.meetingTime !== undefined) patch.meetingTime = dto.meetingTime;
  if (dto.duration !== undefined) patch.duration = dto.duration;
  if (dto.participants !== undefined) patch.participants = dto.participants;
  if (dto.rawNotes !== undefined) patch.rawNotes = dto.rawNotes;

  const updated = await updateMeetingById(meetingId, userId, patch);
  if (!updated) {
    throw new AppError("Meeting not found", 404, "MEETING_NOT_FOUND");
  }

  const full = await findMeetingByIdForUser(meetingId, userId);
  return full!;
};

export const deleteMeetingForUser = async (
  userId: number,
  meetingId: number,
) => {
  const deleted = await deleteMeetingById(meetingId, userId);
  if (!deleted) {
    throw new AppError("Meeting not found", 404, "MEETING_NOT_FOUND");
  }
};

export const generateAiSummaryForMeeting = async (
  userId: number,
  meetingId: number,
): Promise<MeetingWithTasks> => {
  const meeting = await findMeetingByIdForUser(meetingId, userId);
  if (!meeting) {
    throw new AppError("Meeting not found", 404, "MEETING_NOT_FOUND");
  }

  const settings = await getSettingsForUser(userId);
  const startedAt = Date.now();

  try {
    const result = await analyzeMeetingNotesWithGemini(
      {
        title: meeting.title,
        meetingDate: meeting.meetingDate,
        participants: meeting.participants,
        rawNotes: meeting.rawNotes,
        summaryStyle: settings.summaryStyle,
        outputFormat: settings.outputFormat,
        language: settings.language,
      },
      settings.aiModel,
    );

    await updateMeetingById(meeting.id, userId, {
      aiSummary: result.output.summary,
      keyPoints: result.output.keyPoints,
      deadlines: result.output.deadlines,
      hasAi: true,
      status: "processed",
    });

    await replaceActionItems(meeting.id, result.output.actionItems);

    await insertAiGenerationLog({
      meetingId: meeting.id,
      userId,
      modelUsed: result.modelUsed,
      promptTokens: result.promptTokens,
      completionTokens: result.completionTokens,
      latencyMs: result.latencyMs,
      status: "success",
    });

    const refreshed = await findMeetingByIdForUser(meeting.id, userId);
    return refreshed!;
  } catch (error) {
    await insertAiGenerationLog({
      meetingId: meeting.id,
      userId,
      modelUsed: settings.aiModel,
      promptTokens: null,
      completionTokens: null,
      latencyMs: Date.now() - startedAt,
      status: "failed",
      errorMessage: error instanceof Error ? error.message : String(error),
    });
    throw error;
  }
};

export const updateMeetingTaskForUser = async (
  userId: number,
  meetingId: number,
  taskId: number,
  dto: UpdateTaskDto,
) => {
  const meeting = await findMeetingByIdForUser(meetingId, userId);
  if (!meeting) {
    throw new AppError("Meeting not found", 404, "MEETING_NOT_FOUND");
  }

  const updated = await updateActionItemById(meetingId, taskId, dto);
  if (!updated) {
    throw new AppError("Action item not found", 404, "TASK_NOT_FOUND");
  }

  return updated;
};
