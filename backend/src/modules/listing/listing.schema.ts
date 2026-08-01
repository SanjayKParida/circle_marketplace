import { z } from "zod";

export const createListingSchema = z.object({
  categoryId: z.string().uuid("categoryId must be a valid UUID"),
  title: z.string().trim().min(1, "title is required").max(200),
  description: z.string().trim().max(5000).optional().nullable(),
  price: z.number().finite().nonnegative("price must be >= 0"),
  condition: z.string().trim().min(1, "condition is required").max(100),
  fieldValues: z.record(z.string(), z.unknown()),
  sellerName: z.string().trim().max(200).optional().nullable(),
});

export const listingIdParamsSchema = z.object({
  id: z.string().uuid("id must be a valid UUID"),
});

export const listListingsQuerySchema = z.object({
  categoryId: z.string().uuid("categoryId must be a valid UUID").optional(),
  page: z.coerce.number().int().min(1).default(1),
  pageSize: z.coerce.number().int().min(1).max(50).default(12),
  search: z.string().max(100).optional(),
});

export type CreateListingInput = z.infer<typeof createListingSchema>;
export type ListListingsQuery = z.infer<typeof listListingsQuerySchema>;
