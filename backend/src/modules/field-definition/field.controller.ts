import type { Request, Response } from "express";
import { asyncHandler } from "../../middleware/asyncHandler";
import type {
  CreateFieldInput,
  DeleteFieldQuery,
  ListFieldsQuery,
  ReorderFieldsInput,
  UpdateFieldInput,
} from "./field.schema";
import * as fieldService from "./field.service";

export const createField = asyncHandler(async (req: Request, res: Response) => {
  const field = await fieldService.createField(
    req.params.categoryId as string,
    req.body as CreateFieldInput,
  );
  res.status(201).json({ data: field });
});

export const listFields = asyncHandler(async (req: Request, res: Response) => {
  const query = req.query as unknown as ListFieldsQuery;
  const fields = await fieldService.listFields(
    req.params.categoryId as string,
    { includeInactive: query.includeInactive === true },
  );
  res.status(200).json({ data: fields });
});

export const reorderFields = asyncHandler(
  async (req: Request, res: Response) => {
    const fields = await fieldService.reorderFields(
      req.params.categoryId as string,
      req.body as ReorderFieldsInput,
    );
    res.status(200).json({ data: fields });
  },
);

export const updateField = asyncHandler(async (req: Request, res: Response) => {
  const field = await fieldService.updateField(
    req.params.id as string,
    req.body as UpdateFieldInput,
  );
  res.status(200).json({ data: field });
});

export const deleteField = asyncHandler(async (req: Request, res: Response) => {
  const query = req.query as unknown as DeleteFieldQuery;
  const id = req.params.id as string;

  if (query.hard === true) {
    const result = await fieldService.hardDeleteField(id);
    res.status(200).json({ data: result });
    return;
  }

  const field = await fieldService.softDeleteField(id);
  res.status(200).json({ data: field });
});
