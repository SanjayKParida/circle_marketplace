import { ListingStatus } from "@prisma/client";
import { z } from "zod";

export const createListingSchema = z.object({
  categoryId: z.string().uuid("categoryId must be a valid UUID"),
  title: z.string().trim().min(1, "title is required").max(200),
  description: z.string().trim().max(5000).optional().nullable(),
  price: z.number().finite().nonnegative("price must be >= 0"),
  condition: z.string().trim().min(1, "condition is required").max(100),
  status: z.nativeEnum(ListingStatus).optional(),
  fieldValues: z.record(z.string(), z.unknown()),
  sellerName: z.string().trim().max(200).optional().nullable(),
});

export const updateListingSchema = z
  .object({
    title: z.string().trim().min(1).max(200).optional(),
    description: z.string().trim().max(5000).optional().nullable(),
    price: z.number().finite().nonnegative("price must be >= 0").optional(),
    condition: z.string().trim().min(1).max(100).optional(),
    status: z.nativeEnum(ListingStatus).optional(),
    fieldValues: z.record(z.string(), z.unknown()).optional(),
    sellerName: z.string().trim().max(200).optional().nullable(),
  })
  .refine(
    (data) =>
      data.title !== undefined ||
      data.description !== undefined ||
      data.price !== undefined ||
      data.condition !== undefined ||
      data.status !== undefined ||
      data.fieldValues !== undefined ||
      data.sellerName !== undefined,
    {
      message:
        "At least one of title, description, price, condition, status, fieldValues, or sellerName is required",
    },
  );

export const listingIdParamsSchema = z.object({
  id: z.string().uuid("id must be a valid UUID"),
});

export const listListingsQuerySchema = z.object({
  categoryId: z.string().uuid("categoryId must be a valid UUID").optional(),
  page: z.coerce.number().int().min(1).default(1),
  pageSize: z.coerce.number().int().min(1).max(50).default(12),
  status: z.nativeEnum(ListingStatus).default(ListingStatus.PUBLISHED),
  search: z.string().max(100).optional(),
});

export type CreateListingInput = z.infer<typeof createListingSchema>;
export type UpdateListingInput = z.infer<typeof updateListingSchema>;
export type ListListingsQuery = z.infer<typeof listListingsQuerySchema>;
