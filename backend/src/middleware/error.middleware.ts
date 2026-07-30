import { NextFunction, Request, Response } from "express";
import { ApiError } from "../shared/errors/ApiError";
import { sendError } from "../shared/responses/ApiResponse";
import { logger } from "../config/logger";

export const errorMiddleware = (
  err: Error,
  _req: Request,
  res: Response,
  _next: NextFunction
) => {
  if (err instanceof ApiError) {
    return sendError(res, err.statusCode, err.message, err.details);
  }

  logger.error("Unhandled error", { message: err.message, stack: err.stack });
  return sendError(res, 500, "Internal server error");
};
