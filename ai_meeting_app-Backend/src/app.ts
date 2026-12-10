import express from "express";
import { errorHandler } from "./middleware/error.middleware.js";
import { apiRateLimiter } from "./middleware/rateLimiter.middleware.js";
import authRoutes from "./modules/auth/auth.routes.js";
import meetingsRoutes from "./modules/meetings/meetings.routes.js";
import profileRoutes from "./modules/profile/profile.routes.js";
import settingsRoutes from "./modules/settings/settings.routes.js";

const app = express();

// Lightweight CORS headers for mobile & local dev clients
app.use((req, res, next) => {
  res.header("Access-Control-Allow-Origin", "*");
  res.header(
    "Access-Control-Allow-Headers",
    "Origin, X-Requested-With, Content-Type, Accept, Authorization",
  );
  res.header("Access-Control-Allow-Methods", "GET, POST, PATCH, PUT, DELETE, OPTIONS");
  if (req.method === "OPTIONS") {
    return res.sendStatus(204);
  }
  return next();
});

app.use(express.json({ limit: "2mb" }));
app.use("/api", apiRateLimiter);

app.get("/health", (_req, res) => {
  res.status(200).json({
    success: true,
    message: "MeetAI backend is running",
    aiProvider: "gemini",
  });
});

app.use("/api/auth", authRoutes);
app.use("/api/meetings", meetingsRoutes);
app.use("/api/profile", profileRoutes);
app.use("/api/settings", settingsRoutes);

app.use((_req, res) => {
  res.status(404).json({
    success: false,
    code: "NOT_FOUND",
    message: "Route not found",
  });
});

app.use(errorHandler);

export default app;
