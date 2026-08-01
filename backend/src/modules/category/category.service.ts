import { ApiError } from "../../lib/ApiError";
import { prisma } from "../../lib/prisma";
import { slugify } from "../../utils/slugify";
import type { CreateCategoryInput } from "./category.schema";

export async function createCategory(input: CreateCategoryInput) {
  const slug = slugify(input.name);
  if (!slug) {
    throw new ApiError(
      400,
      "name produces an empty slug",
      "VALIDATION_ERROR",
    );
  }

  const existing = await prisma.category.findFirst({
    where: {
      OR: [{ name: input.name }, { slug }],
    },
  });

  if (existing) {
    throw new ApiError(
      409,
      "A category with this name or slug already exists",
      "CONFLICT",
    );
  }

  return prisma.category.create({
    data: {
      name: input.name,
      slug,
      description: input.description ?? null,
    },
  });
}

export async function listActiveCategories() {
  return prisma.category.findMany({
    where: { isActive: true },
    orderBy: { name: "asc" },
  });
}

export async function getCategoryById(id: string) {
  const category = await prisma.category.findUnique({
    where: { id },
    include: {
      fields: {
        where: { isActive: true },
        orderBy: { displayOrder: "asc" },
      },
    },
  });

  if (!category) {
    throw new ApiError(404, "Category not found", "NOT_FOUND");
  }

  return category;
}

export async function softDeleteCategory(id: string) {
  const category = await prisma.category.findUnique({ where: { id } });
  if (!category) {
    throw new ApiError(404, "Category not found", "NOT_FOUND");
  }

  const listingCount = await prisma.listing.count({
    where: { categoryId: id },
  });

  const updated = await prisma.category.update({
    where: { id },
    data: { isActive: false },
  });

  return {
    ...updated,
    hasPublishedListings: listingCount > 0,
  };
}
