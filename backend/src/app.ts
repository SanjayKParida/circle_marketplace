import cors from "cors";
import express from "express";
import morgan from "morgan";
import { env } from "./config/env";
import { errorHandler } from "./middleware/errorHandler";
import { notFoundHandler } from "./middleware/notFoundHandler";
import categoryRoutes from "./modules/category/category.routes";
import {
  categoryFieldsRouter,
  fieldsRouter,
} from "./modules/field-definition/field.routes";
import listingRoutes from "./modules/listing/listing.routes";
import {
  listingImagesByIdRouter,
  listingImagesRouter,
} from "./modules/listing-image/image.routes";
import statsRoutes from "./modules/stats/stats.routes";

const app = express();

app.use(
  cors({
    origin: env.CORS_ORIGIN === "*" ? true : env.CORS_ORIGIN.split(","),
  }),
);
app.use(express.json());

if (env.NODE_ENV === "development") {
  app.use(morgan("dev"));
}

app.get("/api/health", (_req, res) => {
  res.status(200).json({ status: "ok" });
});

app.use("/api/stats", statsRoutes);
app.use("/api/categories", categoryRoutes);
app.use("/api/categories/:categoryId/fields", categoryFieldsRouter);
app.use("/api/fields", fieldsRouter);
app.use("/api/listings/:listingId/images", listingImagesRouter);
app.use("/api/listings", listingRoutes);
app.use("/api/listing-images", listingImagesByIdRouter);

app.use(notFoundHandler);
app.use(errorHandler);

export default app;
