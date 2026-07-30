import { NextFunction, Request, Response } from "express";
import { ZodSchema } from "zod";
import { ApiError } from "../shared/errors/ApiError";

type RequestTarget = "body" | "query" | "params";

export const validate =
  (schema: ZodSchema, target: RequestTarget = "body") =>
  (req: Request, _res: Response, next: NextFunction) => {
    const result = schema.safeParse(req[target]);

    if (!result.success) {
      return next(
        new ApiError(400, "Validation failed", result.error.flatten())
      );
    }

    req[target] = result.data;
    return next();
  };
