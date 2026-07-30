import { z } from "zod";

export const createListingSchema = z.object({
  title: z.string().min(1).max(200),
  description: z.string().min(1).max(5000),
  categoryId: z.string().uuid(),
  fieldValues: z.record(z.unknown()).optional(),
});

export const updateListingSchema = z.object({
  title: z.string().min(1).max(200).optional(),
  description: z.string().min(1).max(5000).optional(),
  fieldValues: z.record(z.unknown()).optional(),
});
