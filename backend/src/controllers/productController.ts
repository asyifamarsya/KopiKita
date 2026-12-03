
import type { Request, Response } from 'express';
import type { ResultSetHeader, RowDataPacket } from 'mysql2';
import { z } from 'zod';
import db from '../config/db.js';
import fs from 'fs';
import path from 'path';
import { uploadImage } from '../config/cloudinary.js';

interface Product extends RowDataPacket {
  id: number;
  category_id: number;
  category_name?: string;
  name: string;
  description: string | null;
  price: number;
  stock: number;
  image: string | null;
  created_at: Date;
}

const productSchema = z.object({
  category_id: z.coerce.number().int().positive('Kategori wajib dipilih'),
  name: z.string().min(2, 'Nama produk minimal 2 karakter'),
  description: z.string().optional(),
  price: z.coerce.number().min(0, 'Harga tidak boleh negatif'),
  stock: z.coerce.number().int().min(0, 'Stok tidak boleh negatif')
});

// GET ALL PRODUCTS
export const getProducts = async (req: Request, res: Response) => {
  try {
    const [products] = await db.query<Product[]>(`
      SELECT products.*, categories.name AS category_name
      FROM products
      JOIN categories ON products.category_id = categories.id
      ORDER BY products.id DESC
    `);

    return res.status(200).json({
      success: true,
      data: products
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil produk',
      error: String(error)
    });
  }
};

// GET PRODUCT DETAIL
export const getProductById = async (req: Request, res: Response) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id < 1) {
      return res.status(400).json({
        success: false,
        message: 'ID produk tidak valid'
      });
    }

    const [products] = await db.query<Product[]>(
      `SELECT products.*, categories.name AS category_name
       FROM products
       JOIN categories ON products.category_id = categories.id
       WHERE products.id = ?`,
      [id]
    );

    if (products.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan'
      });
    }

    return res.status(200).json({
      success: true,
      data: products[0]
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil detail produk',
      error: String(error)
    });
  }
};

// CREATE PRODUCT

export const createProduct = async (req: Request, res: Response) => {
  try {
    const validation = productSchema.safeParse(req.body);

    if (!validation.success) {
      if (req.file?.path) fs.unlinkSync(req.file.path);

      return res.status(400).json({
        success: false,
        message: 'Data produk tidak valid',
        errors: validation.error.issues
      });
    }

    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: 'Foto produk wajib diunggah'
      });
    }

    const { category_id, name, description, price, stock } = validation.data;

    const image = process.env.VERCEL === '1'
      ? await uploadImage(req.file)
      : `/uploads/${req.file.filename}`;

    const [result] = await db.execute<ResultSetHeader>(
      `INSERT INTO products
       (category_id, name, description, price, stock, image)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [category_id, name, description || null, price, stock, image]
    );

    return res.status(201).json({
      success: true,
      message: 'Produk berhasil ditambahkan',
      data: {
        id: result.insertId,
        category_id,
        name,
        description: description || null,
        price,
        stock,
        image
      }
    });
  } catch (error) {
    if (req.file?.path && fs.existsSync(req.file.path)) {
      fs.unlinkSync(req.file.path);
    }

    return res.status(500).json({
      success: false,
      message: 'Gagal menambahkan produk',
      error: String(error)
    });
  }
};


// UPDATE PRODUCT


export const updateProduct = async (req: Request, res: Response) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id < 1) {
      return res.status(400).json({
        success: false,
        message: 'ID produk tidak valid'
      });
    }

    const validation = productSchema.partial().safeParse(req.body);

    if (
      !validation.success ||
      (Object.keys(req.body).length === 0 && !req.file)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Data produk tidak valid atau kosong',
        errors: validation.success ? undefined : validation.error.issues
      });
    }

    const [existing] = await db.query<Product[]>(
      'SELECT * FROM products WHERE id = ?',
      [id]
    );

    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan'
      });
    }

    const oldProduct = existing[0];
    const data = validation.data;

    const category_id = data.category_id ?? oldProduct.category_id;
    const name = data.name ?? oldProduct.name;
    const description = data.description !== undefined
      ? data.description
      : oldProduct.description;
    const price = data.price ?? oldProduct.price;
    const stock = data.stock ?? oldProduct.stock;

    const image = req.file
      ? process.env.VERCEL === '1'
        ? await uploadImage(req.file)
        : `/uploads/${req.file.filename}`
      : oldProduct.image;

    await db.execute(
      `UPDATE products
       SET category_id = ?, name = ?, description = ?,
           price = ?, stock = ?, image = ?
       WHERE id = ?`,
      [category_id, name, description, price, stock, image, id]
    );

    if (
      req.file &&
      oldProduct.image?.startsWith('/uploads/') &&
      process.env.VERCEL !== '1'
    ) {
      const oldPath = path.join(
        process.cwd(),
        oldProduct.image.replace(/^\/uploads\//, 'uploads/')
      );

      if (fs.existsSync(oldPath)) {
        fs.unlinkSync(oldPath);
      }
    }

    return res.status(200).json({
      success: true,
      message: 'Produk berhasil diperbarui',
      data: {
        id,
        category_id,
        name,
        description,
        price,
        stock,
        image
      }
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui produk',
      error: String(error)
    });
  }
};

// DELETE PRODUCT

export const deleteProduct = async (req: Request, res: Response) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id < 1) {
      return res.status(400).json({
        success: false,
        message: 'ID produk tidak valid'
      });
    }

    const [products] = await db.query<Product[]>(
      'SELECT * FROM products WHERE id = ?',
      [id]
    );

    if (products.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan'
      });
    }

    await db.execute('DELETE FROM products WHERE id = ?', [id]);

    const image = products[0].image;

    if (image?.startsWith('/uploads/')) {
      const imagePath = path.join(
        process.cwd(),
        image.replace(/^\/uploads\//, 'uploads/')
      );

      if (fs.existsSync(imagePath)) {
        fs.unlinkSync(imagePath);
      }
    }

    return res.status(200).json({
      success: true,
      message: 'Produk berhasil dihapus'
    });
  } catch (error) {
    return res.status(409).json({
      success: false,
      message: 'Produk tidak bisa dihapus. Mungkin sudah digunakan dalam pesanan.',
      error: String(error)
    });
  }
};
