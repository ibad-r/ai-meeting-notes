import { eq, inArray } from "drizzle-orm";
import { getAuth } from "firebase-admin/auth";
import { db } from "../../config/db.js";
import { actionItems, meetings, users } from "../../db/schema/index.js";
import { AppError } from "../../utils/AppError.js";

export const getProfileWithStats = async (userId: number) => {
  const userRows = await db
    .select()
    .from(users)
    .where(eq(users.id, userId))
    .limit(1);

  const user = userRows[0];
  if (!user) {
    throw new AppError("User not found", 404, "NOT_FOUND");
  }

  const userMeetings = await db
    .select({ id: meetings.id, hasAi: meetings.hasAi })
    .from(meetings)
    .where(eq(meetings.userId, userId));

  const meetingIds = userMeetings.map((m) => m.id);
  let tasksDone = 0;

  if (meetingIds.length > 0) {
    const items = await db
      .select({ isDone: actionItems.isDone })
      .from(actionItems)
      .where(inArray(actionItems.meetingId, meetingIds));
    tasksDone = items.filter((item) => item.isDone).length;
  }

  return {
    user,
    stats: {
      totalMeetings: userMeetings.length,
      aiSummaries: userMeetings.filter((m) => m.hasAi).length,
      tasksDone,
    },
  };
};

export const updateProfileForUser = async (
  userId: number,
  input: { name?: string | undefined; photoUrl?: string | null | undefined },
) => {
  const patch: Record<string, unknown> = { updatedAt: new Date() };
  if (input.name !== undefined) patch.name = input.name.trim();
  if (input.photoUrl !== undefined) patch.photoUrl = input.photoUrl;

  const updated = await db
    .update(users)
    .set(patch)
    .where(eq(users.id, userId))
    .returning();

  if (!updated[0]) {
    throw new AppError("User not found", 404, "NOT_FOUND");
  }
  return updated[0];
};

export const deleteAccountForUser = async (
  userId: number,
  firebaseUid: string,
) => {
  await db.delete(users).where(eq(users.id, userId));
  try {
    await getAuth().deleteUser(firebaseUid);
  } catch {
    // Ignore if Firebase user was already deleted
  }
};
