import express from "express";
import path from "path";
import { PrismaClient } from "@prisma/client";

const app = express();
const prisma = new PrismaClient();

app.use(express.json());
app.use(express.static(path.join(__dirname, "..", "public")));
app.use("/prototypes", express.static(path.join(__dirname, "..", "prototypes")));

app.get("/api/tenants/:id/catalog", async (req, res) => {
  const items = await prisma.catalogItem.findMany({
    where: { tenantId: req.params.id },
    include: { overlay: true },
  });

  if (items.length === 0) {
    const tenant = await prisma.tenant.findUnique({ where: { id: req.params.id } });
    if (!tenant) {
      res.status(404).json({ error: "tenant_not_found" });
      return;
    }
  }

  res.json(items);
});

app.patch("/api/catalog-items/:id/overlay", async (req, res) => {
  const { allergens, serves, pieceCount, spiceLevelKey, cateringQuantities, agentNotes, reviewed } = req.body;

  const item = await prisma.catalogItem.findUnique({ where: { id: req.params.id } });
  if (!item) {
    res.status(404).json({ error: "catalog_item_not_found" });
    return;
  }

  const overlay = await prisma.catalogOverlay.upsert({
    where: { catalogItemId: item.id },
    create: {
      catalogItemId: item.id,
      allergens,
      serves,
      pieceCount,
      spiceLevelKey,
      cateringQuantities,
      agentNotes,
      reviewed,
    },
    update: {
      ...(allergens !== undefined && { allergens }),
      ...(serves !== undefined && { serves }),
      ...(pieceCount !== undefined && { pieceCount }),
      ...(spiceLevelKey !== undefined && { spiceLevelKey }),
      ...(cateringQuantities !== undefined && { cateringQuantities }),
      ...(agentNotes !== undefined && { agentNotes }),
      ...(reviewed !== undefined && { reviewed }),
    },
  });

  res.json(overlay);
});

const port = process.env.PORT ? Number(process.env.PORT) : 3000;
app.listen(port, () => {
  console.log(`Server listening on http://localhost:${port}`);
});
