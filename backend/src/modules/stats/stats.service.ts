import { prisma } from "../../lib/prisma";

export async function getStats() {
  const [categories, fields, listings] = await Promise.all([
    prisma.category.count({ where: { isActive: true } }),
    prisma.fieldDefinition.count({ where: { isActive: true } }),
    prisma.listing.count(),
  ]);

  return { categories, fields, listings };
}
