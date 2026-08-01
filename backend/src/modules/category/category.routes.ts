import { Router } from "express";
import { validateRequest } from "../../middleware/validateRequest";
import {
  createCategory,
  deleteCategory,
  getCategory,
  listCategories,
  updateCategory,
} from "./category.controller";
import {
  categoryIdParamsSchema,
  createCategorySchema,
  updateCategorySchema,
} from "./category.schema";

const router = Router();

router.post("/", validateRequest(createCategorySchema), createCategory);
router.get("/", listCategories);
router.get(
  "/:id",
  validateRequest(categoryIdParamsSchema, "params"),
  getCategory,
);
router.patch(
  "/:id",
  validateRequest(categoryIdParamsSchema, "params"),
  validateRequest(updateCategorySchema),
  updateCategory,
);
router.delete(
  "/:id",
  validateRequest(categoryIdParamsSchema, "params"),
  deleteCategory,
);

export default router;
