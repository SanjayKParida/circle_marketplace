import type { Request, Response } from "express";
import { asyncHandler } from "../../middleware/asyncHandler";
import type {
  CreateCategoryInput,
  UpdateCategoryInput,
} from "./category.schema";
import * as categoryService from "./category.service";

export const createCategory = asyncHandler(
  async (req: Request, res: Response) => {
    const category = await categoryService.createCategory(
      req.body as CreateCategoryInput,
    );
    res.status(201).json({ data: category });
  },
);

export const listCategories = asyncHandler(
  async (_req: Request, res: Response) => {
    const categories = await categoryService.listActiveCategories();
    res.status(200).json({ data: categories });
  },
);

export const getCategory = asyncHandler(async (req: Request, res: Response) => {
  const category = await categoryService.getCategoryById(
    req.params.id as string,
  );
  res.status(200).json({ data: category });
});

export const updateCategory = asyncHandler(
  async (req: Request, res: Response) => {
    const category = await categoryService.updateCategory(
      req.params.id as string,
      req.body as UpdateCategoryInput,
    );
    res.status(200).json({ data: category });
  },
);

export const deleteCategory = asyncHandler(
  async (req: Request, res: Response) => {
    const category = await categoryService.softDeleteCategory(
      req.params.id as string,
    );
    res.status(200).json({ data: category });
  },
);
