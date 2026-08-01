import { Prisma } from "@prisma/client";
import type { ErrorRequestHandler, Response } from "express";
import { ZodError } from "zod";
import { ApiError } from "../lib/ApiError";

type ApiErrorBody = {
  error: {
    message: string;
    code: string;
    details?: unknown;
  };
};

const sendError = (
  res: Response,
  status: number,
  body: ApiErrorBody,
): void => {
  res.status(status).json(body);
};

/**
 * Centralized Express error-handling middleware.
 * Must be registered after all routes.
 */
export const errorHandler: ErrorRequestHandler = (err, _req, res, _next) => {
  if (err instanceof ZodError) {
    sendError(res, 400, {
      error: {
        message: "Validation failed",
        code: "VALIDATION_ERROR",
        details: err.issues.map((issue) => ({
          path: issue.path.map(String).join("."),
          message: issue.message,
        })),
      },
    });
    return;
  }

  if (err instanceof ApiError) {
    sendError(res, err.statusCode, {
      error: {
        message: err.message,
        code: err.code,
        ...(err.details !== undefined ? { details: err.details } : {}),
      },
    });
    return;
  }

  if (err instanceof Prisma.PrismaClientKnownRequestError) {
    if (err.code === "P2002") {
      sendError(res, 409, {
        error: {
          message: "A record with this value already exists",
          code: "CONFLICT",
          details: { target: err.meta?.target },
        },
      });
      return;
    }

    if (err.code === "P2025") {
      sendError(res, 404, {
        error: {
          message: "Record not found",
          code: "NOT_FOUND",
        },
      });
      return;
    }
  }

  // Log full error server-side; never send stack traces to the client.
  console.error(err);

  sendError(res, 500, {
    error: {
      message: "Internal server error",
      code: "INTERNAL_SERVER_ERROR",
    },
  });
};
