import { ListingStatus } from "@prisma/client";
import { prisma } from "../../lib/prisma";

export async function getStats() {
  const [categories, fields, listings, drafts] = await Promise.all([
    prisma.category.count({ where: { isActive: true } }),
    prisma.fieldDefinition.count({ where: { isActive: true } }),
    prisma.listing.count({ where: { status: ListingStatus.PUBLISHED } }),
    prisma.listing.count({ where: { status: ListingStatus.DRAFT } }),
  ]);

  return { categories, fields, listings, drafts };
}
