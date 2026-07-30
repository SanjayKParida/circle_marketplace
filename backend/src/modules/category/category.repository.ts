import { prisma } from "../../database/prisma";
import { CreateCategoryInput, UpdateCategoryInput } from "./category.types";

export class CategoryRepository {
  findAll() {
    return prisma.category.findMany({
      orderBy: { createdAt: "desc" },
    });
  }

  findById(id: string) {
    return prisma.category.findUnique({ where: { id } });
  }

  findBySlug(slug: string) {
    return prisma.category.findUnique({ where: { slug } });
  }

  create(data: CreateCategoryInput & { slug: string }) {
    return prisma.category.create({ data });
  }

  update(id: string, data: UpdateCategoryInput & { slug?: string }) {
    return prisma.category.update({ where: { id }, data });
  }

  delete(id: string) {
    return prisma.category.delete({ where: { id } });
  }
}
