import type { Request, Response, NextFunction } from "express";
import { getAuth } from "firebase-admin/auth";

export interface AuthenticatedRequest extends Request {
  user?: {
    uid: string;
    email?: string | undefined;
    name?: string | undefined;
    picture?: string | undefined;
    provider?: string | undefined;
  };
}

export const authenticateFirebaseToken = async (
  req: AuthenticatedRequest,
  res: Response,
  next: NextFunction,
) => {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader) {
      return res.status(401).json({
        success: false,
        code: "UNAUTHORIZED",
        message: "Authorization header is missing",
      });
    }

    if (!authHeader.startsWith("Bearer ")) {
      return res.status(401).json({
        success: false,
        code: "UNAUTHORIZED",
        message: "Invalid authorization format",
      });
    }

    const idToken = authHeader.slice("Bearer ".length).trim();

    if (!idToken) {
      return res.status(401).json({
        success: false,
        code: "UNAUTHORIZED",
        message: "Firebase ID token is missing",
      });
    }

    const decodedToken = await getAuth().verifyIdToken(idToken);
    const signInProvider = decodedToken.firebase?.sign_in_provider;

    req.user = {
      uid: decodedToken.uid,
      email: decodedToken.email,
      name: decodedToken.name,
      picture: decodedToken.picture,
      provider:
        signInProvider === "google.com"
          ? "google"
          : signInProvider === "password"
            ? "password"
            : (signInProvider ?? "firebase"),
    };

    return next();
  } catch (error: unknown) {
    const errObj = error as { code?: string; message?: string };
    console.error("Firebase token verification failed:", errObj?.code, errObj?.message);

    return res.status(401).json({
      success: false,
      code: "INVALID_TOKEN",
      message: "Invalid or expired Firebase token",
    });
  }
};
