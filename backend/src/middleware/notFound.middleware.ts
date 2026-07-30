import { NextFunction, Request, Response } from "express";
import { ApiError } from "../shared/errors/ApiError";

export const notFoundMiddleware = (
  _req: Request,
  _res: Response,
  next: NextFunction
) => {
  next(new ApiError(404, "Route not found"));
};
