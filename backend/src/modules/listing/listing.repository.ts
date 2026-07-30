import { prisma } from "../../database/prisma";
import { CreateListingInput, UpdateListingInput } from "./listing.types";

export class ListingRepository {
  findAll(categoryId?: string) {
    return prisma.listing.findMany({
      where: categoryId ? { categoryId } : undefined,
      orderBy: { createdAt: "desc" },
    });
  }

  findById(id: string) {
    return prisma.listing.findUnique({ where: { id } });
  }

  create(data: CreateListingInput) {
    return prisma.listing.create({
      data: {
        ...data,
        fieldValues: data.fieldValues ?? {},
      },
    });
  }

  update(id: string, data: UpdateListingInput) {
    return prisma.listing.update({ where: { id }, data });
  }

  delete(id: string) {
    return prisma.listing.delete({ where: { id } });
  }
}
