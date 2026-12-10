import { eq } from "drizzle-orm";
import { db } from "../../config/db.js";
import { userSettings } from "../../db/schema/index.js";
import { ensureDefaultUserSettings } from "../auth/auth.repository.js";

export interface UpdateSettingsInput {
  theme?: string | undefined;
  language?: string | undefined;
  aiModel?: string | undefined;
  summaryStyle?: string | undefined;
  outputFormat?: string | undefined;
  notificationsEnabled?: boolean | undefined;
}

export const getSettingsForUser = async (userId: number) => {
  return ensureDefaultUserSettings(userId);
};

export const updateSettingsForUser = async (
  userId: number,
  input: UpdateSettingsInput,
) => {
  await ensureDefaultUserSettings(userId);

  const patch: Record<string, unknown> = { updatedAt: new Date() };
  if (input.theme !== undefined) patch.theme = input.theme;
  if (input.language !== undefined) patch.language = input.language;
  if (input.aiModel !== undefined) patch.aiModel = input.aiModel;
  if (input.summaryStyle !== undefined) patch.summaryStyle = input.summaryStyle;
  if (input.outputFormat !== undefined) patch.outputFormat = input.outputFormat;
  if (input.notificationsEnabled !== undefined) {
    patch.notificationsEnabled = input.notificationsEnabled;
  }

  const updated = await db
    .update(userSettings)
    .set(patch)
    .where(eq(userSettings.userId, userId))
    .returning();

  return updated[0]!;
};
