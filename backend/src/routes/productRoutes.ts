
import { Router } from 'express';
import {
  getProducts,
  getProductById,
  createProduct,
  updateProduct,
  deleteProduct
} from '../controllers/productController.js';

import { authenticate } from '../middleware/authMiddleware.js';
import { authorize } from '../middleware/roleMiddleware.js';
import upload from '../middleware/uploadMiddleware.js';

const router = Router();

router.get('/', getProducts);
router.get('/:id', getProductById);

router.post(
  '/',
  authenticate,
  authorize('admin'),
  upload.single('image'),
  createProduct
);

router.put(
  '/:id',
  authenticate,
  authorize('admin'),
  upload.single('image'),
  updateProduct
);

router.delete(
  '/:id',
  authenticate,
  authorize('admin'),
  deleteProduct
);

export default router;
