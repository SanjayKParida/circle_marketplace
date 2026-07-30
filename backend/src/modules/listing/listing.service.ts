import { ApiError } from "../../shared/errors/ApiError";
import { ListingRepository } from "./listing.repository";
import { CreateListingInput, UpdateListingInput } from "./listing.types";

export class ListingService {
  constructor(private readonly repository = new ListingRepository()) {}

  getAll(categoryId?: string) {
    return this.repository.findAll(categoryId);
  }

  async getById(id: string) {
    const listing = await this.repository.findById(id);
    if (!listing) {
      throw new ApiError(404, "Listing not found");
    }
    return listing;
  }

  create(input: CreateListingInput) {
    return this.repository.create(input);
  }

  async update(id: string, input: UpdateListingInput) {
    await this.getById(id);
    return this.repository.update(id, input);
  }

  async delete(id: string) {
    await this.getById(id);
    return this.repository.delete(id);
  }
}
