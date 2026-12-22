import { Router } from 'express';

import commonRoutes from './Common/common.routes';

const v1Router = Router();
// Common routes
v1Router.use('/common', commonRoutes);


export default v1Router;
