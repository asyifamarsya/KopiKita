
import type { Response } from 'express';
import type { ResultSetHeader, RowDataPacket } from 'mysql2';
import type { AuthRequest } from '../middleware/authMiddleware.js';
import db from '../config/db.js';
import { z } from 'zod';

interface CartItem extends RowDataPacket {
  id: number;
  product_id: number;
  name: string;
  price: number;
  stock: number;
  quantity: number;
  image: string | null;
}

interface Order extends RowDataPacket {
  id: number;
  user_id: number;
  customer_name: string | null;
  customer_phone: string | null;
  customer_address: string | null;
  total_price: number;
  status: string;
  payment_method: string;
  created_at: Date;
}

const cartSchema = z.object({
  product_id: z.coerce.number().int().positive(),
  quantity: z.coerce.number().int().min(1)
});

// GET CART
export const getCart = async (req: AuthRequest, res: Response) => {
  try {
    const [items] = await db.query<CartItem[]>(
      `SELECT cart_items.id, cart_items.product_id,
              products.name, products.price, products.stock,
              cart_items.quantity, products.image
       FROM cart_items
       JOIN products ON cart_items.product_id = products.id
       WHERE cart_items.user_id = ?
       ORDER BY cart_items.id DESC`,
      [req.user!.id]
    );

    const total = items.reduce(
      (sum, item) => sum + Number(item.price) * item.quantity,
      0
    );

    return res.status(200).json({
      success: true,
      data: items,
      total
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil keranjang',
      error: String(error)
    });
  }
};

// ADD TO CART
export const addToCart = async (req: AuthRequest, res: Response) => {
  try {
    const validation = cartSchema.safeParse(req.body);

    if (!validation.success) {
      return res.status(400).json({
        success: false,
        message: 'Data keranjang tidak valid',
        errors: validation.error.issues
      });
    }

    const { product_id, quantity } = validation.data;

    const [products] = await db.query<RowDataPacket[]>(
      'SELECT id, stock FROM products WHERE id = ?',
      [product_id]
    );

    if (products.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan'
      });
    }

    const [cart] = await db.query<RowDataPacket[]>(
      'SELECT quantity FROM cart_items WHERE user_id = ? AND product_id = ?',
      [req.user!.id, product_id]
    );

    const currentQuantity = cart.length > 0
      ? Number(cart[0].quantity)
      : 0;

    if (currentQuantity + quantity > Number(products[0].stock)) {
      return res.status(400).json({
        success: false,
        message: 'Jumlah produk melebihi stok tersedia'
      });
    }

    await db.execute(
      `INSERT INTO cart_items (user_id, product_id, quantity)
       VALUES (?, ?, ?)
       ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity)`,
      [req.user!.id, product_id, quantity]
    );

    return res.status(201).json({
      success: true,
      message: 'Produk berhasil ditambahkan ke keranjang'
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal menambahkan produk ke keranjang',
      error: String(error)
    });
  }
};

// UPDATE CART QUANTITY
export const updateCart = async (req: AuthRequest, res: Response) => {
  try {
    const id = Number(req.params.id);
    const quantity = Number(req.body.quantity);

    if (
      !Number.isInteger(id) || id < 1 ||
      !Number.isInteger(quantity) || quantity < 1
    ) {
      return res.status(400).json({
        success: false,
        message: 'ID atau jumlah produk tidak valid'
      });
    }

    const [items] = await db.query<CartItem[]>(
      `SELECT cart_items.*, products.stock
       FROM cart_items
       JOIN products ON cart_items.product_id = products.id
       WHERE cart_items.id = ? AND cart_items.user_id = ?`,
      [id, req.user!.id]
    );

    if (items.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Item keranjang tidak ditemukan'
      });
    }

    if (quantity > Number(items[0].stock)) {
      return res.status(400).json({
        success: false,
        message: 'Jumlah melebihi stok tersedia'
      });
    }

    await db.execute(
      'UPDATE cart_items SET quantity = ? WHERE id = ? AND user_id = ?',
      [quantity, id, req.user!.id]
    );

    return res.status(200).json({
      success: true,
      message: 'Jumlah produk berhasil diperbarui'
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui keranjang',
      error: String(error)
    });
  }
};

// REMOVE CART ITEM
export const removeCartItem = async (req: AuthRequest, res: Response) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id < 1) {
      return res.status(400).json({
        success: false,
        message: 'ID keranjang tidak valid'
      });
    }

    const [result] = await db.execute<ResultSetHeader>(
      'DELETE FROM cart_items WHERE id = ? AND user_id = ?',
      [id, req.user!.id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: 'Item keranjang tidak ditemukan'
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Produk berhasil dihapus dari keranjang'
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal menghapus produk',
      error: String(error)
    });
  }
};

// CLEAR CART
export const clearCart = async (req: AuthRequest, res: Response) => {
  try {
    await db.execute(
      'DELETE FROM cart_items WHERE user_id = ?',
      [req.user!.id]
    );

    return res.status(200).json({
      success: true,
      message: 'Keranjang berhasil dikosongkan'
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal mengosongkan keranjang',
      error: String(error)
    });
  }
};

// CHECKOUT
export const checkout = async (req: AuthRequest, res: Response) => {
  const paymentSchema = z.object({
    customer_name: z.string().trim().min(2, 'Nama minimal 2 karakter'),
    customer_phone: z.string().trim().min(10, 'Nomor HP minimal 10 digit'),
    customer_address: z.string().trim().min(5, 'Alamat wajib diisi'),
    payment_method: z.enum(['Cash', 'QRIS', 'Transfer'])
  });

  const validation = paymentSchema.safeParse(req.body);

  if (!validation.success) {
    return res.status(400).json({
      success: false,
      message: validation.error.issues[0]?.message ?? 'Data checkout tidak valid'
    });
  }

  const {
    customer_name,
    customer_phone,
    customer_address,
    payment_method
  } = validation.data;

  const connection = await db.getConnection();

  try {
    await connection.beginTransaction();

    const [items] = await connection.query<CartItem[]>(
      `SELECT cart_items.product_id, cart_items.quantity,
              products.name, products.price, products.stock
       FROM cart_items
       JOIN products ON cart_items.product_id = products.id
       WHERE cart_items.user_id = ?
       FOR UPDATE`,
      [req.user!.id]
    );

    if (items.length === 0) {
      await connection.rollback();

      return res.status(400).json({
        success: false,
        message: 'Keranjang masih kosong'
      });
    }

    for (const item of items) {
      if (item.quantity > Number(item.stock)) {
        await connection.rollback();

        return res.status(400).json({
          success: false,
          message: `Stok ${item.name} tidak mencukupi`
        });
      }
    }

    const total = items.reduce(
      (sum, item) => sum + Number(item.price) * item.quantity,
      0
    );

    const [orderResult] = await connection.execute<ResultSetHeader>(
      `INSERT INTO orders
       (user_id, customer_name, customer_phone, customer_address,
        total_price, status, payment_method)
       VALUES (?, ?, ?, ?, ?, 'Pending', ?)`,
      [
        req.user!.id,
        customer_name,
        customer_phone,
        customer_address,
        total,
        payment_method
      ]
    );

    const orderId = orderResult.insertId;

    for (const item of items) {
      const subtotal = Number(item.price) * item.quantity;

      await connection.execute(
        `INSERT INTO order_details
         (order_id, product_id, quantity, price, subtotal)
         VALUES (?, ?, ?, ?, ?)`,
        [orderId, item.product_id, item.quantity, item.price, subtotal]
      );

      await connection.execute(
        'UPDATE products SET stock = stock - ? WHERE id = ?',
        [item.quantity, item.product_id]
      );
    }

    await connection.execute(
      'DELETE FROM cart_items WHERE user_id = ?',
      [req.user!.id]
    );

    await connection.commit();

    return res.status(201).json({
      success: true,
      message: 'Pesanan berhasil dibuat',
      data: {
        order_id: orderId,
        customer_name,
        customer_phone,
        customer_address,
        total_price: total,
        status: 'Pending',
        payment_method,
        items
      }
    });
  } catch (error) {
    await connection.rollback();

    return res.status(500).json({
      success: false,
      message: 'Checkout gagal',
      error: String(error)
    });
  } finally {
    connection.release();
  }
};

// GET ORDER HISTORY
export const getOrders = async (req: AuthRequest, res: Response) => {
  try {
    let query = `
      SELECT orders.*,
             COALESCE(orders.customer_name, users.name) AS customer_name
      FROM orders
      JOIN users ON orders.user_id = users.id
    `;

    const params: number[] = [];

    if (req.user!.role !== 'admin') {
      query += ' WHERE orders.user_id = ?';
      params.push(req.user!.id);
    }

    query += ' ORDER BY orders.id DESC';

    const [orders] = await db.query<Order[]>(query, params);

    return res.status(200).json({
      success: true,
      data: orders
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil pesanan',
      error: String(error)
    });
  }
};

// GET ORDER DETAIL
export const getOrderById = async (req: AuthRequest, res: Response) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id < 1) {
      return res.status(400).json({
        success: false,
        message: 'ID pesanan tidak valid'
      });
    }

    let query = `
      SELECT orders.*,
             COALESCE(orders.customer_name, users.name) AS customer_name
      FROM orders
      JOIN users ON orders.user_id = users.id
      WHERE orders.id = ?
    `;

    const params: number[] = [id];

    if (req.user!.role !== 'admin') {
      query += ' AND orders.user_id = ?';
      params.push(req.user!.id);
    }

    const [orders] = await db.query<Order[]>(query, params);

    if (orders.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Pesanan tidak ditemukan'
      });
    }

    const [details] = await db.query<RowDataPacket[]>(
      `SELECT order_details.*, products.name AS product_name,
              products.image
       FROM order_details
       JOIN products ON order_details.product_id = products.id
       WHERE order_details.order_id = ?`,
      [id]
    );

    return res.status(200).json({
      success: true,
      data: {
        ...orders[0],
        items: details
      }
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil detail pesanan',
      error: String(error)
    });
  }
};

// UPDATE ORDER STATUS (ADMIN)
export const updateOrderStatus = async (req: AuthRequest, res: Response) => {
  try {
    const id = Number(req.params.id);

    const statusSchema = z.object({
      status: z.enum(['Pending', 'Diproses', 'Selesai', 'Dibatalkan'])
    });

    const validation = statusSchema.safeParse(req.body);

    if (!Number.isInteger(id) || id < 1 || !validation.success) {
      return res.status(400).json({
        success: false,
        message: 'ID atau status pesanan tidak valid'
      });
    }

    const [result] = await db.execute<ResultSetHeader>(
      'UPDATE orders SET status = ? WHERE id = ?',
      [validation.data.status, id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: 'Pesanan tidak ditemukan'
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Status pesanan berhasil diperbarui',
      data: {
        id,
        status: validation.data.status
      }
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui status pesanan',
      error: String(error)
    });
  }
};
