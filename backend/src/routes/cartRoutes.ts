
import { Router } from 'express';
import {
  getCart,
  addToCart,
  updateCart,
  removeCartItem,
  clearCart
} from '../controllers/orderController.js';

import { authenticate } from '../middleware/authMiddleware.js';

const router = Router();

router.get('/', authenticate, getCart);
router.post('/', authenticate, addToCart);
router.put('/:id', authenticate, updateCart);
router.delete('/:id', authenticate, removeCartItem);
router.delete('/', authenticate, clearCart);

export default router;
