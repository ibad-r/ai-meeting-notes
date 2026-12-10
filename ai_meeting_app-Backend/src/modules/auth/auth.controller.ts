import type { Response } from "express";
import type { AuthenticatedRequest } from "../../middleware/auth.middleware.js";
import { AppError } from "../../utils/AppError.js";
import { asyncHandler } from "../../utils/asyncHandler.js";
import { findOrCreateUser } from "./auth.service.js";

export const login = asyncHandler<AuthenticatedRequest>(async (req, res: Response) => {
  if (!req.user) {
    throw new AppError("User is not authenticated", 401, "UNAUTHORIZED");
  }

  const { user, settings } = await findOrCreateUser({
    uid: req.user.uid,
    email: req.user.email ?? "",
    name: req.user.name ?? null,
    picture: req.user.picture ?? null,
    provider: req.user.provider ?? "google",
  });

  return res.status(200).json({
    success: true,
    message: "Login successful",
    user,
    settings,
  });
});

export const register = asyncHandler<AuthenticatedRequest>(async (req, res: Response) => {
  if (!req.user) {
    throw new AppError("User is not authenticated", 401, "UNAUTHORIZED");
  }

  const { name } = req.body as { name: string };

  const { user, settings } = await findOrCreateUser({
    uid: req.user.uid,
    email: req.user.email ?? "",
    name: name.trim(),
    picture: req.user.picture ?? null,
    provider: req.user.provider ?? "password",
  });

  return res.status(201).json({
    success: true,
    message: "Registration successful",
    user,
    settings,
  });
});
