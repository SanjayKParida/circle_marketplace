import { Router } from "express";
import { validate } from "../../middleware/validation.middleware";
import { ListingController } from "./listing.controller";
import {
  createListingSchema,
  updateListingSchema,
} from "./listing.validator";

const router = Router();
const controller = new ListingController();

router.get("/", controller.getAll);
router.get("/:id", controller.getById);
router.post("/", validate(createListingSchema), controller.create);
router.patch("/:id", validate(updateListingSchema), controller.update);
router.delete("/:id", controller.delete);

export default router;
