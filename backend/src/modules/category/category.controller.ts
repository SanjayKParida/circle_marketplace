import { NextFunction, Request, Response } from "express";
import { sendSuccess } from "../../shared/responses/ApiResponse";
import { CategoryService } from "./category.service";

export class CategoryController {
  constructor(private readonly service = new CategoryService()) {}

  getAll = async (_req: Request, res: Response, next: NextFunction) => {
    try {
      const categories = await this.service.getAll();
      return sendSuccess(res, categories);
    } catch (error) {
      return next(error);
    }
  };

  getById = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const category = await this.service.getById(req.params.id);
      return sendSuccess(res, category);
    } catch (error) {
      return next(error);
    }
  };

  create = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const category = await this.service.create(req.body);
      return sendSuccess(res, category, 201, "Category created");
    } catch (error) {
      return next(error);
    }
  };

  update = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const category = await this.service.update(req.params.id, req.body);
      return sendSuccess(res, category, 200, "Category updated");
    } catch (error) {
      return next(error);
    }
  };

  delete = async (req: Request, res: Response, next: NextFunction) => {
    try {
      await this.service.delete(req.params.id);
      return sendSuccess(res, null, 200, "Category deleted");
    } catch (error) {
      return next(error);
    }
  };
}
