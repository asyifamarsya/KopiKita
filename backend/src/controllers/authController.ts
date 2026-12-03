
import type { Request, Response } from 'express';
import type { AuthRequest } from '../middleware/authMiddleware.js';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { z } from 'zod';
import db from '../config/db.js';
import type { ResultSetHeader, RowDataPacket } from 'mysql2';

const registerSchema = z.object({
  name: z.string().min(3, 'Nama minimal 3 karakter'),
  email: z.string().email('Email tidak valid'),
  password: z.string().min(6, 'Password minimal 6 karakter')
});

const loginSchema = z.object({
  email: z.string().email('Email tidak valid'),
  password: z.string().min(1, 'Password wajib diisi')
});

interface User extends RowDataPacket {
  id: number;
  name: string;
  email: string;
  password: string;
  role: 'admin' | 'customer';
}

function generateToken(user: User) {
  const secret = process.env.JWT_SECRET;

  if (!secret) {
    throw new Error('JWT_SECRET belum diatur');
  }

  return jwt.sign(
    {
      id: user.id,
      role: user.role
    },
    secret,
    { expiresIn: '1d' }
  );
}

// REGISTER
export const register = async (req: Request, res: Response) => {
  try {
    const validation = registerSchema.safeParse(req.body);

    if (!validation.success) {
      return res.status(400).json({
        success: false,
        message: 'Validasi gagal',
        errors: validation.error.issues
      });
    }

    const { name, email, password } = validation.data;

    const [existing] = await db.query<User[]>(
      'SELECT id FROM users WHERE email = ?',
      [email]
    );

    if (existing.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'Email sudah terdaftar'
      });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const [result] = await db.execute<ResultSetHeader>(
      `INSERT INTO users (name, email, password, role)
       VALUES (?, ?, ?, 'customer')`,
      [name, email, hashedPassword]
    );

    const user: User = {
      id: result.insertId,
      name,
      email,
      password: hashedPassword,
      role: 'customer'
    } as User;

    const token = generateToken(user);

    return res.status(201).json({
      success: true,
      message: 'Register berhasil',
      data: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
        token
      }
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Register gagal',
      error: String(error)
    });
  }
};

// LOGIN
export const login = async (req: Request, res: Response) => {
  try {
    const validation = loginSchema.safeParse(req.body);

    if (!validation.success) {
      return res.status(400).json({
        success: false,
        message: 'Data login tidak valid',
        errors: validation.error.issues
      });
    }

    const { email, password } = validation.data;

    const [users] = await db.query<User[]>(
      'SELECT * FROM users WHERE email = ?',
      [email]
    );

    if (users.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Email atau password salah'
      });
    }

    const user = users[0];

    const passwordMatch = await bcrypt.compare(
      password,
      user.password
    );

    if (!passwordMatch) {
      return res.status(401).json({
        success: false,
        message: 'Email atau password salah'
      });
    }

    const token = generateToken(user);

    return res.status(200).json({
      success: true,
      message: 'Login berhasil',
      data: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
        token
      }
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Login gagal',
      error: String(error)
    });
  }
};

// GET PROFILE
export const getMe = async (req: AuthRequest, res: Response) => {
  try {
    const [users] = await db.query<User[]>(
      'SELECT id, name, email, role FROM users WHERE id = ?',
      [req.user?.id]
    );

    if (users.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'User tidak ditemukan'
      });
    }

    return res.status(200).json({
      success: true,
      data: users[0]
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Gagal mengambil profil',
      error: String(error)
    });
  }
};

// LOGOUT
export const logout = (req: AuthRequest, res: Response) => {
  return res.status(200).json({
    success: true,
    message: 'Logout berhasil. Silakan hapus token dari aplikasi.'
  });
};
