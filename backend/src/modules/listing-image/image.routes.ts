import { Router } from "express";
import { validateRequest } from "../../middleware/validateRequest";
import { addListingImage, deleteListingImage } from "./image.controller";
import {
  createListingImageSchema,
  imageIdParamsSchema,
  listingIdParamsSchema,
} from "./image.schema";

/** Nested under /api/listings/:listingId/images */
export const listingImagesRouter = Router({ mergeParams: true });

listingImagesRouter.post(
  "/",
  validateRequest(listingIdParamsSchema, "params"),
  validateRequest(createListingImageSchema),
  addListingImage,
);

/** Mounted at /api/listing-images */
export const listingImagesByIdRouter = Router();

listingImagesByIdRouter.delete(
  "/:id",
  validateRequest(imageIdParamsSchema, "params"),
  deleteListingImage,
);
