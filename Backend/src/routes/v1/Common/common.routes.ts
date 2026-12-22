import { Router } from 'express';
import { commonController } from '../../../controllers/Common/common.controller';
import { authenticate } from '../../../middleware/auth.middleware';
import router from '../auth.routes';

const commonRouter = Router();

router.use(authenticate);

commonRouter.post('/city', commonController.getCityByState);
commonRouter.post('/area', commonController.getAreaByCity);
commonRouter.post('/subcategories', commonController.getSubCategoryByCategory);
commonRouter.post('/metadata-by-type', commonController.getMetadataByTypeCode);

export default commonRouter;
