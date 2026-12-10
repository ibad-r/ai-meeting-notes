import { Router } from "express";
import { authenticateFirebaseToken } from "../../middleware/auth.middleware.js";
import { validate } from "../../middleware/validate.middleware.js";
import {
  deleteProfile,
  getProfile,
  patchProfile,
  updateProfileSchema,
} from "./profile.controller.js";

const router = Router();

router.use(authenticateFirebaseToken);
router.get("/", getProfile);
router.patch("/", validate(updateProfileSchema), patchProfile);
router.delete("/", deleteProfile);

export default router;
