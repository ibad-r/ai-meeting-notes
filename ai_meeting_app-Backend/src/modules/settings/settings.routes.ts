import { Router } from "express";
import { authenticateFirebaseToken } from "../../middleware/auth.middleware.js";
import { validate } from "../../middleware/validate.middleware.js";
import {
  getSettings,
  patchSettings,
  updateSettingsSchema,
} from "./settings.controller.js";

const router = Router();

router.use(authenticateFirebaseToken);
router.get("/", getSettings);
router.patch("/", validate(updateSettingsSchema), patchSettings);

export default router;
