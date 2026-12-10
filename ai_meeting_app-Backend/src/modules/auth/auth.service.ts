import { AppError } from "../../utils/AppError.js";
import {
  createUserRecord,
  ensureDefaultUserSettings,
  findUserByFirebaseUid,
} from "./auth.repository.js";

export interface FirebaseUserData {
  uid: string;
  email?: string;
  name?: string | null;
  picture?: string | null;
  provider: string;
}

export const findOrCreateUser = async (userData: FirebaseUserData) => {
  let user = await findUserByFirebaseUid(userData.uid);

  if (!user) {
    user = await createUserRecord({
      firebaseUid: userData.uid,
      email: userData.email ?? "",
      name: userData.name ?? null,
      photoUrl: userData.picture ?? null,
      provider: userData.provider,
    });
  }

  const settings = await ensureDefaultUserSettings(user.id);
  return { user, settings };
};

export const requireDbUser = async (firebaseUser: {
  uid: string;
  email?: string | undefined;
  name?: string | undefined;
  picture?: string | undefined;
  provider?: string | undefined;
}) => {
  const existing = await findUserByFirebaseUid(firebaseUser.uid);
  if (existing) {
    return existing;
  }

  if (!firebaseUser.uid) {
    throw new AppError("User is not authenticated", 401, "UNAUTHORIZED");
  }

  const { user } = await findOrCreateUser({
    uid: firebaseUser.uid,
    email: firebaseUser.email ?? "",
    name: firebaseUser.name ?? null,
    picture: firebaseUser.picture ?? null,
    provider: firebaseUser.provider ?? "firebase",
  });
  return user;
};
