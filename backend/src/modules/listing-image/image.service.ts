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

  // Accept a direct image URL for this assignment.
  // Supabase Storage direct upload could replace this later if needed.
  return prisma.listingImage.create({
    data: {
      listingId,
      url: input.url,
      displayOrder: input.displayOrder ?? 0,
    },
  });
}

export async function deleteListingImage(id: string) {
  const image = await prisma.listingImage.findUnique({ where: { id } });
  if (!image) {
    throw new ApiError(404, "Listing image not found", "NOT_FOUND");
  }

  await prisma.listingImage.delete({ where: { id } });
  return { id };
}
