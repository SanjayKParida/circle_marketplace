import { Prisma } from "@prisma/client";
import { ApiError } from "../../lib/ApiError";
import { prisma } from "../../lib/prisma";
import type {
  CreateFieldInput,
  ReorderFieldsInput,
  UpdateFieldInput,
} from "./field.schema";

async function assertCategoryExists(categoryId: string) {
  const category = await prisma.category.findUnique({
    where: { id: categoryId },
  });

  if (!category) {
    throw new ApiError(404, "Category not found", "NOT_FOUND");
  }

  return category;
}

export async function createField(
  categoryId: string,
  input: CreateFieldInput,
) {
  await assertCategoryExists(categoryId);

  const duplicate = await prisma.fieldDefinition.findUnique({
    where: {
      categoryId_fieldKey: {
        categoryId,
        fieldKey: input.fieldKey,
      },
    },
  });

  if (duplicate) {
    throw new ApiError(
      409,
      `A field with key "${input.fieldKey}" already exists in this category`,
      "CONFLICT",
    );
  }

  return prisma.fieldDefinition.create({
    data: {
      categoryId,
      fieldKey: input.fieldKey,
      label: input.label,
      type: input.type,
      required: input.required ?? false,
      placeholder: input.placeholder ?? null,
      defaultValue: input.defaultValue ?? null,
      options:
        input.options == null
          ? Prisma.JsonNull
          : (input.options as Prisma.InputJsonValue),
      validation:
        input.validation == null
          ? Prisma.JsonNull
          : (input.validation as Prisma.InputJsonValue),
      dependsOnFieldKey: input.dependsOnFieldKey ?? null,
      dependsOnValue: input.dependsOnValue ?? null,
      displayOrder: input.displayOrder ?? 0,
    },
  });
}

export async function listFields(
  categoryId: string,
  options: { includeInactive?: boolean } = {},
) {
  await assertCategoryExists(categoryId);

  return prisma.fieldDefinition.findMany({
    where: {
      categoryId,
      ...(options.includeInactive ? {} : { isActive: true }),
    },
    orderBy: { displayOrder: "asc" },
  });
}

export async function reorderFields(
  categoryId: string,
  input: ReorderFieldsInput,
) {
  await assertCategoryExists(categoryId);

  const activeFields = await prisma.fieldDefinition.findMany({
    where: { categoryId, isActive: true },
    select: { id: true },
  });
  const activeIds = new Set(activeFields.map((f) => f.id));

  if (input.orderedIds.length !== activeIds.size) {
    throw new ApiError(
      400,
      "orderedIds must include every active field in this category exactly once",
      "VALIDATION_ERROR",
    );
  }

  for (const id of input.orderedIds) {
    if (!activeIds.has(id)) {
      throw new ApiError(
        400,
        `Field ${id} is not an active field of this category`,
        "VALIDATION_ERROR",
      );
    }
  }

  await prisma.$transaction(
    input.orderedIds.map((id, index) =>
      prisma.fieldDefinition.update({
        where: { id },
        data: { displayOrder: index + 1 },
      }),
    ),
  );

  return listFields(categoryId, { includeInactive: false });
}

export async function updateField(id: string, input: UpdateFieldInput) {
  const field = await prisma.fieldDefinition.findUnique({ where: { id } });
  if (!field) {
    throw new ApiError(404, "Field definition not found", "NOT_FOUND");
  }

  const changingKey =
    input.fieldKey !== undefined && input.fieldKey !== field.fieldKey;
  const changingType =
    input.type !== undefined && input.type !== field.type;

  if (changingKey || changingType) {
    const listingCount = await prisma.listing.count({
      where: { categoryId: field.categoryId },
    });

    if (listingCount > 0) {
      throw new ApiError(
        409,
        "Cannot change fieldKey or type because listings already exist in this category. Existing fieldValues would become inconsistent.",
        "CONFLICT",
      );
    }
  }

  if (changingKey) {
    const duplicate = await prisma.fieldDefinition.findUnique({
      where: {
        categoryId_fieldKey: {
          categoryId: field.categoryId,
          fieldKey: input.fieldKey!,
        },
      },
    });

    if (duplicate) {
      throw new ApiError(
        409,
        `A field with key "${input.fieldKey}" already exists in this category`,
        "CONFLICT",
      );
    }
  }

  const data: Prisma.FieldDefinitionUpdateInput = {};

  if (input.fieldKey !== undefined) data.fieldKey = input.fieldKey;
  if (input.label !== undefined) data.label = input.label;
  if (input.type !== undefined) data.type = input.type;
  if (input.required !== undefined) data.required = input.required;
  if (input.placeholder !== undefined) data.placeholder = input.placeholder;
  if (input.defaultValue !== undefined) data.defaultValue = input.defaultValue;
  if (input.displayOrder !== undefined) data.displayOrder = input.displayOrder;
  if (input.isActive !== undefined) data.isActive = input.isActive;
  if (input.dependsOnFieldKey !== undefined) {
    data.dependsOnFieldKey = input.dependsOnFieldKey;
  }
  if (input.dependsOnValue !== undefined) {
    data.dependsOnValue = input.dependsOnValue;
  }
  if (input.options !== undefined) {
    data.options =
      input.options === null
        ? Prisma.JsonNull
        : (input.options as Prisma.InputJsonValue);
  }
  if (input.validation !== undefined) {
    data.validation =
      input.validation === null
        ? Prisma.JsonNull
        : (input.validation as Prisma.InputJsonValue);
  }

  return prisma.fieldDefinition.update({
    where: { id },
    data,
  });
}

export async function softDeleteField(id: string) {
  const field = await prisma.fieldDefinition.findUnique({ where: { id } });
  if (!field) {
    throw new ApiError(404, "Field definition not found", "NOT_FOUND");
  }

  return prisma.fieldDefinition.update({
    where: { id },
    data: { isActive: false },
  });
}

/** Permanently removes an inactive field so its fieldKey can be reused. */
export async function hardDeleteField(id: string) {
  const field = await prisma.fieldDefinition.findUnique({ where: { id } });
  if (!field) {
    throw new ApiError(404, "Field definition not found", "NOT_FOUND");
  }

  if (field.isActive) {
    throw new ApiError(
      400,
      "Deactivate the field before permanently deleting it",
      "VALIDATION_ERROR",
    );
  }

  await prisma.fieldDefinition.delete({ where: { id } });
  return { id };
}
