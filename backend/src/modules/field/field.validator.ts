import { z } from "zod";
import { FieldType } from "../../shared/enums/FieldType";

export const createFieldSchema = z.object({
  name: z.string().min(1).max(100),
  type: z.nativeEnum(FieldType),
  categoryId: z.string().uuid(),
  required: z.boolean().optional(),
  options: z.array(z.string()).optional(),
});

export const updateFieldSchema = z.object({
  name: z.string().min(1).max(100).optional(),
  type: z.nativeEnum(FieldType).optional(),
  required: z.boolean().optional(),
  options: z.array(z.string()).optional(),
});
