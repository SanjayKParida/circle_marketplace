import { Router } from "express";
import { validate } from "../../middleware/validation.middleware";
import { CategoryController } from "./category.controller";
import {
  createCategorySchema,
  updateCategorySchema,
} from "./category.validator";

const router = Router();
const controller = new CategoryController();

router.get("/", controller.getAll);
router.get("/:id", controller.getById);
router.post("/", validate(createCategorySchema), controller.create);
router.patch("/:id", validate(updateCategorySchema), controller.update);
router.delete("/:id", controller.delete);

export default router;
