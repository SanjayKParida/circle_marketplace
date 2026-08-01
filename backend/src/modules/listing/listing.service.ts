import { Prisma, type FieldDefinition } from "@prisma/client";
import { ApiError } from "../../lib/ApiError";
import {
  isDependencyMet,
  validateFieldValues,
} from "../../lib/fieldValueValidator";
import { prisma } from "../../lib/prisma";
import type {
  CreateListingInput,
  ListListingsQuery,
  UpdateListingInput,
} from "./listing.schema";

function assertFieldValuesValid(
  fieldDefinitions: FieldDefinition[],
  fieldValues: Record<string, unknown>,
) {
  const result = validateFieldValues(fieldDefinitions, fieldValues);
  if (!result.valid) {
    throw new ApiError(
      400,
      "Invalid field values",
      "VALIDATION_ERROR",
      result.errors,
    );
  }
}

function asFieldValuesRecord(value: unknown): Record<string, unknown> {
  if (
    typeof value === "object" &&
    value !== null &&
    !Array.isArray(value)
  ) {
    return value as Record<string, unknown>;
  }
  return {};
}

function enrichFieldValues(
  fieldDefinitions: FieldDefinition[],
  fieldValues: Record<string, unknown>,
) {
  const enriched: Record<
    string,
    { value: unknown; label: string; type: FieldDefinition["type"] }
  > = {};

  for (const field of fieldDefinitions) {
    if (!field.isActive) continue;
    if (!isDependencyMet(field, fieldValues)) continue;
    if (!(field.fieldKey in fieldValues)) continue;

    enriched[field.fieldKey] = {
      value: fieldValues[field.fieldKey],
      label: field.label,
      type: field.type,
    };
  }

  return enriched;
}

export async function createListing(input: CreateListingInput) {
  const category = await prisma.category.findUnique({
    where: { id: input.categoryId },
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

  if (!category.isActive) {
    throw new ApiError(400, "Category is not active", "VALIDATION_ERROR");
  }

  assertFieldValuesValid(category.fields, input.fieldValues);

  return prisma.listing.create({
    data: {
      categoryId: input.categoryId,
      title: input.title,
      description: input.description ?? null,
      price: input.price,
      condition: input.condition,
      status: input.status,
      sellerName: input.sellerName ?? null,
      fieldValues: input.fieldValues as Prisma.InputJsonValue,
    },
    include: {
      category: {
        select: { id: true, name: true, slug: true },
      },
    },
  });
}

export async function listListings(query: ListListingsQuery) {
  const where: Prisma.ListingWhereInput = {
    status: query.status,
  };

  if (query.categoryId) {
    where.categoryId = query.categoryId;
  }

  const search = query.search?.trim();
  if (search) {
    const term = search;

    where.OR = [
      { title: { contains: term, mode: "insensitive" } },
      { description: { contains: term, mode: "insensitive" } },
      { sellerName: { contains: term, mode: "insensitive" } },
      { condition: { contains: term, mode: "insensitive" } },
      { category: { name: { contains: term, mode: "insensitive" } } },
    ];
  }

  const skip = (query.page - 1) * query.pageSize;

  const [listings, total] = await Promise.all([
    prisma.listing.findMany({
      where,
      skip,
      take: query.pageSize,
      orderBy: { createdAt: "desc" },
      include: {
        category: {
          select: { id: true, name: true, slug: true },
        },
        images: {
          orderBy: { displayOrder: "asc" },
          take: 1,
        },
      },
    }),
    prisma.listing.count({ where }),
  ]);

  return {
    listings,
    total,
    page: query.page,
    pageSize: query.pageSize,
  };
}

export async function getListingById(id: string) {
  const listing = await prisma.listing.findUnique({
    where: { id },
    include: {
      category: {
        select: { id: true, name: true, slug: true },
      },
      images: {
        orderBy: { displayOrder: "asc" },
      },
    },
  });

  if (!listing) {
    throw new ApiError(404, "Listing not found", "NOT_FOUND");
  }

  const fieldDefinitions = await prisma.fieldDefinition.findMany({
    where: { categoryId: listing.categoryId, isActive: true },
    orderBy: { displayOrder: "asc" },
  });

  const rawFieldValues = asFieldValuesRecord(listing.fieldValues);

  return {
    ...listing,
    fieldValues: enrichFieldValues(fieldDefinitions, rawFieldValues),
  };
}

export async function updateListing(id: string, input: UpdateListingInput) {
  const listing = await prisma.listing.findUnique({ where: { id } });
  if (!listing) {
    throw new ApiError(404, "Listing not found", "NOT_FOUND");
  }

  const existingValues = asFieldValuesRecord(listing.fieldValues);
  const mergedFieldValues =
    input.fieldValues !== undefined
      ? { ...existingValues, ...input.fieldValues }
      : existingValues;

  const fieldDefinitions = await prisma.fieldDefinition.findMany({
    where: { categoryId: listing.categoryId, isActive: true },
    orderBy: { displayOrder: "asc" },
  });
  assertFieldValuesValid(fieldDefinitions, mergedFieldValues);

  const data: Prisma.ListingUpdateInput = {};

  if (input.title !== undefined) data.title = input.title;
  if (input.description !== undefined) data.description = input.description;
  if (input.price !== undefined) data.price = input.price;
  if (input.condition !== undefined) data.condition = input.condition;
  if (input.status !== undefined) data.status = input.status;
  if (input.sellerName !== undefined) data.sellerName = input.sellerName;
  if (input.fieldValues !== undefined) {
    data.fieldValues = mergedFieldValues as Prisma.InputJsonValue;
  }

  return prisma.listing.update({
    where: { id },
    data,
    include: {
      category: {
        select: { id: true, name: true, slug: true },
      },
      images: {
        orderBy: { displayOrder: "asc" },
      },
    },
  });
}

export async function deleteListing(id: string) {
  const listing = await prisma.listing.findUnique({ where: { id } });
  if (!listing) {
    throw new ApiError(404, "Listing not found", "NOT_FOUND");
  }

  // ListingImage rows cascade via FK; explicit delete keeps intent clear.
  await prisma.$transaction([
    prisma.listingImage.deleteMany({ where: { listingId: id } }),
    prisma.listing.delete({ where: { id } }),
  ]);

  return { id };
}
