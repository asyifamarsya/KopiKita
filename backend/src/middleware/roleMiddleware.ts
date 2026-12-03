import type { Response, NextFunction } from 'express';
import type { AuthRequest } from './authMiddleware.js';

export const authorize = (...roles: ('admin' | 'customer')[]) => {
  return (
    req: AuthRequest,
    res: Response,
    next: NextFunction
  ) => {
    if (!req.user || !roles.includes(req.user.role)) {
      return res.status(403).json({
        success: false,
        message: 'Anda tidak memiliki hak akses'
      });
    }

    next();
  };
};
