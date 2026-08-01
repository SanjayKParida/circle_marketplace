-- Drop unused Listing.status / ListingStatus (no draft/sold workflow in API)
ALTER TABLE "Listing" DROP COLUMN IF EXISTS "status";
DROP TYPE IF EXISTS "ListingStatus";
