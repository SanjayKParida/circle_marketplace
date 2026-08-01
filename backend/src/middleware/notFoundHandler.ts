import type { RequestHandler } from "express";
import { ApiError } from "../lib/ApiError";

/** Catch-all for unmatched routes. Must sit before errorHandler. */
export const notFoundHandler: RequestHandler = (req, _res, next) => {
  next(new ApiError(404, `Route not found: ${req.method} ${req.path}`, "NOT_FOUND"));
};
