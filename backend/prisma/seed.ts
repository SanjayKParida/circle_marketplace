import { PrismaClient, FieldType } from "@prisma/client";

const prisma = new PrismaClient();

async function main() {
  await prisma.listing.deleteMany();
  await prisma.field.deleteMany();
  await prisma.category.deleteMany();

  const electronics = await prisma.category.create({
    data: {
      name: "Electronics",
      slug: "electronics",
      fields: {
        create: [
          {
            name: "Brand",
            slug: "brand",
            type: FieldType.TEXT,
            required: true,
          },
          {
            name: "Condition",
            slug: "condition",
            type: FieldType.SELECT,
            required: true,
            options: ["New", "Like New", "Used"],
          },
          {
            name: "Price",
            slug: "price",
            type: FieldType.NUMBER,
            required: true,
          },
        ],
      },
    },
    include: { fields: true },
  });

  const vehicles = await prisma.category.create({
    data: {
      name: "Vehicles",
      slug: "vehicles",
      fields: {
        create: [
          {
            name: "Make",
            slug: "make",
            type: FieldType.TEXT,
            required: true,
          },
          {
            name: "Year",
            slug: "year",
            type: FieldType.NUMBER,
            required: true,
          },
          {
            name: "Mileage",
            slug: "mileage",
            type: FieldType.NUMBER,
            required: false,
          },
        ],
      },
    },
  });

  await prisma.listing.create({
    data: {
      title: "iPhone 14 Pro",
      description: "Excellent condition, barely used.",
      categoryId: electronics.id,
      fieldValues: {
        brand: "Apple",
        condition: "Like New",
        price: 899,
      },
    },
  });

  console.log("Seed complete:", {
    categories: [electronics.name, vehicles.name],
  });
}

main()
  .catch((error) => {
    console.error(error);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
