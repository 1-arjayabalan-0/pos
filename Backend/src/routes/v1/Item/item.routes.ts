import { Router } from 'express';
import { itemController } from '../../../controllers/Item/item.controller';
import { validate } from '../../../middleware/validate.middleware';
import {
  createItemSchema,
  itemIdParamsSchema,
  updateItemSchema,
} from '../../../validators/item.validators';

const itemRouter = Router();

itemRouter.get('/', itemController.listItems);
itemRouter.get('/:id', validate(itemIdParamsSchema, 'params'), itemController.getItemById);
itemRouter.post('/', validate(createItemSchema), itemController.createItem);
itemRouter.put(
  '/:id',
  validate(itemIdParamsSchema, 'params'),
  validate(updateItemSchema),
  itemController.updateItem,
);
itemRouter.delete('/:id', validate(itemIdParamsSchema, 'params'), itemController.deleteItem);

export default itemRouter;
