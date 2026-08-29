import { Router } from 'express';
import { getGeoMetadata } from '../controllers/geoController';

const router = Router();

router.get('/metadata', getGeoMetadata);

export default router;
