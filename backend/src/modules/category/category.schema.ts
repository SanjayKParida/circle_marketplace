import { z } from "zod";

export const createCategorySchema = z.object({
  name: z.string().trim().min(1, "name is required").max(100),
  description: z.string().trim().max(1000).optional().nullable(),
});

export const categoryIdParamsSchema = z.object({
  id: z.string().uuid("id must be a valid UUID"),
});

export type CreateCategoryInput = z.infer<typeof createCategorySchema>;
