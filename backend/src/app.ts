import cors from "cors";
import express from "express";
import { corsOptions } from "./config/cors";
import { errorMiddleware } from "./middleware/error.middleware";
import { notFoundMiddleware } from "./middleware/notFound.middleware";
import categoryRoutes from "./modules/category/category.routes";
import fieldRoutes from "./modules/field/field.routes";
import listingRoutes from "./modules/listing/listing.routes";

const app = express();

app.use(cors(corsOptions));
app.use(express.json());

app.get("/health", (_req, res) => {
  res.status(200).json({ status: "ok" });
});

app.use("/categories", categoryRoutes);
app.use("/fields", fieldRoutes);
app.use("/listings", listingRoutes);

app.use(notFoundMiddleware);
app.use(errorMiddleware);

export default app;
