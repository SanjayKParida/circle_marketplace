import { NextFunction, Request, Response } from "express";
import { sendSuccess } from "../../shared/responses/ApiResponse";
import { ListingService } from "./listing.service";

export class ListingController {
  constructor(private readonly service = new ListingService()) {}

  getAll = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const categoryId =
        typeof req.query.categoryId === "string"
          ? req.query.categoryId
          : undefined;
      const listings = await this.service.getAll(categoryId);
      return sendSuccess(res, listings);
    } catch (error) {
      return next(error);
    }
  };

  getById = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const listing = await this.service.getById(req.params.id);
      return sendSuccess(res, listing);
    } catch (error) {
      return next(error);
    }
  };

  create = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const listing = await this.service.create(req.body);
      return sendSuccess(res, listing, 201, "Listing created");
    } catch (error) {
      return next(error);
    }
  };

  update = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const listing = await this.service.update(req.params.id, req.body);
      return sendSuccess(res, listing, 200, "Listing updated");
    } catch (error) {
      return next(error);
    }
  };

  delete = async (req: Request, res: Response, next: NextFunction) => {
    try {
      await this.service.delete(req.params.id);
      return sendSuccess(res, null, 200, "Listing deleted");
    } catch (error) {
      return next(error);
    }
  };
}
