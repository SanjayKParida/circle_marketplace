import { Router } from "express";
import { validate } from "../../middleware/validation.middleware";
import { FieldController } from "./field.controller";
import { createFieldSchema, updateFieldSchema } from "./field.validator";

const router = Router();
const controller = new FieldController();

router.get("/", controller.getAll);
router.get("/:id", controller.getById);
router.post("/", validate(createFieldSchema), controller.create);
router.patch("/:id", validate(updateFieldSchema), controller.update);
router.delete("/:id", controller.delete);

export default router;
