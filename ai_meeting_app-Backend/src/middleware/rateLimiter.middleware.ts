import type { Response, NextFunction } from "express";
import type { AuthenticatedRequest } from "./auth.middleware.js";

interface RateLimitOptions {
  windowMs: number;
  maxRequests: number;
  message?: string;
}

export const createRateLimiter = ({
  windowMs,
  maxRequests,
  message = "Too many requests. Please slow down and try again.",
}: RateLimitOptions) => {
  const hits = new Map<string, { count: number; resetAt: number }>();

  return (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    const key = req.user?.uid ?? req.ip ?? "anonymous";
    const now = Date.now();
    const record = hits.get(key);

    if (!record || now > record.resetAt) {
      hits.set(key, { count: 1, resetAt: now + windowMs });
      return next();
    }

    if (record.count >= maxRequests) {
      const retryAfterSec = Math.ceil((record.resetAt - now) / 1000);
      res.setHeader("Retry-After", String(retryAfterSec));
      return res.status(429).json({
        success: false,
        code: "RATE_LIMITED",
        message,
      });
    }

    record.count += 1;
    return next();
  };
};

export const apiRateLimiter = createRateLimiter({
  windowMs: 60 * 1000,
  maxRequests: 120,
});

export const aiRateLimiter = createRateLimiter({
  windowMs: 60 * 1000,
  maxRequests: 15,
  message: "AI generation rate limit reached. Please wait a minute.",
});
