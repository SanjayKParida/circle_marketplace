import { ApiError } from "../../shared/errors/ApiError";
import { slugify } from "../../utils/slug";
import { CategoryRepository } from "./category.repository";
import { CreateCategoryInput, UpdateCategoryInput } from "./category.types";

export class CategoryService {
  constructor(private readonly repository = new CategoryRepository()) {}

  getAll() {
    return this.repository.findAll();
  }

  async getById(id: string) {
    const category = await this.repository.findById(id);
    if (!category) {
      throw new ApiError(404, "Category not found");
    }
    return category;
  }

  async create(input: CreateCategoryInput) {
    const slug = slugify(input.name);
    const existing = await this.repository.findBySlug(slug);
    if (existing) {
      throw new ApiError(409, "Category with this name already exists");
    }
    return this.repository.create({ ...input, slug });
  }

  async update(id: string, input: UpdateCategoryInput) {
    await this.getById(id);

    const data: UpdateCategoryInput & { slug?: string } = { ...input };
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
