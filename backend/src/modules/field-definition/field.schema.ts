import { FieldType } from "@prisma/client";
import { z } from "zod";

const OPTION_FIELD_TYPES: FieldType[] = [
  FieldType.SELECT,
  FieldType.RADIO,
  FieldType.MULTI_SELECT,
];

/** Slug-like identifier: lowercase letters, digits, underscores, hyphens; no spaces. */
const fieldKeySchema = z
  .string()
  .trim()
  .min(1, "fieldKey is required")
  .regex(
    /^[a-z][a-z0-9_-]*$/,
    "fieldKey must be a slug-like identifier (lowercase, no spaces)",
  );

const optionSchema = z.object({
  label: z.string().min(1),
  value: z.string().min(1),
});

const dependsOnRefine = <
  T extends {
    dependsOnFieldKey?: string | null;
    dependsOnValue?: string | null;
  },
>(
  data: T,
  ctx: z.RefinementCtx,
) => {
  const hasDependsOnKey =
    data.dependsOnFieldKey != null && data.dependsOnFieldKey !== "";

  if (
    hasDependsOnKey &&
    (data.dependsOnValue == null || data.dependsOnValue === "")
  ) {
    ctx.addIssue({
      code: "custom",
      path: ["dependsOnValue"],
      message: "dependsOnValue is required when dependsOnFieldKey is set",
    });
  }
};

export const createFieldSchema = z
  .object({
    fieldKey: fieldKeySchema,
    label: z.string().trim().min(1, "label is required").max(200),
    type: z.nativeEnum(FieldType),
    required: z.boolean().optional(),
    placeholder: z.string().trim().max(500).optional().nullable(),
    defaultValue: z.string().optional().nullable(),
    options: z.array(optionSchema).optional().nullable(),
    validation: z.record(z.string(), z.unknown()).optional().nullable(),
    dependsOnFieldKey: z.string().trim().min(1).optional().nullable(),
    dependsOnValue: z.string().optional().nullable(),
    displayOrder: z.number().int().optional(),
  })
  .superRefine((data, ctx) => {
    if (OPTION_FIELD_TYPES.includes(data.type)) {
      if (!data.options || data.options.length === 0) {
        ctx.addIssue({
          code: "custom",
          path: ["options"],
          message:
            "options must be a non-empty array for SELECT, RADIO, and MULTI_SELECT",
        });
      }
    }
    dependsOnRefine(data, ctx);
  });

export const listFieldsQuerySchema = z.object({
  // Query strings arrive as text; only explicit true/1 count as enabled.
  includeInactive: z.preprocess(
    (value) => value === true || value === "true" || value === "1",
    z.boolean(),
  ),
});

export const updateFieldSchema = z
  .object({
    fieldKey: fieldKeySchema.optional(),
    label: z.string().trim().min(1).max(200).optional(),
    type: z.nativeEnum(FieldType).optional(),
    required: z.boolean().optional(),
    placeholder: z.string().trim().max(500).optional().nullable(),
    defaultValue: z.string().optional().nullable(),
    options: z.array(optionSchema).optional().nullable(),
    validation: z.record(z.string(), z.unknown()).optional().nullable(),
    dependsOnFieldKey: z.string().trim().min(1).optional().nullable(),
    dependsOnValue: z.string().optional().nullable(),
    displayOrder: z.number().int().optional(),
    isActive: z.boolean().optional(),
  })
  .superRefine((data, ctx) => {
    if (data.type !== undefined && OPTION_FIELD_TYPES.includes(data.type)) {
      if (!data.options || data.options.length === 0) {
        ctx.addIssue({
          code: "custom",
          path: ["options"],
          message:
            "options must be a non-empty array for SELECT, RADIO, and MULTI_SELECT",
        });
      }
    } else if (data.options !== undefined && data.options?.length === 0) {
      ctx.addIssue({
        code: "custom",
        path: ["options"],
        message: "options cannot be an empty array",
      });
    }
    dependsOnRefine(data, ctx);
  });

export const categoryIdParamsSchema = z.object({
  categoryId: z.string().uuid("categoryId must be a valid UUID"),
});

export const fieldIdParamsSchema = z.object({
  id: z.string().uuid("id must be a valid UUID"),
});

export const deleteFieldQuerySchema = z.object({
  // Query strings arrive as text; only explicit true/1 enable hard delete.
  hard: z.preprocess(
    (value) => value === true || value === "true" || value === "1",
    z.boolean(),
  ),
});

export const reorderFieldsSchema = z.object({
  orderedIds: z
    .array(z.string().uuid("each orderedIds entry must be a UUID"))
    .min(1, "orderedIds must not be empty"),
});

export type CreateFieldInput = z.infer<typeof createFieldSchema>;
export type UpdateFieldInput = z.infer<typeof updateFieldSchema>;
export type ListFieldsQuery = z.infer<typeof listFieldsQuerySchema>;
export type DeleteFieldQuery = z.infer<typeof deleteFieldQuerySchema>;
export type ReorderFieldsInput = z.infer<typeof reorderFieldsSchema>;
