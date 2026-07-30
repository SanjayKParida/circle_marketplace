import { prisma } from "../../database/prisma";
import { CreateFieldInput, UpdateFieldInput } from "./field.types";

export class FieldRepository {
  findAll(categoryId?: string) {
    return prisma.field.findMany({
      where: categoryId ? { categoryId } : undefined,
      orderBy: { createdAt: "desc" },
    });
  }

  findById(id: string) {
    return prisma.field.findUnique({ where: { id } });
  }

  create(data: CreateFieldInput & { slug: string }) {
    return prisma.field.create({ data });
  }

  update(id: string, data: UpdateFieldInput & { slug?: string }) {
    return prisma.field.update({ where: { id }, data });
  }

  delete(id: string) {
    return prisma.field.delete({ where: { id } });
  }
}
