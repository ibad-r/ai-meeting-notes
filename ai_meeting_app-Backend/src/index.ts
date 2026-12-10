import "./config/firebase.js";
import { env } from "./config/env.js";
import app from "./app.js";
import { logger } from "./utils/logger.js";

const PORT = Number(env.PORT) || 3080;

app.listen(PORT, () => {
  logger.info(`MeetAI backend running on http://localhost:${PORT}`);
});
