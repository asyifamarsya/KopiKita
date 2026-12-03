
import type { Request, Response } from 'express';
import type { ResultSetHeader, RowDataPacket } from 'mysql2';
import { z } from 'zod';
import db from '../config/db.js';

interface Category extends RowDataPacket {
  id: number;
  name: string;
  description: string | null;
  created_at: Date;
}

const categorySchema = z.object({
  name: z.string().min(2, 'Nama kategori minimal 2 karakter'),
  description: z.string().optional()
});

// GET ALL CATEGORIES
export const getCategories = async (req: Request, res: Response) => {
  try {
    const [categories] = await db.query<Category[]>(
      'SELECT * FROM categories ORDER BY id DESC'
    );

    return res.status(200).json({
      success: true,
      data: categories
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil kategori',
      error: String(error)
    });
  }
};

// CREATE CATEGORY
export const createCategory = async (req: Request, res: Response) => {
  try {
    const validation = categorySchema.safeParse(req.body);

    if (!validation.success) {
      return res.status(400).json({
        success: false,
        message: 'Data kategori tidak valid',
        errors: validation.error.issues
      });
    }

    const { name, description } = validation.data;

    const [result] = await db.execute<ResultSetHeader>(
      'INSERT INTO categories (name, description) VALUES (?, ?)',
      [name, description ?? null]
    );

    return res.status(201).json({
      success: true,
      message: 'Kategori berhasil ditambahkan',
      data: {
        id: result.insertId,
        name,
        description: description ?? null
      }
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal menambahkan kategori',
      error: String(error)
    });
  }
};

// UPDATE CATEGORY
export const updateCategory = async (req: Request, res: Response) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id < 1) {
      return res.status(400).json({
        success: false,
        message: 'ID kategori tidak valid'
      });
    }

    const validation = categorySchema.partial().safeParse(req.body);

    if (!validation.success || Object.keys(req.body).length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Data kategori tidak valid atau kosong',
        errors: validation.success ? undefined : validation.error.issues
      });
    }

    const [existing] = await db.query<Category[]>(
      'SELECT * FROM categories WHERE id = ?',
      [id]
    );

    if (existing.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Kategori tidak ditemukan'
      });
    }

    const data = validation.data;

    const name = data.name ?? existing[0].name;
    const description = data.description !== undefined
      ? data.description
      : existing[0].description;

    await db.execute(
      'UPDATE categories SET name = ?, description = ? WHERE id = ?',
      [name, description, id]
    );

    return res.status(200).json({
      success: true,
      message: 'Kategori berhasil diperbarui',
      data: {
        id,
        name,
        description
      }
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal memperbarui kategori',
      error: String(error)
    });
  }
};

// DELETE CATEGORY
export const deleteCategory = async (req: Request, res: Response) => {
  try {
    const id = Number(req.params.id);

    if (!Number.isInteger(id) || id < 1) {
      return res.status(400).json({
        success: false,
        message: 'ID kategori tidak valid'
      });
    }

    const [result] = await db.execute<ResultSetHeader>(
      'DELETE FROM categories WHERE id = ?',
      [id]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: 'Kategori tidak ditemukan'
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Kategori berhasil dihapus'
    });
  } catch (error) {
    return res.status(409).json({
      success: false,
      message: 'Kategori tidak bisa dihapus. Mungkin masih digunakan oleh produk.',
      error: String(error)
    });
  }
};
