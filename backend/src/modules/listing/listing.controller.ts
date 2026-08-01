import type { Request, Response } from "express";
import { asyncHandler } from "../../middleware/asyncHandler";
import type {
  CreateListingInput,
  ListListingsQuery,
  UpdateListingInput,
} from "./listing.schema";
import * as listingService from "./listing.service";

export const createListing = asyncHandler(
  async (req: Request, res: Response) => {
    const listing = await listingService.createListing(
      req.body as CreateListingInput,
    );
    res.status(201).json({ data: listing });
  },
);

export const listListings = asyncHandler(
  async (req: Request, res: Response) => {
    const result = await listingService.listListings(
      req.query as unknown as ListListingsQuery,
    );
    const totalPages =
      result.pageSize > 0 ? Math.ceil(result.total / result.pageSize) : 0;
    res.status(200).json({
      data: result.listings,
      meta: {
        page: result.page,
        pageSize: result.pageSize,
        total: result.total,
        totalPages,
      },
    });
  },
);

export const getListing = asyncHandler(async (req: Request, res: Response) => {
  const listing = await listingService.getListingById(req.params.id as string);
  res.status(200).json({ data: listing });
});

export const updateListing = asyncHandler(
  async (req: Request, res: Response) => {
    const listing = await listingService.updateListing(
      req.params.id as string,
      req.body as UpdateListingInput,
    );
    res.status(200).json({ data: listing });
  },
);

export const deleteListing = asyncHandler(
  async (req: Request, res: Response) => {
    const result = await listingService.deleteListing(req.params.id as string);
    res.status(200).json({ data: result });
  },
);
