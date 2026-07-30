import { ApiError } from "../../shared/errors/ApiError";
import { slugify } from "../../utils/slug";
import { FieldRepository } from "./field.repository";
import { CreateFieldInput, UpdateFieldInput } from "./field.types";

export class FieldService {
  constructor(private readonly repository = new FieldRepository()) {}

  getAll(categoryId?: string) {
    return this.repository.findAll(categoryId);
  }

  async getById(id: string) {
    const field = await this.repository.findById(id);
    if (!field) {
      throw new ApiError(404, "Field not found");
    }
    return field;
  }

  create(input: CreateFieldInput) {
    const slug = slugify(input.name);
    return this.repository.create({
      ...input,
      slug,
      required: input.required ?? false,
    });
  }

  async update(id: string, input: UpdateFieldInput) {
    await this.getById(id);

    const data: UpdateFieldInput & { slug?: string } = { ...input };
    if (input.name) {
      data.slug = slugify(input.name);
    }

    return this.repository.update(id, data);
  }

  async delete(id: string) {
    await this.getById(id);
    return this.repository.delete(id);
  }
}
