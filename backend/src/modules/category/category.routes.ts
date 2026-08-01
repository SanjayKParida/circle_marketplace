import { Router } from "express";
import { validateRequest } from "../../middleware/validateRequest";
import {
  createCategory,
  deleteCategory,
  getCategory,
  listCategories,
} from "./category.controller";
import {
  categoryIdParamsSchema,
  createCategorySchema,
} from "./category.schema";

const router = Router();

router.post("/", validateRequest(createCategorySchema), createCategory);
router.get("/", listCategories);
router.get(
  "/:id",
  validateRequest(categoryIdParamsSchema, "params"),
  getCategory,
);
router.delete(
  "/:id",
  validateRequest(categoryIdParamsSchema, "params"),
  deleteCategory,
);

export default router;
