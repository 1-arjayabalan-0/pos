import { Router } from 'express';
import itemRoutes from './Item/item.routes';

const v1Router = Router();

v1Router.use('/items', itemRoutes);

export default v1Router;
