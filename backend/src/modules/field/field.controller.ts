import { NextFunction, Request, Response } from "express";
import { sendSuccess } from "../../shared/responses/ApiResponse";
import { FieldService } from "./field.service";

export class FieldController {
  constructor(private readonly service = new FieldService()) {}

  getAll = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const categoryId =
        typeof req.query.categoryId === "string"
          ? req.query.categoryId
          : undefined;
      const fields = await this.service.getAll(categoryId);
      return sendSuccess(res, fields);
    } catch (error) {
      return next(error);
    }
  };

  getById = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const field = await this.service.getById(req.params.id);
      return sendSuccess(res, field);
    } catch (error) {
      return next(error);
    }
  };

  create = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const field = await this.service.create(req.body);
      return sendSuccess(res, field, 201, "Field created");
    } catch (error) {
      return next(error);
    }
  };

  update = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const field = await this.service.update(req.params.id, req.body);
      return sendSuccess(res, field, 200, "Field updated");
    } catch (error) {
      return next(error);
    }
  };

  delete = async (req: Request, res: Response, next: NextFunction) => {
    try {
      await this.service.delete(req.params.id);
      return sendSuccess(res, null, 200, "Field deleted");
    } catch (error) {
      return next(error);
    }
  };
}
