import { ApiError } from "../../lib/ApiError";
import { prisma } from "../../lib/prisma";
import type { CreateListingImageInput } from "./image.schema";

export async function addListingImage(
  listingId: string,
  input: CreateListingImageInput,
) {
  const listing = await prisma.listing.findUnique({ where: { id: listingId } });
  if (!listing) {
    throw new ApiError(404, "Listing not found", "NOT_FOUND");
  }

  return prisma.listingImage.create({
    data: {
      listingId,
      url: input.url,
      displayOrder: input.displayOrder ?? 0,
    },
  });
}
