import { Router } from "express";
import { authenticateFirebaseToken } from "../../middleware/auth.middleware.js";
import { aiRateLimiter } from "../../middleware/rateLimiter.middleware.js";
import { validate } from "../../middleware/validate.middleware.js";
import {
  createMeeting,
  deleteMeeting,
  generateAiSummary,
  getMeeting,
  getStats,
  listMeetings,
  updateMeeting,
  updateTask,
} from "./meetings.controller.js";
import {
  createMeetingSchema,
  updateMeetingSchema,
  updateTaskSchema,
} from "./meetings.validation.js";

const router = Router();

router.use(authenticateFirebaseToken);

router.get("/stats", getStats);
router.get("/", listMeetings);
router.post("/", validate(createMeetingSchema), createMeeting);
router.get("/:id", getMeeting);
router.patch("/:id", validate(updateMeetingSchema), updateMeeting);
router.delete("/:id", deleteMeeting);
router.post("/:id/generate-ai", aiRateLimiter, generateAiSummary);
router.patch("/:id/tasks/:taskId", validate(updateTaskSchema), updateTask);

export default router;
