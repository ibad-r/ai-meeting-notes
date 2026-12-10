import type { Response } from "express";
import { z } from "zod";
import type { AuthenticatedRequest } from "../../middleware/auth.middleware.js";
import { AppError } from "../../utils/AppError.js";
import { asyncHandler } from "../../utils/asyncHandler.js";
import { requireDbUser } from "../auth/auth.service.js";
import {
  getSettingsForUser,
  updateSettingsForUser,
} from "./settings.service.js";

export const updateSettingsSchema = z.object({
  theme: z.enum(["system", "light", "dark"]).optional(),
  language: z.string().trim().min(2).max(30).optional(),
  aiModel: z.string().trim().min(2).max(50).optional(),
  summaryStyle: z.enum(["concise", "detailed", "executive"]).optional(),
  outputFormat: z.enum(["structured", "bullets"]).optional(),
  notificationsEnabled: z.boolean().optional(),
});

export const getSettings = asyncHandler<AuthenticatedRequest>(
  async (req, res: Response) => {
    if (!req.user) throw new AppError("Unauthorized", 401, "UNAUTHORIZED");
    const user = await requireDbUser(req.user);
    const settings = await getSettingsForUser(user.id);
    return res.status(200).json({ success: true, data: settings });
  },
);

export const patchSettings = asyncHandler<AuthenticatedRequest>(
  async (req, res: Response) => {
    if (!req.user) throw new AppError("Unauthorized", 401, "UNAUTHORIZED");
    const user = await requireDbUser(req.user);
    const body = req.body as z.infer<typeof updateSettingsSchema>;
    const updated = await updateSettingsForUser(user.id, body);
    return res.status(200).json({
      success: true,
      message: "Settings updated",
      data: updated,
    });
  },
);
