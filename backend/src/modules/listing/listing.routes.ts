import { Router } from "express";
import { validateRequest } from "../../middleware/validateRequest";
import {
  createListing,
  getListing,
  listListings,
} from "./listing.controller";
import {
  createListingSchema,
  listingIdParamsSchema,
  listListingsQuerySchema,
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

export default router;
