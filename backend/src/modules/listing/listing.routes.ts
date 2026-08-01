import { Router } from "express";
import { validateRequest } from "../../middleware/validateRequest";
import {
  createListing,
  deleteListing,
  getListing,
  listListings,
  updateListing,
} from "./listing.controller";
import {
  createListingSchema,
  listingIdParamsSchema,
  listListingsQuerySchema,
  updateListingSchema,
} from "./listing.schema";

const router = Router();

router.post("/", validateRequest(createListingSchema), createListing);
router.get(
  "/",
  validateRequest(listListingsQuerySchema, "query"),
  listListings,
);
router.get(
  "/:id",
  validateRequest(listingIdParamsSchema, "params"),
  getListing,
);
router.patch(
  "/:id",
  validateRequest(listingIdParamsSchema, "params"),
  validateRequest(updateListingSchema),
  updateListing,
);
router.delete(
  "/:id",
  validateRequest(listingIdParamsSchema, "params"),
  deleteListing,
);

export default router;
