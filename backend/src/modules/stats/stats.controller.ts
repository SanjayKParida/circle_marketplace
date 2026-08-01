import type { Request, Response } from "express";
import { asyncHandler } from "../../middleware/asyncHandler";
import * as statsService from "./stats.service";

export const getStats = asyncHandler(async (_req: Request, res: Response) => {
  const stats = await statsService.getStats();
  res.status(200).json({ data: stats });
});
