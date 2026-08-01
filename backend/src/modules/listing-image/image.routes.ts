import { Router } from "express";
import { validateRequest } from "../../middleware/validateRequest";
import { addListingImage } from "./image.controller";
import {
  createListingImageSchema,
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
