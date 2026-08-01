import type { NextFunction, Request, RequestHandler, Response } from "express";
import type { ZodType } from "zod";

type RequestTarget = "body" | "query" | "params";

/**
 * Factory that returns Express middleware validating a request target with a Zod schema.
 * On success, writes the parsed value onto the request and calls next().
 * On failure, forwards the ZodError via next().
 *
 * Express 5 exposes `req.query` / `req.params` as getter-only properties, so we
 * re-define them instead of assigning (which throws TypeError).
 */
export const validateRequest = <T extends ZodType>(
  schema: T,
  target: RequestTarget = "body",
): RequestHandler => {
  return (req: Request, _res: Response, next: NextFunction): void => {
    const result = schema.safeParse(req[target]);

    if (!result.success) {
      next(result.error);
      return;
    }

    // Parsed/coerced output (e.g. query string → number) replaces the raw input.
    if (target === "body") {
      req.body = result.data;
    } else {
      Object.defineProperty(req, target, {
        value: result.data,
        writable: true,
        configurable: true,
        enumerable: true,
      });
    }

    next();
  };
};
