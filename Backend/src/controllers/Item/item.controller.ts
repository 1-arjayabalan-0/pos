import { Request, Response } from 'express';
import { itemService } from '../../services/Item/item.service';
import { ApiResponse } from '../../utils/ApiResponse';
import { asyncHandler } from '../../utils/asyncHandler';
import type { CreateItemInput, UpdateItemInput } from '../../validators/item.validators';

export const itemController = {
  listItems: asyncHandler(async (_req: Request, res: Response) => {
    const items = await itemService.listItems();
    ApiResponse.ok(res, items, 'Items fetched');
  }),

  getItemById: asyncHandler(async (req: Request, res: Response) => {
    const item = await itemService.getItemById(Number(req.params.id));
    ApiResponse.ok(res, item, 'Item fetched');
  }),

  createItem: asyncHandler(async (req: Request, res: Response) => {
    const item = await itemService.createItem(req.body as CreateItemInput);
    ApiResponse.created(res, item, 'Item created');
  }),

  updateItem: asyncHandler(async (req: Request, res: Response) => {
    const item = await itemService.updateItem(
      Number(req.params.id),
      req.body as UpdateItemInput,
    );
    ApiResponse.ok(res, item, 'Item updated');
  }),

  deleteItem: asyncHandler(async (req: Request, res: Response) => {
    await itemService.deleteItem(Number(req.params.id));
    ApiResponse.noContent(res);
  }),
};
