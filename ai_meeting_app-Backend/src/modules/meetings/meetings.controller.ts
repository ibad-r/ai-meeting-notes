import type { Response } from "express";
import type { AuthenticatedRequest } from "../../middleware/auth.middleware.js";
import { AppError } from "../../utils/AppError.js";
import { asyncHandler } from "../../utils/asyncHandler.js";
import { requireDbUser } from "../auth/auth.service.js";
import {
  createMeetingForUser,
  deleteMeetingForUser,
  generateAiSummaryForMeeting,
  getDashboardStatsForUser,
  getMeetingDetailForUser,
  listMeetingsForUser,
  updateMeetingForUser,
  updateMeetingTaskForUser,
} from "./meetings.service.js";
import type {
  CreateMeetingDto,
  UpdateMeetingDto,
  UpdateTaskDto,
} from "./meetings.validation.js";

const parseId = (raw: string | undefined, label: string): number => {
  const n = Number(raw);
  if (!raw || !Number.isInteger(n) || n <= 0) {
    throw new AppError(`Invalid ${label}`, 400, "INVALID_ID");
  }
  return n;
};

export const listMeetings = asyncHandler<AuthenticatedRequest>(
  async (req, res: Response) => {
    if (!req.user) throw new AppError("Unauthorized", 401, "UNAUTHORIZED");
    const dbUser = await requireDbUser(req.user);

    const search =
      typeof req.query.search === "string" ? req.query.search : undefined;
    const rawFilter =
      typeof req.query.filter === "string" ? req.query.filter : "all";
    const filter =
      rawFilter === "ai" || rawFilter === "pending" ? rawFilter : "all";
    const rawSort =
      typeof req.query.sort === "string" ? req.query.sort : "date";
    const sort = rawSort === "title" ? "title" : "date";

    const data = await listMeetingsForUser(dbUser.id, { search, filter, sort });
    return res.status(200).json({ success: true, data });
  },
);

export const getStats = asyncHandler<AuthenticatedRequest>(
  async (req, res: Response) => {
    if (!req.user) throw new AppError("Unauthorized", 401, "UNAUTHORIZED");
    const dbUser = await requireDbUser(req.user);
    const data = await getDashboardStatsForUser(dbUser.id);
    return res.status(200).json({ success: true, data });
  },
);

export const getMeeting = asyncHandler<AuthenticatedRequest>(
  async (req, res: Response) => {
    if (!req.user) throw new AppError("Unauthorized", 401, "UNAUTHORIZED");
    const dbUser = await requireDbUser(req.user);
    const meetingId = parseId(req.params.id as string | undefined, "meeting ID");
    const data = await getMeetingDetailForUser(dbUser.id, meetingId);
    return res.status(200).json({ success: true, data });
  },
);

export const createMeeting = asyncHandler<AuthenticatedRequest>(
  async (req, res: Response) => {
    if (!req.user) throw new AppError("Unauthorized", 401, "UNAUTHORIZED");
    const dbUser = await requireDbUser(req.user);
    const dto = req.body as CreateMeetingDto;
    const data = await createMeetingForUser(dbUser.id, dto);
    return res.status(201).json({
      success: true,
      message: "Meeting created",
      data,
    });
  },
);

export const updateMeeting = asyncHandler<AuthenticatedRequest>(
  async (req, res: Response) => {
    if (!req.user) throw new AppError("Unauthorized", 401, "UNAUTHORIZED");
    const dbUser = await requireDbUser(req.user);
    const meetingId = parseId(req.params.id as string | undefined, "meeting ID");
    const dto = req.body as UpdateMeetingDto;
    const data = await updateMeetingForUser(dbUser.id, meetingId, dto);
    return res.status(200).json({
      success: true,
      message: "Meeting updated",
      data,
    });
  },
);

export const deleteMeeting = asyncHandler<AuthenticatedRequest>(
  async (req, res: Response) => {
    if (!req.user) throw new AppError("Unauthorized", 401, "UNAUTHORIZED");
    const dbUser = await requireDbUser(req.user);
    const meetingId = parseId(req.params.id as string | undefined, "meeting ID");
    await deleteMeetingForUser(dbUser.id, meetingId);
    return res.status(200).json({
      success: true,
      message: "Meeting deleted",
    });
  },
);

export const generateAiSummary = asyncHandler<AuthenticatedRequest>(
  async (req, res: Response) => {
    if (!req.user) throw new AppError("Unauthorized", 401, "UNAUTHORIZED");
    const dbUser = await requireDbUser(req.user);
    const meetingId = parseId(req.params.id as string | undefined, "meeting ID");
    const data = await generateAiSummaryForMeeting(dbUser.id, meetingId);
    return res.status(200).json({
      success: true,
      message: "AI summary generated",
      data,
    });
  },
);

export const updateTask = asyncHandler<AuthenticatedRequest>(
  async (req, res: Response) => {
    if (!req.user) throw new AppError("Unauthorized", 401, "UNAUTHORIZED");
    const dbUser = await requireDbUser(req.user);
    const meetingId = parseId(req.params.id as string | undefined, "meeting ID");
    const taskId = parseId(req.params.taskId as string | undefined, "task ID");
    const dto = req.body as UpdateTaskDto;
    const data = await updateMeetingTaskForUser(
      dbUser.id,
      meetingId,
      taskId,
      dto,
    );
    return res.status(200).json({
      success: true,
      message: "Action item updated",
      data,
    });
  },
);
