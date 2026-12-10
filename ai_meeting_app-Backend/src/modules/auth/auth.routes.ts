import { Router } from "express";
import { authenticateFirebaseToken } from "../../middleware/auth.middleware.js";
import { validate } from "../../middleware/validate.middleware.js";
import { login, register } from "./auth.controller.js";
import { registerSchema } from "./auth.validation.js";

const router = Router();

router.post("/login", authenticateFirebaseToken, login);
router.post(
  "/register",
  authenticateFirebaseToken,
  validate(registerSchema),
  register,
);

export default router;
