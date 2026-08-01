import { z } from "zod";

export const createListingImageSchema = z.object({
  url: z.string().trim().url("url must be a valid URL").max(2000),
  displayOrder: z.number().int().min(0).optional(),
});

export const listingIdParamsSchema = z.object({
  listingId: z.string().uuid("listingId must be a valid UUID"),
});

export const imageIdParamsSchema = z.object({
  id: z.string().uuid("id must be a valid UUID"),
});

export type CreateListingImageInput = z.infer<typeof createListingImageSchema>;
