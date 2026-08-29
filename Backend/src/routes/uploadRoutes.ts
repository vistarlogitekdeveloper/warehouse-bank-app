import { Router } from 'express';
import { handleMultiplePhotoUpload, uploadMiddleware } from '../controllers/uploadController';

const router = Router();

router.post('/photos', uploadMiddleware.array('photos', 20), handleMultiplePhotoUpload);

export default router;
