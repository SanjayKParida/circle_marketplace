import type { Request, Response } from "express";
import { asyncHandler } from "../../middleware/asyncHandler";
import type { CreateListingImageInput } from "./image.schema";
import * as imageService from "./image.service";

export const addListingImage = asyncHandler(
  async (req: Request, res: Response) => {
    const image = await imageService.addListingImage(
      req.params.listingId as string,
      req.body as CreateListingImageInput,
    );
    res.status(201).json({ data: image });
  },
);

export const deleteListingImage = asyncHandler(
  async (req: Request, res: Response) => {
    const result = await imageService.deleteListingImage(
      req.params.id as string,
    );
    res.status(200).json({ data: result });
  },
);
