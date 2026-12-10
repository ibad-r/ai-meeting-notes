import { eq } from "drizzle-orm";
import { db } from "../../config/db.js";
import { users, userSettings, type User } from "../../db/schema/index.js";

export interface CreateUserInput {
  firebaseUid: string;
  email: string;
  name: string | null;
  photoUrl: string | null;
  provider: string;
}

export const findUserByFirebaseUid = async (
  firebaseUid: string,
): Promise<User | null> => {
  const rows = await db
    .select()
    .from(users)
    .where(eq(users.firebaseUid, firebaseUid))
    .limit(1);
  return rows[0] ?? null;
};

export const createUserRecord = async (input: CreateUserInput): Promise<User> => {
  const rows = await db
    .insert(users)
    .values({
      firebaseUid: input.firebaseUid,
      email: input.email,
      name: input.name,
      photoUrl: input.photoUrl,
      provider: input.provider,
    })
    .returning();

  const created = rows[0];
  if (!created) {
    throw new Error("Failed to insert user record");
  }
  return created;
};

export const ensureDefaultUserSettings = async (userId: number) => {
  const existing = await db
    .select()
    .from(userSettings)
    .where(eq(userSettings.userId, userId))
    .limit(1);

  if (existing[0]) {
    return existing[0];
  }

  const inserted = await db
    .insert(userSettings)
    .values({ userId })
    .returning();
  return inserted[0]!;
};
