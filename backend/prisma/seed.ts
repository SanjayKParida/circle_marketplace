/**
 * Prisma seed — Circle Marketplace sample data.
 *
 * Idempotency strategy: delete-and-reseed.
 * Clears ListingImage → Listing → FieldDefinition → Category (FK-safe order),
 * then recreates categories, field definitions, listings, and images.
 * Safe to re-run; always ends in the same sample dataset.
 *
 * Aligned with prisma/schema.prisma:
 * - FieldDefinition.options is Json: [{ label, value }, ...] for SELECT/RADIO
 * - FieldDefinition.validation is Json: { min, max, ... }
 * - Listing.condition is String; Listing.sellerName is optional String (no User FK)
 * - ListingImage uses url + displayOrder
 */

import { PrismaClient, FieldType, ListingStatus, Prisma } from "@prisma/client";

const prisma = new PrismaClient();

type Option = { label: string; value: string };

const opts = (...values: string[]): Option[] =>
  values.map((value) => ({ label: value, value }));

async function main() {
  console.log("Seeding database...");

  // --- Wipe existing sample data (FK-safe order) ---
  await prisma.listingImage.deleteMany();
  await prisma.listing.deleteMany();
  await prisma.fieldDefinition.deleteMany();
  await prisma.category.deleteMany();

  // --- Categories + FieldDefinitions ---

  const mobilePhone = await prisma.category.create({
    data: {
      name: "Mobile Phone",
      slug: "mobile-phone",
      description: "Smartphones and feature phones",
      isActive: true,
      fields: {
        create: [
          {
            fieldKey: "brand",
            label: "Brand",
            type: FieldType.TEXT,
            required: true,
            placeholder: "e.g. Apple, Samsung",
            displayOrder: 1,
            isActive: true,
          },
          {
            fieldKey: "model",
            label: "Model",
            type: FieldType.TEXT,
            required: true,
            placeholder: "e.g. iPhone 15 Pro",
            displayOrder: 2,
            isActive: true,
          },
          {
            fieldKey: "storage",
            label: "Storage",
            type: FieldType.SELECT,
            required: true,
            options: opts("64GB", "128GB", "256GB", "512GB"),
            displayOrder: 3,
            isActive: true,
          },
          {
            fieldKey: "ram",
            label: "RAM",
            type: FieldType.SELECT,
            required: true,
            options: opts("4GB", "6GB", "8GB", "12GB"),
            displayOrder: 4,
            isActive: true,
          },
          {
            fieldKey: "originalBox",
            label: "Original Box",
            type: FieldType.BOOLEAN,
            required: false,
            displayOrder: 5,
            isActive: true,
          },
          {
            fieldKey: "batteryHealth",
            label: "Battery Health",
            type: FieldType.NUMBER,
            required: false,
            placeholder: "0–100",
            validation: { min: 0, max: 100 },
            displayOrder: 6,
            isActive: true,
          },
          {
            fieldKey: "underWarranty",
            label: "Under Warranty",
            type: FieldType.RADIO,
            required: false,
            options: opts("Yes", "No"),
            displayOrder: 7,
            isActive: true,
          },
          {
            fieldKey: "warrantyExpiryDate",
            label: "Warranty Expiry Date",
            type: FieldType.DATE,
            required: false,
            dependsOnFieldKey: "underWarranty",
            dependsOnValue: "Yes",
            displayOrder: 8,
            isActive: true,
          },
        ],
      },
    },
  });

  const laptop = await prisma.category.create({
    data: {
      name: "Laptop",
      slug: "laptop",
      description: "Notebooks and ultrabooks",
      isActive: true,
      fields: {
        create: [
          {
            fieldKey: "processor",
            label: "Processor",
            type: FieldType.TEXT,
            required: true,
            placeholder: "e.g. Apple M3, Intel i7-13700H",
            displayOrder: 1,
            isActive: true,
          },
          {
            fieldKey: "ram",
            label: "RAM",
            type: FieldType.SELECT,
            required: false,
            options: opts("8GB", "16GB", "32GB"),
            displayOrder: 2,
            isActive: true,
          },
          {
            fieldKey: "storage",
            label: "Storage",
            type: FieldType.SELECT,
            required: false,
            options: opts("256GB SSD", "512GB SSD", "1TB SSD"),
            displayOrder: 3,
            isActive: true,
          },
          {
            fieldKey: "graphicsCard",
            label: "Graphics Card",
            type: FieldType.TEXT,
            required: false,
            placeholder: "e.g. RTX 4060, Integrated",
            displayOrder: 4,
            isActive: true,
          },
          {
            fieldKey: "batteryHealth",
            label: "Battery Health",
            type: FieldType.NUMBER,
            required: false,
            placeholder: "0–100",
            validation: { min: 0, max: 100 },
            displayOrder: 5,
            isActive: true,
          },
        ],
      },
    },
  });

  const sofa = await prisma.category.create({
    data: {
      name: "Sofa",
      slug: "sofa",
      description: "Couches and sectional sofas",
      isActive: true,
      fields: {
        create: [
          {
            fieldKey: "material",
            label: "Material",
            type: FieldType.TEXT,
            required: true,
            placeholder: "e.g. Leather, Fabric",
            displayOrder: 1,
            isActive: true,
          },
          {
            fieldKey: "seatingCapacity",
            label: "Seating Capacity",
            type: FieldType.NUMBER,
            required: false,
            validation: { min: 1, max: 10 },
            displayOrder: 2,
            isActive: true,
          },
          {
            fieldKey: "petFriendly",
            label: "Pet Friendly",
            type: FieldType.BOOLEAN,
            required: false,
            displayOrder: 3,
            isActive: true,
          },
          {
            fieldKey: "dimensions",
            label: "Dimensions",
            type: FieldType.TEXT,
            required: false,
            placeholder: "e.g. 220cm × 90cm × 85cm",
            displayOrder: 4,
            isActive: true,
          },
        ],
      },
    },
  });

  // --- Sample Listings (5) + ListingImages ---
  // fieldValues keys match FieldDefinition.fieldKey; SELECT/RADIO values use option.value

  const iphone = await prisma.listing.create({
    data: {
      categoryId: mobilePhone.id,
      sellerName: "Asha Mehta",
      title: "iPhone 15 Pro — 256GB Natural Titanium",
      description:
        "Lightly used, always in a case with screen protector. Comes with original box and cable.",
      price: new Prisma.Decimal("95000.00"),
      condition: "Like New",
      status: ListingStatus.PUBLISHED,
      fieldValues: {
        brand: "Apple",
        model: "iPhone 15 Pro",
        storage: "256GB",
        ram: "8GB",
        originalBox: true,
        batteryHealth: 97,
        underWarranty: "Yes",
        warrantyExpiryDate: "2026-09-15",
      },
      images: {
        create: [
          {
            // iPhone / smartphone product shots (Unsplash)
            url: "https://images.unsplash.com/photo-1695048133142-1a20484d2569?auto=format&fit=crop&w=800&h=600&q=80",
            displayOrder: 0,
          },
          {
            url: "https://images.unsplash.com/photo-1510557880182-3d4d3cba35a5?auto=format&fit=crop&w=800&h=600&q=80",
            displayOrder: 1,
          },
        ],
      },
    },
  });

  const pixel = await prisma.listing.create({
    data: {
      categoryId: mobilePhone.id,
      sellerName: "Rohan Gupta",
      title: "Google Pixel 8 — 128GB Obsidian",
      description: "Excellent camera phone. Battery still strong. No box.",
      price: new Prisma.Decimal("42000.00"),
      condition: "Good",
      status: ListingStatus.PUBLISHED,
      fieldValues: {
        brand: "Google",
        model: "Pixel 8",
        storage: "128GB",
        ram: "8GB",
        originalBox: false,
        batteryHealth: 88,
        underWarranty: "No",
      },
      images: {
        create: [
          {
            url: "https://images.unsplash.com/photo-1598327105666-5b89351aff97?auto=format&fit=crop&w=800&h=600&q=80",
            displayOrder: 0,
          },
        ],
      },
    },
  });

  const macbook = await prisma.listing.create({
    data: {
      categoryId: laptop.id,
      sellerName: "Priya Nair",
      title: "MacBook Air M2 — 16GB / 512GB",
      description: "Midnight finish, barely used for college work. Charger included.",
      price: new Prisma.Decimal("85000.00"),
      condition: "Like New",
      status: ListingStatus.PUBLISHED,
      fieldValues: {
        processor: "Apple M2",
        ram: "16GB",
        storage: "512GB SSD",
        graphicsCard: "Integrated (M2 8-core GPU)",
        batteryHealth: 94,
      },
      images: {
        create: [
          {
            url: "https://images.unsplash.com/photo-1517336714731-489689fd1ca8?auto=format&fit=crop&w=800&h=600&q=80",
            displayOrder: 0,
          },
          {
            url: "https://images.unsplash.com/photo-1611186871348-b1ce696e52c9?auto=format&fit=crop&w=800&h=600&q=80",
            displayOrder: 1,
          },
        ],
      },
    },
  });

  const thinkpad = await prisma.listing.create({
    data: {
      categoryId: laptop.id,
      sellerName: "Vikram Shah",
      title: "Lenovo ThinkPad X1 Carbon Gen 11",
      description:
        "Business ultrabook with discrete GPU option unused — integrated graphics.",
      price: new Prisma.Decimal("72000.00"),
      condition: "Good",
      status: ListingStatus.PUBLISHED,
      fieldValues: {
        processor: "Intel Core i7-1355U",
        ram: "32GB",
        storage: "1TB SSD",
        graphicsCard: "Intel Iris Xe",
        batteryHealth: 81,
      },
      images: {
        create: [
          {
            url: "https://images.unsplash.com/photo-1588872657578-7efd1f1555ed?auto=format&fit=crop&w=800&h=600&q=80",
            displayOrder: 0,
          },
        ],
      },
    },
  });

  const sectional = await prisma.listing.create({
    data: {
      categoryId: sofa.id,
      sellerName: "Neha Kapoor",
      title: "3-Seater Fabric Sofa — Pet Friendly",
      description:
        "Comfortable grey fabric sofa. Removable covers; great for homes with pets.",
      price: new Prisma.Decimal("18500.00"),
      condition: "Good",
      status: ListingStatus.PUBLISHED,
      fieldValues: {
        material: "Polyester fabric",
        seatingCapacity: 3,
        petFriendly: true,
        dimensions: "210cm × 90cm × 85cm",
      },
      images: {
        create: [
          {
            url: "https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&h=600&q=80",
            displayOrder: 0,
          },
          {
            url: "https://images.unsplash.com/photo-1493663284031-b7e3aefcae8e?auto=format&fit=crop&w=800&h=600&q=80",
            displayOrder: 1,
          },
        ],
      },
    },
  });

  console.log("Seed complete:");
  console.log(`  Categories: ${mobilePhone.slug}, ${laptop.slug}, ${sofa.slug}`);
  console.log(
    `  Listings: ${[iphone, pixel, macbook, thinkpad, sectional].map((l) => l.title).join(" | ")}`,
  );
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
