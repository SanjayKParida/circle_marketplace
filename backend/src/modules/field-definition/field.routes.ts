import { Router } from "express";
import { validateRequest } from "../../middleware/validateRequest";
import {
  createField,
  deleteField,
  listFields,
  reorderFields,
  updateField,
} from "./field.controller";
import {
  categoryIdParamsSchema,
  createFieldSchema,
  deleteFieldQuerySchema,
  fieldIdParamsSchema,
  listFieldsQuerySchema,
  reorderFieldsSchema,
  updateFieldSchema,
} from "./field.schema";

/** Nested under /api/categories/:categoryId/fields */
export const categoryFieldsRouter = Router({ mergeParams: true });

categoryFieldsRouter.post(
  "/",
  validateRequest(categoryIdParamsSchema, "params"),
  validateRequest(createFieldSchema),
  createField,
);

categoryFieldsRouter.get(
  "/",
  validateRequest(categoryIdParamsSchema, "params"),
  validateRequest(listFieldsQuerySchema, "query"),
  listFields,
);

categoryFieldsRouter.patch(
  "/reorder",
  validateRequest(categoryIdParamsSchema, "params"),
  validateRequest(reorderFieldsSchema),
  reorderFields,
);

/** Mounted at /api/fields */
export const fieldsRouter = Router();

fieldsRouter.patch(
  "/:id",
  validateRequest(fieldIdParamsSchema, "params"),
  validateRequest(updateFieldSchema),
  updateField,
);

fieldsRouter.delete(
  "/:id",
  validateRequest(fieldIdParamsSchema, "params"),
  validateRequest(deleteFieldQuerySchema, "query"),
  deleteField,
);
