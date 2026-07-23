import { PrismaClient } from "@prisma/client";

const prisma = new PrismaClient();

async function main() {
  const tenant = await prisma.tenant.create({
    data: {
      businessName: "India Spice House",
      vertical: "RESTAURANT",
      timezone: "America/New_York",
      phoneNumbers: ["+15555550100"],
      status: "active",
      servicesOffered: "Indian restaurant offering dine-in, takeout, and catering.",
    },
  });

  const items = [
    { backendItemId: "chicken-tikka-masala", name: "Chicken Tikka Masala", price: 16.99, category: "Entrees" },
    { backendItemId: "saag-paneer", name: "Saag Paneer", price: 14.99, category: "Entrees" },
    { backendItemId: "garlic-naan", name: "Garlic Naan", price: 3.99, category: "Breads" },
    { backendItemId: "vegetable-samosa", name: "Vegetable Samosa", price: 6.99, category: "Appetizers" },
    { backendItemId: "mango-lassi", name: "Mango Lassi", price: 4.99, category: "Beverages" },
  ];

  for (const item of items) {
    await prisma.catalogItem.create({
      data: { ...item, tenantId: tenant.id },
    });
  }

  console.log(`Seeded tenant ${tenant.businessName} (${tenant.id}) with ${items.length} catalog items.`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
