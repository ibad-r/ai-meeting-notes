import type { Request, Response, NextFunction } from "express";
import type { ZodTypeAny } from "zod";

type RequestPart = "body" | "query" | "params";

export const validate = (schema: ZodTypeAny, part: RequestPart = "body") => {
  return (req: Request, _res: Response, next: NextFunction) => {
    const parsed = schema.safeParse(req[part]);
    if (!parsed.success) {
      return next(parsed.error);
    }
    if (part === "body") {
      req.body = parsed.data;
    }
    return next();
  };
};
