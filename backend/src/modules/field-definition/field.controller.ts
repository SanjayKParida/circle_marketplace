import type { Request, Response } from "express";
import { asyncHandler } from "../../middleware/asyncHandler";
import type { CreateFieldInput, UpdateFieldInput } from "./field.schema";
import * as fieldService from "./field.service";

export const createField = asyncHandler(async (req: Request, res: Response) => {
  const field = await fieldService.createField(
    req.params.categoryId as string,
    req.body as CreateFieldInput,
  );
  res.status(201).json({ data: field });
});

export const listFields = asyncHandler(async (req: Request, res: Response) => {
  const fields = await fieldService.listActiveFields(
    req.params.categoryId as string,
  );
  res.status(200).json({ data: fields });
});

export const updateField = asyncHandler(async (req: Request, res: Response) => {
  const field = await fieldService.updateField(
    req.params.id as string,
    req.body as UpdateFieldInput,
  );
  res.status(200).json({ data: field });
});

export const deleteField = asyncHandler(async (req: Request, res: Response) => {
  const field = await fieldService.softDeleteField(req.params.id as string);
  res.status(200).json({ data: field });
});
