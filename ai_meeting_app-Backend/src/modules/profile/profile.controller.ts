import type { Response } from "express";
import { z } from "zod";
import type { AuthenticatedRequest } from "../../middleware/auth.middleware.js";
import { AppError } from "../../utils/AppError.js";
import { asyncHandler } from "../../utils/asyncHandler.js";
import { requireDbUser } from "../auth/auth.service.js";
import {
  deleteAccountForUser,
  getProfileWithStats,
  updateProfileForUser,
} from "./profile.service.js";

export const updateProfileSchema = z.object({
  name: z.string().trim().min(1, "Name cannot be empty").max(120).optional(),
  photoUrl: z.string().url().nullable().optional(),
});

export const getProfile = asyncHandler<AuthenticatedRequest>(
  async (req, res: Response) => {
    if (!req.user) throw new AppError("Unauthorized", 401, "UNAUTHORIZED");
    const dbUser = await requireDbUser(req.user);
    const data = await getProfileWithStats(dbUser.id);
    return res.status(200).json({ success: true, data });
  },
);

export const patchProfile = asyncHandler<AuthenticatedRequest>(
  async (req, res: Response) => {
    if (!req.user) throw new AppError("Unauthorized", 401, "UNAUTHORIZED");
    const dbUser = await requireDbUser(req.user);
    const body = req.body as z.infer<typeof updateProfileSchema>;
    const updated = await updateProfileForUser(dbUser.id, body);
    return res.status(200).json({
      success: true,
      message: "Profile updated",
      data: updated,
    });
  },
);

export const deleteProfile = asyncHandler<AuthenticatedRequest>(
  async (req, res: Response) => {
    if (!req.user) throw new AppError("Unauthorized", 401, "UNAUTHORIZED");
    const dbUser = await requireDbUser(req.user);
    await deleteAccountForUser(dbUser.id, req.user.uid);
    return res.status(200).json({
      success: true,
      message: "Account deleted successfully",
    });
  },
);
