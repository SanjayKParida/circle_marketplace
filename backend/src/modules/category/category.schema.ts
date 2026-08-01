import { z } from "zod";

export const createCategorySchema = z.object({
  name: z.string().trim().min(1, "name is required").max(100),
  description: z.string().trim().max(1000).optional().nullable(),
});

export const updateCategorySchema = z
  .object({
    name: z.string().trim().min(1).max(100).optional(),
    description: z.string().trim().max(1000).optional().nullable(),
  })
  .refine(
    (data) => data.name !== undefined || data.description !== undefined,
    { message: "At least one of name or description is required" },
  );

export const categoryIdParamsSchema = z.object({
  id: z.string().uuid("id must be a valid UUID"),
});

export type CreateCategoryInput = z.infer<typeof createCategorySchema>;
export type UpdateCategoryInput = z.infer<typeof updateCategorySchema>;
