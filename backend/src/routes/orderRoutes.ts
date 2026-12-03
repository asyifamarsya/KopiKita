
import { Router } from 'express';
import {
  checkout,
  getOrders,
  getOrderById,
  updateOrderStatus
} from '../controllers/orderController.js';

import { authenticate } from '../middleware/authMiddleware.js';
import { authorize } from '../middleware/roleMiddleware.js';

const router = Router();

router.post('/checkout', authenticate, checkout);
router.get('/', authenticate, getOrders);
router.get('/:id', authenticate, getOrderById);
router.patch('/:id/status', authenticate, authorize('admin'), updateOrderStatus);

export default router;
